import pool from '../config/db.js';
import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';

export const registerUser = async ({
    fullName,
    username,
    email,
    password,
}) => {

    const normalizedEmail = email.trim().toLowerCase();
    const normalizedUsername = username.trim().toLowerCase();

    const existingUser = await pool.query(
        `SELECT id FROM users
         WHERE email = $1 OR username = $2`,
        [normalizedEmail, normalizedUsername]
    );

    if (existingUser.rows.length > 0) {
        throw new Error('Email or username already exists');
    }

    const passwordHash = await bcrypt.hash(password, 12);

    const result = await pool.query(
        `INSERT INTO users
         (full_name, username, email, password_hash)
         VALUES ($1, $2, $3, $4)
         RETURNING id, full_name, username, email, profile_image, created_at`,
        [
            fullName.trim(),
            normalizedUsername,
            normalizedEmail,
            passwordHash,
        ]
    );

    const user = result.rows[0];

    const token = jwt.sign({ sub: user.id }, process.env.JWT_SECRET, { expiresIn: process.env.JWT_EXPIRES_IN || '7d' })

    return { user, token }

};


export const loginUser = async ({ email, password }) => {

    const normalizedEmail = email.trim().toLowerCase();

    const result = await pool.query(
        `SELECT * FROM users WHERE email = $1`,
        [normalizedEmail]
    );

    if (result.rows.length === 0) {
        throw new Error('Invalid email or password');
    }

    const user = result.rows[0];

    const isPasswordValid = await bcrypt.compare(
        password,
        user.password_hash
    );

    if (!isPasswordValid) {
        throw new Error('Invalid email or password');
    }

    const token = jwt.sign(
        {
            sub: user.id,
        },
        process.env.JWT_SECRET,
        {
            expiresIn: process.env.JWT_EXPIRES_IN || '7d',
        }
    );

    const {
        password_hash,
        ...safeUser
    } = user;

    return {
        user: safeUser,
        token,
    };
};