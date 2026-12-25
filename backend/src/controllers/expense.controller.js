import {
    createExpenseService,
    getExpenseDetailsService,
    updateExpenseService,
    deleteExpenseService
} from '../services/expense.service.js';

export const createExpense = async (req, res) => {
    try {
        const { groupId } = req.params;
        const userId = req.user.id;

        const {
            title,
            amountInPaise,
            paidByMemberId,
            splitType,
            splits,
        } = req.body;

        const expense = await createExpenseService({
            groupId,
            userId,
            title,
            amountInPaise,
            paidByMemberId,
            splitType,
            splits,
        });

        return res.status(201).json({
            success: true,
            message: 'Expense created successfully.',
            data: expense,
        });

    } catch (error) {
        console.error('Create Expense Error:', error);

        const clientErrors = [
            'Expense amount must be a positive integer.',
            'Expense title is required.',
            'Invalid split type.',
            'At least one split member is required.',
            'You are not an active member of this group.',
            'Invalid payer member.',
            'Invalid or duplicate split members.',
            'One or more split members are invalid.',
            'Invalid exact split amount.',
            'Split amounts must equal the expense amount.',
            'Invalid percentage split.',
            'Percentages must add up to 100%.',
        ];

        const isClientError = clientErrors.includes(error.message);

        return res.status(isClientError ? 400 : 500).json({
            success: false,
            message: error.message || 'Unable to create expense.',
        });
    }
};

export const getExpenseDetails = async (req, res) => {
    try {
        const { groupId, expenseId } = req.params;
        const userId = req.user.id;

        const expense = await getExpenseDetailsService({
            groupId,
            expenseId,
            userId,
        });

        if (!expense) {
            return res.status(404).json({
                success: false,
                message: 'Expense not found.',
            });
        }

        return res.status(200).json({
            success: true,
            message: 'Expense details fetched successfully.',
            data: expense,
        });

    } catch (error) {
        console.error('Get Expense Details Error:', error);

        if (
            error.message ===
            'You are not an active member of this group.'
        ) {
            return res.status(403).json({
                success: false,
                message: error.message,
            });
        }

        return res.status(500).json({
            success: false,
            message: 'Unable to fetch expense details.',
        });
    }
};

export const updateExpense = async (req, res) => {
    try {
        const { groupId, expenseId } = req.params;
        const userId = req.user.id;

        const expense = await updateExpenseService({
            groupId,
            expenseId,
            userId,
            updates: req.body,
        });

        return res.status(200).json({
            success: true,
            message: 'Expense updated successfully.',
            data: expense,
        });

    } catch (error) {
        console.error('Update Expense Error:', error);

        const clientErrors = [
            'You are not an active member of this group.',
            'Expense not found.',
            'Expense title is required.',
            'Expense amount must be a positive integer.',
            'Invalid split type.',
            'At least one split member is required.',
            'Invalid payer member.',
            'Invalid or duplicate split members.',
            'One or more split members are invalid.',
            'Invalid exact split amount.',
            'Split amounts must equal the expense amount.',
            'Invalid percentage split.',
            'Percentages must add up to 100%.',
        ];

        const isClientError = clientErrors.includes(error.message);

        return res.status(isClientError ? 400 : 500).json({
            success: false,
            message: error.message || 'Unable to update expense.',
        });
    }


};

export const deleteExpense = async (req, res) => {
    try {
        const { groupId, expenseId } = req.params;
        const userId = req.user.id;

        await deleteExpenseService({
            groupId,
            expenseId,
            userId,
        });

        return res.status(200).json({
            success: true,
            message: 'Expense deleted successfully.',
        });

    } catch (error) {
        console.error('Delete Expense Error:', error);

        if (
            error.message ===
            'You are not an active member of this group.'
        ) {
            return res.status(403).json({
                success: false,
                message: error.message,
            });
        }

        if (error.message === 'Expense not found.') {
            return res.status(404).json({
                success: false,
                message: error.message,
            });
        }

        return res.status(500).json({
            success: false,
            message: 'Unable to delete expense.',
        });
    }
};