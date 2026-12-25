import { Router } from 'express';

import {
    createGroup,
    getMyGroups,
    getGroupDetails,
    getGroupMembers,
    getGroupExpenses,
    addGroupMember,
    removeGroupMember
} from '../controllers/group.controller.js';

import {
    getGroupBalances,
    getMemberBalance,
    getGroupDebts,
} from '../controllers/balance.controller.js';

import {
    createSettlement,
    getGroupSettlements,
    getSettlementDetails,
    deleteSettlement,
} from '../controllers/settlement.controller.js';

import { authenticateUser } from '../middlewares/auth.middleware.js';

const router = Router();

router.use(authenticateUser);

router.post('/', createGroup);
router.get('/', getMyGroups);

router.get('/:groupId', getGroupDetails);
router.get('/:groupId/members', getGroupMembers);
router.get('/:groupId/expenses', getGroupExpenses);
router.post('/:groupId/members', addGroupMember);
router.delete('/:groupId/members/:memberId', removeGroupMember);

// Balance routes
router.get('/:groupId/balances', getGroupBalances);

router.get(
    '/:groupId/balances/:memberId',
    getMemberBalance
);

router.get('/:groupId/debts', getGroupDebts);


// Settlement routes
router.post('/:groupId/settlements', createSettlement);

router.get('/:groupId/settlements', getGroupSettlements);

router.get(
    '/:groupId/settlements/:settlementId',
    getSettlementDetails
);

router.delete(
    '/:groupId/settlements/:settlementId',
    deleteSettlement
);

export default router;