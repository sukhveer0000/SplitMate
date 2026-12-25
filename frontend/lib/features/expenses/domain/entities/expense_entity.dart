import 'package:frontend/features/expenses/domain/entities/expense_split_entity.dart';

enum ExpenseSplitType { equal, exact, percentage }

class ExpenseEntity {
  final String id;
  final String groupId;
  final String title;
  final int amountInPaise;
  final String paidByMemberId;
  final String paidByName;
  final DateTime createdAt;
  final List<ExpenseSplitEntity> splits;
  final ExpenseSplitType splitType;

  const ExpenseEntity({
    required this.id,
    required this.groupId,
    required this.title,
    required this.amountInPaise,
    required this.paidByMemberId,
    required this.paidByName,
    required this.createdAt,
    required this.splits,
    this.splitType = ExpenseSplitType.equal,
  });
}
