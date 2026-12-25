import pool from '../config/db.js';

export const createGroupService = async ({
  name,
  description,
  currencyCode,
  userId,
}) => {
  const client = await pool.connect();

  try {
    await client.query('BEGIN');

    // Create group
    const groupResult = await client.query(
      `INSERT INTO groups (
        name,
        description,
        currency_code,
        created_by
      )
      VALUES ($1, $2, $3, $4)
      RETURNING id, name, description, currency_code, created_at`,
      [name, description, currencyCode, userId]
    );

    const group = groupResult.rows[0];

    // Add creator as group owner
    const memberResult = await client.query(
      `INSERT INTO group_members (
        group_id,
        user_id,
        name,
        email,
        role,
        status
      )
      SELECT
        $1,
        id,
        full_name,
        email,
        'owner',
        'active'
      FROM users
      WHERE id = $2
      RETURNING id, user_id, name, email, role, status`,
      [group.id, userId]
    );

    if (memberResult.rowCount === 0) {
      throw new Error('User not found');
    }

    await client.query('COMMIT');

    return {
      ...group,
      member_count: 1,
      members: memberResult.rows,
    };
  } catch (error) {
    await client.query('ROLLBACK');
    throw error;
  } finally {
    client.release();
  }
};

export const getMyGroupsService = async (userId) => {
  const result = await pool.query(
    `SELECT
      g.id,
      g.name,
      g.description,
      g.currency_code,
      g.created_at,

      (
        SELECT COUNT(*)
        FROM group_members gm
        WHERE gm.group_id = g.id
        AND gm.status = 'active'
      ) AS member_count,

      (
        SELECT COUNT(*)
        FROM expenses e
        WHERE e.group_id = g.id
        AND e.deleted_at IS NULL
      ) AS expense_count,

      (
        SELECT COALESCE(SUM(e.amount_in_paise), 0)
        FROM expenses e
        WHERE e.group_id = g.id
        AND e.deleted_at IS NULL
      ) AS total_spent_in_paise

    FROM groups g

    INNER JOIN group_members gm
      ON gm.group_id = g.id

    WHERE gm.user_id = $1
      AND gm.status = 'active'

    ORDER BY g.created_at DESC`,
    [userId]
  );

  return result.rows;
};


// Get group details
export const getGroupDetailsService = async (groupId, userId) => {
  const result = await pool.query(
    `SELECT
      g.id,
      g.name,
      g.description,
      g.currency_code,
      g.created_at,

      (
        SELECT COUNT(*)
        FROM group_members gm
        WHERE gm.group_id = g.id
          AND gm.status = 'active'
      ) AS member_count,

      (
        SELECT COUNT(*)
        FROM expenses e
        WHERE e.group_id = g.id
          AND e.deleted_at IS NULL
      ) AS expense_count,

      (
        SELECT COALESCE(SUM(e.amount_in_paise), 0)
        FROM expenses e
        WHERE e.group_id = g.id
          AND e.deleted_at IS NULL
      ) AS total_spent_in_paise,

      requester.role AS current_user_role

    FROM groups g

    INNER JOIN group_members requester
      ON requester.group_id = g.id
      AND requester.user_id = $2
      AND requester.status = 'active'

    WHERE g.id = $1`,
    [groupId, userId]
  );

  return result.rows[0] ?? null;
};


// Get group members
export const getGroupMembersService = async (
  groupId,
  userId,
  limit = null
) => {
  const query = `
    SELECT
      gm.id,
      gm.user_id,
      gm.name,
      gm.email,
      gm.role,
      gm.status,
      gm.joined_at

    FROM group_members gm

    WHERE gm.group_id = $1
      AND gm.status = 'active'
      AND EXISTS (
        SELECT 1
        FROM group_members requester
        WHERE requester.group_id = gm.group_id
          AND requester.user_id = $2
          AND requester.status = 'active'
      )

    ORDER BY
      CASE WHEN gm.role = 'owner' THEN 0 ELSE 1 END,
      gm.joined_at ASC

    ${limit !== null ? 'LIMIT $3' : ''}
  `;

  const values = [groupId, userId];

  if (limit !== null) {
    values.push(limit);
  }

  const result = await pool.query(query, values);

  return result.rows;
};


