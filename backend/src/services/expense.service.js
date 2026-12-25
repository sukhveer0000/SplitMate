import pool from '../config/db.js';

const calculateExpenseSplits = ({
    amountInPaise,
    splitType,
    splits,
}) => {
    if (!Number.isSafeInteger(amountInPaise) || amountInPaise <= 0) {
        throw new Error('Expense amount must be a positive integer.');
    }

    if (!['equal', 'exact', 'percentage'].includes(splitType)) {
        throw new Error('Invalid split type.');
    }

    if (!Array.isArray(splits) || splits.length === 0) {
        throw new Error('At least one split member is required.');
    }

    const memberIds = splits.map(split => split.memberId);

    if (
        memberIds.some(id => !id) ||
        new Set(memberIds).size !== memberIds.length
    ) {
        throw new Error('Invalid or duplicate split members.');
    }

    const total = BigInt(amountInPaise);
    let calculatedSplits = [];

    if (splitType === 'equal') {
        const count = splits.length;
        const baseAmount = total / BigInt(count);
        const remainder = total % BigInt(count);

        calculatedSplits = splits.map((split, index) => ({
            memberId: split.memberId,
            amountInPaise: Number(
                baseAmount + (BigInt(index) < remainder ? 1n : 0n)
            ),
            percentageBasisPoints: null,
        }));
    }

    if (splitType === 'exact') {
        calculatedSplits = splits.map(split => {
            if (
                !Number.isSafeInteger(split.amountInPaise) ||
                split.amountInPaise < 0
            ) {
                throw new Error('Invalid exact split amount.');
            }

            return {
                memberId: split.memberId,
                amountInPaise: split.amountInPaise,
                percentageBasisPoints: null,
            };
        });

        const splitTotal = calculatedSplits.reduce(
            (sum, split) => sum + BigInt(split.amountInPaise),
            0n
        );

        if (splitTotal !== total) {
            throw new Error('Split amounts must equal the expense amount.');
        }
    }

    if (splitType === 'percentage') {
        const basisPoints = splits.map(
            split => split.percentageBasisPoints
        );

        if (
            basisPoints.some(
                value => !Number.isInteger(value) || value < 0 || value > 10000
            )
        ) {
            throw new Error('Invalid percentage split.');
        }

        const percentageTotal = basisPoints.reduce(
            (sum, value) => sum + value,
            0
        );

        if (percentageTotal !== 10000) {
            throw new Error('Percentages must add up to 100%.');
        }

        const allocations = splits.map(split => {
            const numerator =
                total * BigInt(split.percentageBasisPoints);

            return {
                memberId: split.memberId,
                amountInPaise: numerator / 10000n,
                remainder: numerator % 10000n,
                percentageBasisPoints: split.percentageBasisPoints,
            };
        });

        let remaining =
            total -
            allocations.reduce(
                (sum, item) => sum + item.amountInPaise,
                0n
            );

        const sorted = [...allocations].sort((a, b) =>
            a.remainder > b.remainder ? -1 :
                a.remainder < b.remainder ? 1 : 0
        );

        for (const item of sorted) {
            if (remaining <= 0n) break;
            item.amountInPaise += 1n;
            remaining -= 1n;
        }

        calculatedSplits = allocations.map(item => ({
            memberId: item.memberId,
            amountInPaise: Number(item.amountInPaise),
            percentageBasisPoints: item.percentageBasisPoints,
        }));
    }

    return calculatedSplits;
};

