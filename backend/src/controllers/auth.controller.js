import {
    registerSchema,
    loginSchema,
} from '../validators/auth.validator.js';

import {
    registerUser,
    loginUser,
} from '../services/auth.service.js';


export const register = async (req, res) => {
    try {
        const validation = registerSchema.safeParse(req.body);

        if (!validation.success) {
            return res.status(400).json({
                success: false,
                message: 'Validation failed',
                errors: validation.error.flatten().fieldErrors,
            });
        }

        const user = await registerUser(validation.data);

        return res.status(201).json({
            success: true,
            message: 'Account created successfully',
            data: user,
        });

    } catch (error) {
        console.error('Register error:', error);

        if (error.code === '23505') {
            return res.status(409).json({
                success: false,
                message: 'Email or username already exists',
            });
        }

        return res.status(500).json({
            success: false,
            message: error.message || 'Internal server error',
        });
    }
};


export const login = async (req, res) => {
    try {
        const validation = loginSchema.safeParse(req.body);

        if (!validation.success) {
            return res.status(400).json({
                success: false,
                message: 'Validation failed',
                errors: validation.error.flatten().fieldErrors,
            });
        }

        const result = await loginUser(validation.data);

        
        return res.status(200).json({
            success: true,
            message: 'Login successful',
            data: result,
        });

    } catch (error) {
        console.error('Login error:', error);

        if (error.message === 'Invalid email or password') {
            return res.status(401).json({
                success: false,
                message: error.message,
            });
        }

        return res.status(500).json({
            success: false,
            message: 'Internal server error',
        });
    }
};