// Add a registered user to a group
export const addGroupMemberService = async ({
  groupId,
  userId,
  email,
}) => {
  const client = await pool.connect();

  try {
    await client.query('BEGIN');

    // Check whether requester is owner/admin
    const requesterResult = await client.query(
      `SELECT role
       FROM group_members
       WHERE group_id = $1
         AND user_id = $2
         AND status = 'active'
       FOR UPDATE`,
      [groupId, userId]
    );

    if (requesterResult.rowCount === 0) {
      const error = new Error('You are not a member of this group');
      error.statusCode = 404;
      throw error;
    }

    if (!['owner', 'admin'].includes(requesterResult.rows[0].role)) {
      const error = new Error('You are not allowed to add members');
      error.statusCode = 403;
      throw error;
    }

    // Find registered user by email
    const userResult = await client.query(
      `SELECT id, full_name, email
       FROM users
       WHERE LOWER(email) = LOWER($1)`,
      [email]
    );

    if (userResult.rowCount === 0) {
      const error = new Error('No registered user found with this email');
      error.statusCode = 404;
      throw error;
    }

    const user = userResult.rows[0];

    // Check existing membership
    const existingResult = await client.query(
      `SELECT id, status
       FROM group_members
       WHERE group_id = $1
         AND user_id = $2`,
      [groupId, user.id]
    );

    if (existingResult.rowCount > 0) {
      const existingMember = existingResult.rows[0];

      if (existingMember.status === 'active') {
        const error = new Error('User is already a group member');
        error.statusCode = 409;
        throw error;
      }

      // Reactivate previously removed member
      const reactivatedResult = await client.query(
        `UPDATE group_members
         SET status = 'active',
             role = 'member',
             name = $1,
             email = $2,
             joined_at = NOW()
         WHERE id = $3
         RETURNING id, user_id, name, email, role, status, joined_at`,
        [user.full_name, user.email, existingMember.id]
      );

      await client.query('COMMIT');
      return reactivatedResult.rows[0];
    }

    // Insert new member
    const memberResult = await client.query(
      `INSERT INTO group_members (
        group_id,
        user_id,
        name,
        email,
        role,
        status
      )
      VALUES ($1, $2, $3, $4, 'member', 'active')
      RETURNING id, user_id, name, email, role, status, joined_at`,
      [groupId, user.id, user.full_name, user.email]
    );

    await client.query('COMMIT');

    return memberResult.rows[0];

  } catch (error) {
    await client.query('ROLLBACK');
    throw error;
  } finally {
    client.release();
  }
};

// Get group expenses
export const getGroupExpensesService = async (
  groupId,
  userId,
  limit = null
) => {
  const query = `
    SELECT
      e.id,
      e.group_id,
      e.title,
      e.amount_in_paise,
      e.paid_by_member_id,
      gm.name AS paid_by_name,
      e.split_type,
      e.created_by,
      e.created_at,
      e.updated_at

    FROM expenses e

    INNER JOIN group_members gm
      ON gm.id = e.paid_by_member_id
      AND gm.group_id = e.group_id

    WHERE e.group_id = $1
      AND e.deleted_at IS NULL
      AND EXISTS (
        SELECT 1
        FROM group_members requester
        WHERE requester.group_id = e.group_id
          AND requester.user_id = $2
          AND requester.status = 'active'
      )

    ORDER BY e.created_at DESC

    ${limit !== null ? 'LIMIT $3' : ''}
  `;

  const values = [groupId, userId];

  if (limit !== null) {
    values.push(limit);
  }

  const result = await pool.query(query, values);

  return result.rows;
};

// Remove a member
export const removeGroupMemberService = async ({
  groupId,
  memberId,
  userId,
}) => {
  const client = await pool.connect();

  try {
    await client.query('BEGIN');

    // Check requester permissions
    const requesterResult = await client.query(
      `SELECT role
       FROM group_members
       WHERE group_id = $1
         AND user_id = $2
         AND status = 'active'
       FOR UPDATE`,
      [groupId, userId]
    );

    if (requesterResult.rowCount === 0) {
      const error = new Error('You are not a member of this group');
      error.statusCode = 404;
      throw error;
    }

    if (!['owner', 'admin'].includes(requesterResult.rows[0].role)) {
      const error = new Error('You are not allowed to remove members');
      error.statusCode = 403;
      throw error;
    }

    // Find target member
    const memberResult = await client.query(
      `SELECT id, role, status
       FROM group_members
       WHERE id = $1
         AND group_id = $2
       FOR UPDATE`,
      [memberId, groupId]
    );

    if (memberResult.rowCount === 0 ||
      memberResult.rows[0].status !== 'active') {
      const error = new Error('Group member not found');
      error.statusCode = 404;
      throw error;
    }

    const targetMember = memberResult.rows[0];
    const requesterRole = requesterResult.rows[0].role;

    if (targetMember.role === 'owner') {
      const error = new Error('Group owner cannot be removed');
      error.statusCode = 403;
      throw error;
    }

    if (requesterRole === 'admin' && targetMember.role === 'admin') {
      const error = new Error('Admins cannot remove other admins');
      error.statusCode = 403;
      throw error;
    }

    // Soft removal: preserve historical references
    await client.query(
      `UPDATE group_members
       SET status = 'removed'
       WHERE id = $1`,
      [memberId]
    );

    await client.query('COMMIT');

    return {
      memberId,
      status: 'removed',
    };

  } catch (error) {
    await client.query('ROLLBACK');
    throw error;
  } finally {
    client.release();
  }
};
