import pool from '../config/db.js';

import {
  calculateGroupBalances,
} from './balance.service.js';


// --------------------------------------------------
// VERIFY ACTIVE REQUESTER
// --------------------------------------------------

const getActiveRequester = async (client, groupId, userId) => {
  const result = await client.query(
    `
    SELECT id, role
    FROM group_members
    WHERE group_id = $1
      AND user_id = $2
      AND status = 'active'
    FOR UPDATE
    `,
    [groupId, userId]
  );

  if (!result.rowCount) {
    const error = new Error(
      'You are not an active group member'
    );

    error.statusCode = 403;
    throw error;
  }

  return result.rows[0];
};


// --------------------------------------------------
// VERIFY GROUP EXISTS AND LOCK IT
// --------------------------------------------------

const lockGroup = async (client, groupId) => {
  const result = await client.query(
    `
    SELECT id
    FROM groups
    WHERE id = $1
    FOR UPDATE
    `,
    [groupId]
  );

  if (!result.rowCount) {
    const error = new Error('Group not found');
    error.statusCode = 404;
    throw error;
  }
};


// --------------------------------------------------
// GET SETTLEMENT DETAILS
// --------------------------------------------------

const getSettlementDetails = async (
  queryable,
  groupId,
  settlementId
) => {
  const result = await queryable.query(
    `
    SELECT
      s.id,
      s.group_id,

      s.from_member_id,
      fm.name AS from_member_name,

      s.to_member_id,
      tm.name AS to_member_name,

      s.amount_in_paise,

      s.recorded_by,
      u.full_name AS recorded_by_name,

      s.settled_at

    FROM settlements s

    INNER JOIN group_members fm
      ON fm.id = s.from_member_id
      AND fm.group_id = s.group_id

    INNER JOIN group_members tm
      ON tm.id = s.to_member_id
      AND tm.group_id = s.group_id

    LEFT JOIN users u
      ON u.id = s.recorded_by

    WHERE s.group_id = $1
      AND s.id = $2
    `,
    [groupId, settlementId]
  );

  return result.rows[0] ?? null;
};


// --------------------------------------------------
// VALIDATE SETTLEMENT INPUT
// --------------------------------------------------

const validateSettlementInput = ({
  fromMemberId,
  toMemberId,
  amountInPaise,
}) => {
  if (!fromMemberId || !toMemberId) {
    const error = new Error(
      'Both sender and receiver are required'
    );

    error.statusCode = 400;
    throw error;
  }

  if (fromMemberId === toMemberId) {
    const error = new Error(
      'Sender and receiver must be different'
    );

    error.statusCode = 400;
    throw error;
  }

  if (
    amountInPaise === undefined ||
    amountInPaise === null ||
    !/^[1-9]\d*$/.test(String(amountInPaise))
  ) {
    const error = new Error(
      'Settlement amount must be a positive integer in paise'
    );

    error.statusCode = 400;
    throw error;
  }

  return BigInt(amountInPaise);
};


// --------------------------------------------------
// CREATE SETTLEMENT
// --------------------------------------------------

export const createSettlementService = async ({
  groupId,
  userId,
  fromMemberId,
  toMemberId,
  amountInPaise,
}) => {
  const amount = validateSettlementInput({
    fromMemberId,
    toMemberId,
    amountInPaise,
  });

  const client = await pool.connect();

  try {
    await client.query('BEGIN');

    // Serialize financial operations within this group.
    await lockGroup(client, groupId);

    // Verify requester.
    await getActiveRequester(client, groupId, userId);

    // Verify sender and receiver belong to this group.
    // Removed members can settle historical balances.
    const memberResult = await client.query(
      `
      SELECT id
      FROM group_members
      WHERE group_id = $1
        AND id = ANY($2::uuid[])
        AND status IN ('active', 'removed')
      `,
      [groupId, [fromMemberId, toMemberId]]
    );

    if (memberResult.rowCount !== 2) {
      const error = new Error(
        'Invalid group members'
      );

      error.statusCode = 400;
      throw error;
    }

    // Calculate latest balances inside the transaction.
    const balanceResult = await calculateGroupBalances(
      client,
      groupId
    );

    const sender = balanceResult.members.find(
      (member) => member.memberId === fromMemberId
    );

    const receiver = balanceResult.members.find(
      (member) => member.memberId === toMemberId
    );

    if (!sender || !receiver) {
      const error = new Error(
        'Unable to calculate member balances'
      );

      error.statusCode = 400;
      throw error;
    }

    const senderBalance = BigInt(
      sender.netBalanceInPaise
    );

    const receiverBalance = BigInt(
      receiver.netBalanceInPaise
    );

    // Sender must owe money.
    if (senderBalance >= 0n) {
      const error = new Error(
        'Selected sender does not have an outstanding debt'
      );

      error.statusCode = 400;
      throw error;
    }

    // Receiver must be owed money.
    if (receiverBalance <= 0n) {
      const error = new Error(
        'Selected receiver does not have an outstanding balance'
      );

      error.statusCode = 400;
      throw error;
    }

    // Maximum amount that can be transferred between
    // this debtor and creditor.
    const senderDebt = -senderBalance;

    const receiverCredit = receiverBalance;

    const maximumSettlement =
      senderDebt < receiverCredit
        ? senderDebt
        : receiverCredit;

    if (amount > maximumSettlement) {
      const error = new Error(
        'Settlement amount exceeds the outstanding balance between these members'
      );

      error.statusCode = 400;
      throw error;
    }

    // Insert settlement.
    const insertResult = await client.query(
      `
      INSERT INTO settlements (
        group_id,
        from_member_id,
        to_member_id,
        amount_in_paise,
        recorded_by
      )
      VALUES ($1, $2, $3, $4, $5)
      RETURNING id
      `,
      [
        groupId,
        fromMemberId,
        toMemberId,
        amount.toString(),
        userId,
      ]
    );

    const settlement = await getSettlementDetails(
      client,
      groupId,
      insertResult.rows[0].id
    );

    await client.query('COMMIT');

    return settlement;

  } catch (error) {
    await client.query('ROLLBACK');
    throw error;

  } finally {
    client.release();
  }
};


