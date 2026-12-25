import { z } from 'zod';

export const registerSchema = z.object({
    fullName: z.string()
        .trim()
        .min(2, 'Name must contain at least 2 characters')
        .max(100),

    username: z.string()
        .trim()
        .min(3, 'Username must contain at least 3 characters')
        .max(50)
        .regex(/^[a-zA-Z0-9_]+$/, 'Invalid username'),

    email: z.string()
        .trim()
        .email('Invalid email address'),

    password: z.string()
        .min(8, 'Password must contain at least 8 characters'),
});

export const loginSchema = z.object({
    email: z.string()
        .trim()
        .email('Invalid email address'),

    password: z.string()
        .min(1, 'Password is required'),
});