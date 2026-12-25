import express from 'express';

import {
    createExpense,
    getExpenseDetails,
    updateExpense,
    deleteExpense
} from '../controllers/expense.controller.js';

import { authenticateUser } from '../middlewares/auth.middleware.js';

const router = express.Router();

router.post('/:groupId/expenses', authenticateUser, createExpense);
router.get(
    '/:groupId/expenses/:expenseId',
    authenticateUser,
    getExpenseDetails
);
router.patch(
    '/:groupId/expenses/:expenseId',
    authenticateUser,
    updateExpense
);
router.delete(
    '/:groupId/expenses/:expenseId',
    authenticateUser,
    deleteExpense
);

export default router;