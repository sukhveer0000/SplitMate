import pool from '../config/db.js';

// --------------------------------------------------
// VERIFY GROUP MEMBERSHIP
// --------------------------------------------------

const verifyGroupMembership = async (queryable, groupId, userId) => {
  const result = await queryable.query(
    `
    SELECT id, role
    FROM group_members
    WHERE group_id = $1
      AND user_id = $2
      AND status = 'active'
    `,
    [groupId, userId]
  );

  if (!result.rowCount) {
    const error = new Error(
      'You are not an active member of this group'
    );
    error.statusCode = 403;
    throw error;
  }

  return result.rows[0];
};


// --------------------------------------------------
// CALCULATE GROUP BALANCES
// --------------------------------------------------

export const calculateGroupBalances = async (queryable, groupId) => {
  const result = await queryable.query(
    `
    WITH paid AS (
      SELECT
        paid_by_member_id AS member_id,
        SUM(amount_in_paise) AS total_paid
      FROM expenses
      WHERE group_id = $1
        AND deleted_at IS NULL
      GROUP BY paid_by_member_id
    ),

    shares AS (
      SELECT
        es.member_id,
        SUM(es.amount_in_paise) AS total_share
      FROM expense_splits es
      INNER JOIN expenses e
        ON e.id = es.expense_id
        AND e.group_id = es.group_id
      WHERE es.group_id = $1
        AND e.deleted_at IS NULL
      GROUP BY es.member_id
    ),

    settlements_paid AS (
      SELECT
        from_member_id AS member_id,
        SUM(amount_in_paise) AS total_paid
      FROM settlements
      WHERE group_id = $1
      GROUP BY from_member_id
    ),

    settlements_received AS (
      SELECT
        to_member_id AS member_id,
        SUM(amount_in_paise) AS total_received
      FROM settlements
      WHERE group_id = $1
      GROUP BY to_member_id
    )

    SELECT
      gm.id AS member_id,
      gm.name AS member_name,
      gm.email AS member_email,
      gm.role,
      gm.status,

      COALESCE(p.total_paid, 0)::text AS total_paid_in_paise,

      COALESCE(s.total_share, 0)::text AS total_share_in_paise,

      COALESCE(sp.total_paid, 0)::text AS settlements_paid_in_paise,

      COALESCE(sr.total_received, 0)::text AS settlements_received_in_paise,

      (
        COALESCE(p.total_paid, 0)
        - COALESCE(s.total_share, 0)
        + COALESCE(sp.total_paid, 0)
        - COALESCE(sr.total_received, 0)
      )::text AS net_balance_in_paise

    FROM group_members gm

    LEFT JOIN paid p
      ON p.member_id = gm.id

    LEFT JOIN shares s
      ON s.member_id = gm.id

    LEFT JOIN settlements_paid sp
      ON sp.member_id = gm.id

    LEFT JOIN settlements_received sr
      ON sr.member_id = gm.id

    WHERE gm.group_id = $1
      AND gm.status IN ('active', 'removed')

    ORDER BY gm.joined_at ASC
    `,
    [groupId]
  );

  let totalToReceive = 0n;
  let totalToPay = 0n;
  let totalNetBalance = 0n;

  const members = result.rows.map((row) => {
    const totalPaid = BigInt(row.total_paid_in_paise);
    const totalShare = BigInt(row.total_share_in_paise);

    const settlementsPaid = BigInt(
      row.settlements_paid_in_paise
    );

    const settlementsReceived = BigInt(
      row.settlements_received_in_paise
    );

    const netBalance =
      totalPaid -
      totalShare +
      settlementsPaid -
      settlementsReceived;

    const toReceive = netBalance > 0n ? netBalance : 0n;
    const toPay = netBalance < 0n ? -netBalance : 0n;

    totalToReceive += toReceive;
    totalToPay += toPay;
    totalNetBalance += netBalance;

    return {
      memberId: row.member_id,
      memberName: row.member_name,
      memberEmail: row.member_email,
      role: row.role,
      status: row.status,

      totalPaidInPaise: totalPaid.toString(),
      totalShareInPaise: totalShare.toString(),

      settlementsPaidInPaise: settlementsPaid.toString(),
      settlementsReceivedInPaise: settlementsReceived.toString(),

      toReceiveInPaise: toReceive.toString(),
      toPayInPaise: toPay.toString(),

      netBalanceInPaise: netBalance.toString(),
    };
  });

  // --------------------------------------------------
  // BALANCE CONSISTENCY VALIDATION
  // --------------------------------------------------

  if (totalNetBalance !== 0n) {
    const error = new Error(
      'Group balances are inconsistent. Total member balances do not equal zero.'
    );

    error.statusCode = 500;
    throw error;
  }

  return {
    members,

    summary: {
      totalToReceiveInPaise: totalToReceive.toString(),
      totalToPayInPaise: totalToPay.toString(),
      netBalanceInPaise: totalNetBalance.toString(),
    },
  };
};