// --------------------------------------------------
// GET GROUP SETTLEMENTS
// --------------------------------------------------

export const getGroupSettlementsService = async ({
  groupId,
  userId,
}) => {
  const requester = await pool.query(
    `
    SELECT id
    FROM group_members
    WHERE group_id = $1
      AND user_id = $2
      AND status = 'active'
    `,
    [groupId, userId]
  );

  if (!requester.rowCount) {
    const error = new Error(
      'You are not an active group member'
    );

    error.statusCode = 403;
    throw error;
  }

  const result = await pool.query(
    `
    SELECT
      s.id,
      s.group_id,

      s.from_member_id,
      fm.name AS from_member_name,

      s.to_member_id,
      tm.name AS to_member_name,

      s.amount_in_paise,

      s.recorded_by,
      u.full_name AS recorded_by_name,

      s.settled_at

    FROM settlements s

    INNER JOIN group_members fm
      ON fm.id = s.from_member_id
      AND fm.group_id = s.group_id

    INNER JOIN group_members tm
      ON tm.id = s.to_member_id
      AND tm.group_id = s.group_id

    LEFT JOIN users u
      ON u.id = s.recorded_by

    WHERE s.group_id = $1

    ORDER BY s.settled_at DESC

    LIMIT 100
    `,
    [groupId]
  );

  return result.rows;
};


// --------------------------------------------------
// GET SETTLEMENT DETAILS
// --------------------------------------------------

export const getSettlementDetailsService = async ({
  groupId,
  settlementId,
  userId,
}) => {
  const requester = await pool.query(
    `
    SELECT id
    FROM group_members
    WHERE group_id = $1
      AND user_id = $2
      AND status = 'active'
    `,
    [groupId, userId]
  );

  if (!requester.rowCount) {
    const error = new Error(
      'You are not an active group member'
    );

    error.statusCode = 403;
    throw error;
  }

  const settlement = await getSettlementDetails(
    pool,
    groupId,
    settlementId
  );

  if (!settlement) {
    const error = new Error(
      'Settlement not found'
    );

    error.statusCode = 404;
    throw error;
  }

  return settlement;
};


// --------------------------------------------------
// DELETE SETTLEMENT
// --------------------------------------------------

export const deleteSettlementService = async ({
  groupId,
  settlementId,
  userId,
}) => {
  const client = await pool.connect();

  try {
    await client.query('BEGIN');

    // Lock group to serialize financial operations.
    await lockGroup(client, groupId);

    // Verify requester.
    const requester = await getActiveRequester(
      client,
      groupId,
      userId
    );

    // Lock settlement.
    const settlementResult = await client.query(
      `
      SELECT id, recorded_by
      FROM settlements
      WHERE group_id = $1
        AND id = $2
      FOR UPDATE
      `,
      [groupId, settlementId]
    );

    if (!settlementResult.rowCount) {
      const error = new Error(
        'Settlement not found'
      );

      error.statusCode = 404;
      throw error;
    }

    const settlement = settlementResult.rows[0];

    const isRecorder =
      settlement.recorded_by === userId;

    const isAdmin = [
      'owner',
      'admin',
    ].includes(requester.role);

    if (!isRecorder && !isAdmin) {
      const error = new Error(
        'You are not authorized to delete this settlement'
      );

      error.statusCode = 403;
      throw error;
    }

    // Deleting a settlement reverses its balance impact.
    await client.query(
      `
      DELETE FROM settlements
      WHERE id = $1
        AND group_id = $2
      `,
      [settlementId, groupId]
    );

    await client.query('COMMIT');

    return {
      settlementId,
    };

  } catch (error) {
    await client.query('ROLLBACK');
    throw error;

  } finally {
    client.release();
  }
};