# SplitMate – Shared Expense Management App

SplitMate is a full-stack expense-sharing application built with Flutter and Node.js that helps users manage shared expenses, track group balances, and settle debts effortlessly.

Whether you're planning a trip, sharing an apartment, or managing expenses with friends, SplitMate makes expense tracking and financial management simple and transparent.

## 🚀 Features

### 🔐 Authentication
- User registration and login.
- Secure authentication using backend APIs.
- User profile management.

### 👥 Group Management
- Create and manage expense groups.
- View group details.
- Manage group members.
- Track group-wise expenses.

### 💰 Expense Management
- Add expenses to groups.
- Specify who paid for an expense.
- Select members who participated in an expense.
- Automatically calculate individual expense shares.
- Edit and delete expenses.
- Track expense history.

### 📊 Balance Management
- Calculate individual member balances.
- Track total contributions and expenses.
- Identify who owes money and who should receive money.
- View simplified debt information.

### 💳 Settlement Management
- Record payments between group members.
- View settlement history.
- Track outstanding balances.
- Delete recorded settlements.

### 📱 User Interface
- Reactive UI using GetX.
- Organized dashboard.
- Group-wise expense tracking.
- Light and dark theme support.

## 🛠️ Tech Stack

### Frontend
- Flutter
- Dart
- GetX – State Management
- Dio – API Integration
- Clean Architecture
- Repository Pattern

### Backend
- Node.js
- Express.js
- PostgreSQL
- RESTful APIs
- SQL Transactions

### Development Tools
- Visual Studio Code
- Android Studio
- Postman
- Git & GitHub

## 🏗️ Project Architecture

SplitMate follows Clean Architecture to maintain separation of concerns, scalability, and maintainability.

### Flutter Frontend

```text
lib/
├── app/
│   ├── bindings/
│   └── routes/
│
├── core/
│   ├── network/
│   └── services/
│
├── features/
│   ├── auth/
│   ├── home/
│   ├── groups/
│   ├── group_members/
│   ├── expenses/
│   ├── balance/
│   ├── settlement/
│   ├── activity/
│   ├── notifications/
│   └── profile/
│
└── main.dart
```

Each feature follows a layered architecture:

```text
feature/
├── data/
│   ├── models/
│   └── repositories/
│
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
│
└── presentation/
    ├── controllers/
    └── screens/
```

### Backend Architecture

The backend follows a layered architecture:

```text
Routes
   ↓
Middleware
   ↓
Controllers
   ↓
Services
   ↓
PostgreSQL Database
```

- **Routes:** Define API endpoints.
- **Middleware:** Handle authentication and request validation.
- **Controllers:** Handle HTTP requests and responses.
- **Services:** Contain business logic and database operations.
- **Database:** Stores application data using PostgreSQL.

## ⚙️ Getting Started

### Prerequisites

Make sure you have installed:

- Flutter SDK
- Dart SDK
- Node.js
- PostgreSQL
- Git

### 1. Clone the Repository

```bash
git clone YOUR_REPOSITORY_URL
```

### 2. Setup Backend

Navigate to the backend directory:

```bash
cd backend
```

Install dependencies:

```bash
npm install
```

Create a `.env` file in the backend root directory:

```env
PORT=5000
DATABASE_URL=your_postgresql_connection_string
JWT_SECRET=your_jwt_secret
```

Configure your PostgreSQL database and execute the database schema/migrations provided in the project.

Start the backend server:

```bash
npm run dev
```

### 3. Setup Flutter Application

Navigate to the Flutter project directory:

```bash
cd frontend
```

Install dependencies:

```bash
flutter pub get
```

Configure the backend API base URL according to your environment.

For example:

```dart
static const String baseUrl = 'http://YOUR_LOCAL_IP:5000/api';
```

For Android Emulator, you can generally use:

```dart
static const String baseUrl = 'http://10.0.2.2:5000/api';
```

Run the application:

```bash
flutter run
```

## 🧮 Balance Calculation

SplitMate calculates individual member balances based on:

- Total expenses paid by each member.
- Each member's share of group expenses.
- Settlements made between members.
- Settlements received from other members.

The net balance is calculated as:

```text
Net Balance =
Total Paid
- Total Share
+ Settlements Paid
- Settlements Received
```

A positive balance indicates that the member should receive money, while a negative balance indicates that the member needs to pay.

All monetary values are stored in paise to avoid floating-point precision issues.

## 🔮 Future Improvements

- Group invitation links.
- Advanced group permissions and ownership management.
- Expense categories and receipt uploads.
- Push notifications using Firebase Cloud Messaging.
- Expense analytics and monthly reports.
- Automated testing.
- Production deployment.

## 🎯 Project Objective

The primary objective of SplitMate is to build a practical full-stack application while exploring mobile application development, REST API design, database management, financial calculations, and scalable software architecture.

## 👨‍💻 Author

**Sukhveer Singh**

Flutter Developer | Full-Stack Mobile Development Enthusiast

---

⭐ If you find this project interesting, consider giving it a star!
