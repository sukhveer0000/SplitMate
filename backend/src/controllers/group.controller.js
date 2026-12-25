import {
    createGroupService,
    getMyGroupsService,
} from '../services/group.service.js';

import {
    getGroupDetailsService,
    getGroupMembersService,
    getGroupExpensesService,
    addGroupMemberService,
    removeGroupMemberService,

} from '../services/group.service.js';

import { addGroupMemberSchema } from '../validators/group.validator.js';

import { createGroupSchema } from '../validators/group.validator.js';

export const createGroup = async (req, res) => {
    try {
        const validation = createGroupSchema.safeParse(req.body);

        if (!validation.success) {
            return res.status(400).json({
                success: false,
                message: 'Validation failed',
                errors: validation.error.flatten().fieldErrors,
            });
        }

        const group = await createGroupService({
            ...validation.data,
            userId: req.user.id,
        });

        return res.status(201).json({
            success: true,
            message: 'Group created successfully',
            data: group,
        });
    } catch (error) {
        console.error('Create Group Error:', error);

        return res.status(500).json({
            success: false,
            message: 'Failed to create group',
        });
    }
};

export const getMyGroups = async (req, res) => {
    try {
        const groups = await getMyGroupsService(req.user.id);

        return res.status(200).json({
            success: true,
            message: 'Groups fetched successfully',
            data: groups,
        });
    } catch (error) {
        console.error('Get My Groups Error:', error);

        return res.status(500).json({
            success: false,
            message: 'Failed to fetch groups',
        });
    }
};

export const getGroupDetails = async (req, res) => {
    try {
        console.log('GET GROUP DETAILS API HIT');
        console.log('Group ID:', req.params.groupId);
        console.log('User ID:', req.user.id);
        const group = await getGroupDetailsService(
            req.params.groupId,
            req.user.id
        );

        if (!group) {
            return res.status(404).json({
                success: false,
                message: 'Group not found',
            });
        }

        return res.status(200).json({
            success: true,
            message: 'Group details fetched successfully',
            data: group,
        });

    } catch (error) {
        console.error('Get Group Details Error:', error);

        return res.status(500).json({
            success: false,
            message: 'Failed to fetch group details',
        });
    }
};

export const getGroupMembers = async (req, res) => {
    try {
        const limit = req.query.limit
            ? parseInt(req.query.limit, 10)
            : null;

        if (limit !== null && (!Number.isInteger(limit) || limit <= 0 || limit > 100)) {
            return res.status(400).json({
                success: false,
                message: 'Limit must be between 1 and 100.',
            });
        }

        const members = await getGroupMembersService(
            req.params.groupId,
            req.user.id,
            limit
        );

        return res.status(200).json({
            success: true,
            message: 'Group members fetched successfully',
            data: members,
        });

    } catch (error) {
        console.error('Get Group Members Error:', error);

        return res.status(500).json({
            success: false,
            message: 'Failed to fetch group members',
        });
    }
};

// Get group expenses
export const getGroupExpenses = async (req, res, next) => {
    try {
        const { groupId } = req.params;

        // Read optional limit parameter
        const limit = req.query.limit
            ? parseInt(req.query.limit, 10)
            : null;

        // Validate limit
        if (
            limit !== null &&
            (!Number.isInteger(limit) || limit <= 0 || limit > 100)
        ) {
            return res.status(400).json({
                success: false,
                message: 'Limit must be between 1 and 100.',
            });
        }

        const expenses = await getGroupExpensesService(
            groupId,
            req.user.id,
            limit
        );

        return res.status(200).json({
            success: true,
            message: 'Group expenses fetched successfully.',
            data: expenses,
        });
    } catch (error) {
        next(error);
    }
};

export const addGroupMember = async (req, res) => {
    try {
        const validation = addGroupMemberSchema.safeParse(req.body);

        if (!validation.success) {
            return res.status(400).json({
                success: false,
                message: 'Validation failed',
                errors: validation.error.flatten().fieldErrors,
            });
        }

        const member = await addGroupMemberService({
            groupId: req.params.groupId,
            userId: req.user.id,
            email: validation.data.email,
        });

        return res.status(201).json({
            success: true,
            message: 'Member added successfully',
            data: member,
        });

    } catch (error) {
        console.error('Add Group Member Error:', error);

        return res.status(error.statusCode || 500).json({
            success: false,
            message: error.message || 'Failed to add member',
        });
    }
};

export const removeGroupMember = async (req, res) => {
    try {
        const result = await removeGroupMemberService({
            groupId: req.params.groupId,
            memberId: req.params.memberId,
            userId: req.user.id,
        });

        return res.status(200).json({
            success: true,
            message: 'Member removed successfully',
            data: result,
        });

    } catch (error) {
        console.error('Remove Group Member Error:', error);

        return res.status(error.statusCode || 500).json({
            success: false,
            message: error.message || 'Failed to remove member',
        });
    }
};
