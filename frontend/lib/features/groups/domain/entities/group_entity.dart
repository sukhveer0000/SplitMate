class GroupEntity {
  final String id;
  final String name;
  final String description;
  final DateTime createdAt;
  final int memberCount;
  
  final String currencyCode;
  final int expenseCount;
  final int totalSpentInPaise;
  final String? currentUserRole;

  const GroupEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
    this.memberCount = 1,
    this.currencyCode = 'INR',
    this.expenseCount = 0,
    this.totalSpentInPaise = 0,
    this.currentUserRole,
  });
}