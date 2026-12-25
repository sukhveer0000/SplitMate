class ExpenseSplitEntity {
  final String memberId;
  final String memberName;
  final int amountInPaise;
  final double? percentage;

  const ExpenseSplitEntity({
    required this.memberId,
    required this.memberName,
    required this.amountInPaise,
    this.percentage,
  });
}
