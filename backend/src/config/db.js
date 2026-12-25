import dotenv from 'dotenv';
import pg from 'pg';

dotenv.config();

const { Pool } = pg

if (!process.env.DATABASE_URL) {
    console.log(process.env.DATABASE_URL)
    throw new Error('DATABASE_URL is missing from environment variables')
}

const pool = new Pool({
    connectionString: process.env.DATABASE_URL
})

pool.on('error', (error) => {
    console.log('Unexpected database pool error:', error)
})

export const checkDatabaseConnection = async () => {
    try {
        const result = await pool.query('SELECT NOW()')

        console.log('PostgeSQL connected successfully')
        console.log('Database time:', result.rows[0].now)

        return

    } catch (error) {
        console.error('Database connection failed:', error.message)
        throw error
    }
}

export default pool