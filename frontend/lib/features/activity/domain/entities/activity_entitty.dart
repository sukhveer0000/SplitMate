enum ActivityType {
  expenseAdded,
  settlementRecorded,
  memberAdded,
  groupCreated,
  memberRemoved
}

class ActivityEntity {
  final String id;
  final String groupId;
  final String title;
  final String description;
  final ActivityType type;
  final int? amountInPaise;
  final DateTime createdAt;

  const ActivityEntity({
    required this.id,
    required this.groupId,
    required this.title,
    required this.description,
    required this.type,
    this.amountInPaise,
    required this.createdAt,
  });
}