export const createExpenseService = async ({
    groupId,
    userId,
    title,
    amountInPaise,
    paidByMemberId,
    splitType = 'equal',
    splits,
}) => {
    const client = await pool.connect();

    try {
        await client.query('BEGIN');

        await client.query(
            `
  SELECT id
  FROM groups
  WHERE id = $1
  FOR UPDATE
  `,
            [groupId]
        );

        // 1. Validate expense amount
        if (!Number.isSafeInteger(amountInPaise) || amountInPaise <= 0) {
            throw new Error('Expense amount must be a positive integer.');
        }

        if (!title?.trim()) {
            throw new Error('Expense title is required.');
        }

        if (!['equal', 'exact', 'percentage'].includes(splitType)) {
            throw new Error('Invalid split type.');
        }

        if (!Array.isArray(splits) || splits.length === 0) {
            throw new Error('At least one split member is required.');
        }

        // 2. Check whether user is an active group member
        const userCheck = await client.query(
            `SELECT id
             FROM group_members
             WHERE group_id = $1
               AND user_id = $2
               AND status = 'active'`,
            [groupId, userId]
        );

        if (userCheck.rows.length === 0) {
            throw new Error('You are not an active member of this group.');
        }

        // 3. Validate payer
        const payerCheck = await client.query(
            `SELECT id
             FROM group_members
             WHERE group_id = $1
               AND id = $2
               AND status = 'active'`,
            [groupId, paidByMemberId]
        );

        if (payerCheck.rows.length === 0) {
            throw new Error('Invalid payer member.');
        }

        // 4. Validate split members
        const memberIds = splits.map(split => split.memberId);

        if (
            memberIds.some(id => !id) ||
            new Set(memberIds).size !== memberIds.length
        ) {
            throw new Error('Invalid or duplicate split members.');
        }

        const membersCheck = await client.query(
            `SELECT id
             FROM group_members
             WHERE group_id = $1
               AND id = ANY($2::uuid[])
               AND status = 'active'`,
            [groupId, memberIds]
        );

        if (membersCheck.rows.length !== memberIds.length) {
            throw new Error('One or more split members are invalid.');
        }

        // 5. Calculate split amounts
        const total = BigInt(amountInPaise);
        const calculatedSplits = calculateExpenseSplits({
            amountInPaise,
            splitType,
            splits,
        });

        // 6. Insert expense
        const expenseResult = await client.query(
            `INSERT INTO expenses (
                group_id,
                title,
                amount_in_paise,
                paid_by_member_id,
                split_type,
                created_by
            )
            VALUES ($1, $2, $3, $4, $5, $6)
            RETURNING *`,
            [
                groupId,
                title.trim(),
                amountInPaise,
                paidByMemberId,
                splitType,
                userId,
            ]
        );

        const expense = expenseResult.rows[0];

        // 7. Insert expense splits
        for (const split of calculatedSplits) {
            await client.query(
                `INSERT INTO expense_splits (
                    group_id,
                    expense_id,
                    member_id,
                    amount_in_paise,
                    percentage_basis_points
                )
                VALUES ($1, $2, $3, $4, $5)`,
                [
                    groupId,
                    expense.id,
                    split.memberId,
                    split.amountInPaise,
                    split.percentageBasisPoints,
                ]
            );
        }

        await client.query('COMMIT');

        return {
            ...expense,
            splits: calculatedSplits,
        };

    } catch (error) {
        await client.query('ROLLBACK');
        throw error;
    } finally {
        client.release();
    }
};

export const getExpenseDetailsService = async ({
    groupId,
    expenseId,
    userId,
}) => {
    // 1. Verify that the requester is an active group member
    const memberCheck = await pool.query(
        `SELECT id
         FROM group_members
         WHERE group_id = $1
           AND user_id = $2
           AND status = 'active'`,
        [groupId, userId]
    );

    if (memberCheck.rows.length === 0) {
        throw new Error('You are not an active member of this group.');
    }

    // 2. Fetch expense with payer and split information
    const result = await pool.query(
        `SELECT
            e.id,
            e.group_id,
            e.title,
            e.amount_in_paise::text AS amount_in_paise,
            e.paid_by_member_id,
            payer.name AS paid_by_name,
            e.split_type,
            e.created_by,
            e.created_at,
            e.updated_at,

            COALESCE(
                JSON_AGG(
                    JSON_BUILD_OBJECT(
                        'member_id', es.member_id,
                        'member_name', split_member.name,
                        'amount_in_paise', es.amount_in_paise::text,
                        'percentage_basis_points',
                            es.percentage_basis_points
                    )
                ) FILTER (WHERE es.id IS NOT NULL),
                '[]'::json
            ) AS splits

        FROM expenses e

        JOIN group_members payer
            ON payer.group_id = e.group_id
            AND payer.id = e.paid_by_member_id

        LEFT JOIN expense_splits es
            ON es.group_id = e.group_id
            AND es.expense_id = e.id

        LEFT JOIN group_members split_member
            ON split_member.group_id = es.group_id
            AND split_member.id = es.member_id

        WHERE e.group_id = $1
          AND e.id = $2

        GROUP BY e.id, payer.name`,

        [groupId, expenseId]
    );

    if (result.rows.length === 0) {
        return null;
    }

    return result.rows[0];
};

