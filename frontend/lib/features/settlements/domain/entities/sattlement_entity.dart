class SettlementEntity {
  final String id;
  final String groupId;
  final String fromMemberId;
  final String fromMemberName;
  final String toMemberId;
  final String toMemberName;
  final int amountInPaise;
  final DateTime settledAt;

  const SettlementEntity({
    required this.id,
    required this.groupId,
    required this.fromMemberId,
    required this.fromMemberName,
    required this.toMemberId,
    required this.toMemberName,
    required this.amountInPaise,
    required this.settledAt,
  });
}
