import { z } from 'zod';

export const createGroupSchema = z.object({
  name: z
    .string()
    .trim()
    .min(2, 'Group name must contain at least 2 characters')
    .max(100, 'Group name is too long'),

  description: z
    .string()
    .trim()
    .max(500, 'Description is too long')
    .optional()
    .default(''),

  currencyCode: z
    .string()
    .length(3, 'Currency code must contain 3 characters')
    .default('INR'),
});

export const addGroupMemberSchema = z.object({
  email: z
    .string()
    .trim()
    .email('Please enter a valid email address')
    .max(255),
});
