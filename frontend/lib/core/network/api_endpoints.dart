class ApiEndpoints {
  ApiEndpoints._();

  // static const String baseUrl = 'http://localhost:5000/api';
  static const String baseUrl = 'http://10.82.231.93:5000/api';

  // Authentication
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String me = '/auth/me';

  // Groups
  static const String groups = '/groups';

  // Group Details
  static String groupDetails(String groupId) => '/groups/$groupId';

  // Group Members
  static String groupMembers(String groupId) => '/groups/$groupId/members';

  // Add Group Member
  static String addGroupMember(String groupId) => '/groups/$groupId/members';

  // Remove Group Member
  static String removeGroupMember(String groupId, String memberId) =>
      '/groups/$groupId/members/$memberId';

  static String groupExpenses(String groupId) => '/groups/$groupId/expenses';

  static String expenseDetails(String groupId, String expenseId) =>
      '/groups/$groupId/expenses/$expenseId';

  static String updateExpense(String groupId, String expenseId) =>
      '/groups/$groupId/expenses/$expenseId';

  static String deleteExpense(String groupId, String expenseId) =>
      '/groups/$groupId/expenses/$expenseId';

  // Group Balances
  static String groupBalances(String groupId) => '/groups/$groupId/balances';

  static String memberBalance(String groupId, String memberId) =>
      '/groups/$groupId/balances/$memberId';

  // Simplified Debts
  static String groupDebts(String groupId) => '/groups/$groupId/debts';

  // Settlements
  static String groupSettlements(String groupId) =>
      '/groups/$groupId/settlements';

  static String settlementDetails(String groupId, String settlementId) =>
      '/groups/$groupId/settlements/$settlementId';

  static String deleteSettlement(String groupId, String settlementId) =>
      '/groups/$groupId/settlements/$settlementId';
}