export const updateExpenseService = async ({
    groupId,
    expenseId,
    userId,
    updates,
}) => {
    const client = await pool.connect();

    try {
        await client.query('BEGIN');

        await client.query(
            `
  SELECT id
  FROM groups
  WHERE id = $1
  FOR UPDATE
  `,
            [groupId]
        );

        // 1. Verify active group membership
        const memberCheck = await client.query(
            `SELECT id
             FROM group_members
             WHERE group_id = $1
               AND user_id = $2
               AND status = 'active'`,
            [groupId, userId]
        );

        if (memberCheck.rows.length === 0) {
            throw new Error('You are not an active member of this group.');
        }

        // 2. Fetch existing expense
        const expenseResult = await client.query(
            `SELECT *
             FROM expenses
             WHERE group_id = $1
               AND id = $2
             FOR UPDATE`,
            [groupId, expenseId]
        );

        if (expenseResult.rows.length === 0) {
            throw new Error('Expense not found.');
        }

        const existingExpense = expenseResult.rows[0];

        // 3. Merge existing values with provided updates
        const title = updates.title ?? existingExpense.title;

        const amountInPaise =
            updates.amountInPaise === undefined
                ? Number(existingExpense.amount_in_paise)
                : updates.amountInPaise;

        const paidByMemberId =
            updates.paidByMemberId ?? existingExpense.paid_by_member_id;

        const splitType =
            updates.splitType ?? existingExpense.split_type;

        // 4. Fetch existing splits
        const existingSplitsResult = await client.query(
            `SELECT
                member_id,
                amount_in_paise::text AS amount_in_paise,
                percentage_basis_points
             FROM expense_splits
             WHERE group_id = $1
               AND expense_id = $2`,
            [groupId, expenseId]
        );

        const existingSplits = existingSplitsResult.rows.map(split => ({
            memberId: split.member_id,
            amountInPaise: Number(split.amount_in_paise),
            percentageBasisPoints: split.percentage_basis_points,
        }));

        const splits = updates.splits ?? existingSplits;

        // 5. Validate merged data
        if (typeof title !== 'string' || !title.trim()) {
            throw new Error('Expense title is required.');
        }

        if (!Number.isSafeInteger(amountInPaise) || amountInPaise <= 0) {
            throw new Error('Expense amount must be a positive integer.');
        }

        if (!['equal', 'exact', 'percentage'].includes(splitType)) {
            throw new Error('Invalid split type.');
        }

        // 6. Validate payer
        const payerCheck = await client.query(
            `SELECT id
             FROM group_members
             WHERE group_id = $1
               AND id = $2
               AND status = 'active'`,
            [groupId, paidByMemberId]
        );

        if (payerCheck.rows.length === 0) {
            throw new Error('Invalid payer member.');
        }

        // 7. Validate split members
        const memberIds = splits.map(split => split.memberId);

        if (
            memberIds.some(id => !id) ||
            new Set(memberIds).size !== memberIds.length
        ) {
            throw new Error('Invalid or duplicate split members.');
        }

        const membersCheck = await client.query(
            `SELECT id
             FROM group_members
             WHERE group_id = $1
               AND id = ANY($2::uuid[])
               AND status = 'active'`,
            [groupId, memberIds]
        );

        if (membersCheck.rows.length !== memberIds.length) {
            throw new Error('One or more split members are invalid.');
        }

        // 8. Recalculate splits
        const calculatedSplits = calculateExpenseSplits({
            amountInPaise,
            splitType,
            splits,
        });

        // 9. Update expense
        const updatedExpenseResult = await client.query(
            `UPDATE expenses
             SET
                title = $3,
                amount_in_paise = $4,
                paid_by_member_id = $5,
                split_type = $6,
                updated_at = NOW()
             WHERE group_id = $1
               AND id = $2
             RETURNING *`,
            [
                groupId,
                expenseId,
                title.trim(),
                amountInPaise,
                paidByMemberId,
                splitType,
            ]
        );

        // 10. Replace old splits
        await client.query(
            `DELETE FROM expense_splits
             WHERE group_id = $1
               AND expense_id = $2`,
            [groupId, expenseId]
        );

        for (const split of calculatedSplits) {
            await client.query(
                `INSERT INTO expense_splits (
                    group_id,
                    expense_id,
                    member_id,
                    amount_in_paise,
                    percentage_basis_points
                )
                VALUES ($1, $2, $3, $4, $5)`,
                [
                    groupId,
                    expenseId,
                    split.memberId,
                    split.amountInPaise,
                    split.percentageBasisPoints,
                ]
            );
        }

        await client.query('COMMIT');

        return {
            ...updatedExpenseResult.rows[0],
            splits: calculatedSplits,
        };

    } catch (error) {
        await client.query('ROLLBACK');
        throw error;
    } finally {
        client.release();
    }
};

export const deleteExpenseService = async ({
    groupId,
    expenseId,
    userId,
}) => {
    const client = await pool.connect();

    try {
        await client.query('BEGIN');

        await client.query(
            `
  SELECT id
  FROM groups
  WHERE id = $1
  FOR UPDATE
  `,
            [groupId]
        );

        // 1. Verify active group membership
        const memberCheck = await client.query(
            `SELECT id
             FROM group_members
             WHERE group_id = $1
               AND user_id = $2
               AND status = 'active'`,
            [groupId, userId]
        );

        if (memberCheck.rows.length === 0) {
            throw new Error('You are not an active member of this group.');
        }

        // 2. Delete expense
        const result = await client.query(
            `
  UPDATE expenses
  SET deleted_at = NOW(),
      updated_at = NOW()
  WHERE group_id = $1
    AND id = $2
    AND deleted_at IS NULL
  RETURNING id
  `,
            [groupId, expenseId]
        );

        if (result.rows.length === 0) {
            throw new Error('Expense not found.');
        }

        await client.query('COMMIT');

        return result.rows[0];

    } catch (error) {
        await client.query('ROLLBACK');
        throw error;
    } finally {
        client.release();
    }
};