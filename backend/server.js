import dotenv from 'dotenv';
dotenv.config();
import { checkDatabaseConnection } from './src/config/db.js';
import app from './src/app.js';

const PORT = process.env.PORT || 5000;

const startServer = async () => {
    try {
        await checkDatabaseConnection()

        app.listen(PORT, '0.0.0.0', () => {
            console.log(`SplitMate server running on port ${PORT}`);
        });

    } catch (error) {
        console.error('Unable to start server:', error.message)
        process.exit(1)
    }
}

startServer()
