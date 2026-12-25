abstract class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';

  // Authentication
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';

  // Main
  static const main = '/main';

  // Groups
  static const groups = '/groups';
  static const addMember = '/add-member';
  static const createGroup = '/create-group';
  static const groupDetails = '/group-details';
  static const groupMembers = '/group-members';
  static const inviteMembers = '/invite-members';

  // Expenses
  static const expenses = '/expenses';
  static const addExpense = '/add-expense';
  static const expenseDetails = '/expense-details';
  static const editExpense = '/edit-expense';

  // Settlements
  static const balances = '/balances';
  static const settleUp = '/settle-up';

  // Other
  static const activity = '/activity';
  static const notifications = '/notifications';
  static const profile = '/profile';
  static const editProfile = '/edit-profile';
  static const settings = '/settings';
}