// --------------------------------------------------
// GET GROUP BALANCES
// --------------------------------------------------

export const getGroupBalancesService = async (groupId, userId) => {
  await verifyGroupMembership(pool, groupId, userId);

  return calculateGroupBalances(pool, groupId);
};


// --------------------------------------------------
// GET INDIVIDUAL MEMBER BALANCE
// --------------------------------------------------

export const getMemberBalanceService = async ({
  groupId,
  memberId,
  userId,
}) => {
  await verifyGroupMembership(pool, groupId, userId);

  const result = await calculateGroupBalances(pool, groupId);

  const member = result.members.find(
    (item) => item.memberId === memberId
  );

  if (!member) {
    const error = new Error('Member not found');
    error.statusCode = 404;
    throw error;
  }

  return member;
};


// --------------------------------------------------
// GENERATE SIMPLIFIED DEBTS
// --------------------------------------------------

export const generateSimplifiedDebts = (members) => {
  const debtors = [];
  const creditors = [];

  let totalDebtors = 0n;
  let totalCreditors = 0n;

  for (const member of members) {
    const balance = BigInt(member.netBalanceInPaise);

    if (balance < 0n) {
      const amount = -balance;

      debtors.push({
        memberId: member.memberId,
        memberName: member.memberName,
        amount,
      });

      totalDebtors += amount;
    } else if (balance > 0n) {
      creditors.push({
        memberId: member.memberId,
        memberName: member.memberName,
        amount: balance,
      });

      totalCreditors += balance;
    }
  }

  // Every rupee owed must be received by another member.
  if (totalDebtors !== totalCreditors) {
    const error = new Error(
      'Cannot generate debts because group balances are inconsistent.'
    );

    error.statusCode = 500;
    throw error;
  }

  const debts = [];

  let debtorIndex = 0;
  let creditorIndex = 0;

  while (
    debtorIndex < debtors.length &&
    creditorIndex < creditors.length
  ) {
    const debtor = debtors[debtorIndex];
    const creditor = creditors[creditorIndex];

    const amount =
      debtor.amount < creditor.amount
        ? debtor.amount
        : creditor.amount;

    if (amount > 0n) {
      debts.push({
        fromMemberId: debtor.memberId,
        fromMemberName: debtor.memberName,

        toMemberId: creditor.memberId,
        toMemberName: creditor.memberName,

        amountInPaise: amount.toString(),
      });
    }

    debtor.amount -= amount;
    creditor.amount -= amount;

    if (debtor.amount === 0n) {
      debtorIndex++;
    }

    if (creditor.amount === 0n) {
      creditorIndex++;
    }
  }

  return debts;
};


// --------------------------------------------------
// GET WHO OWES WHOM
// --------------------------------------------------

export const getGroupDebtsService = async (groupId, userId) => {
  await verifyGroupMembership(pool, groupId, userId);

  const result = await calculateGroupBalances(pool, groupId);

  return {
    debts: generateSimplifiedDebts(result.members),
  };
};