import express from 'express';

import {
    register,
    login,
} from '../controllers/auth.controller.js';

import { authenticateUser } from '../middlewares/auth.middleware.js';

import pool from '../config/db.js';

const router = express.Router();

router.post('/register', register);

router.post('/login', login);

router.get('/me', authenticateUser, async (req, res) => {
    try {
        const result = await pool.query(
            `SELECT id, full_name, username, email, profile_image, created_at
             FROM users
             WHERE id = $1`,
            [req.user.id]
        );

        if (result.rows.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'User not found',
            });
        }

        return res.status(200).json({
            success: true,
            data: result.rows[0],
        });

    } catch (error) {
        console.error(error);

        return res.status(500).json({
            success: false,
            message: 'Internal server error',
        });
    }
});

export default router;