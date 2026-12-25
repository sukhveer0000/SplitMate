import 'package:frontend/features/expenses/domain/entities/expense_entity.dart';
import 'package:frontend/features/expenses/domain/entities/expense_split_entity.dart';

class ExpenseModel extends ExpenseEntity {
  const ExpenseModel({
    required super.id,
    required super.groupId,
    required super.title,
    required super.amountInPaise,
    required super.paidByMemberId,
    required super.paidByName,
    required super.createdAt,
    required super.splits,
    super.splitType,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    final splitsJson = json['splits'] as List<dynamic>? ?? [];

    return ExpenseModel(
      id: json['id'].toString(),
      groupId: (json['group_id'] ?? json['groupId']).toString(),
      title: json['title'] ?? '',
      amountInPaise: int.parse(json['amount_in_paise'].toString()),
      paidByMemberId: (json['paid_by_member_id'] ?? json['paidByMemberId'])
          .toString(),
      paidByName: json['paid_by_name'] ?? 'Unknown',
      createdAt: DateTime.parse(
        (json['created_at'] ?? json['createdAt']).toString(),
      ),
      splitType: ExpenseSplitType.values.firstWhere(
        (type) => type.name == json['split_type'],
        orElse: () => ExpenseSplitType.equal,
      ),
      splits: splitsJson.map((item) {
        final split = Map<String, dynamic>.from(item);

        final percentageBasisPoints =
            split['percentageBasisPoints'] ?? split['percentage_basis_points'];

        return ExpenseSplitEntity(
          memberId: (split['memberId'] ?? split['member_id']).toString(),
          memberName: (split['memberName'] ?? split['member_name'] ?? '')
              .toString(),
          amountInPaise: int.parse(
            (split['amountInPaise'] ?? split['amount_in_paise'] ?? 0)
                .toString(),
          ),
          percentage: percentageBasisPoints == null
              ? null
              : (int.parse(percentageBasisPoints.toString()) / 100),
        );
      }).toList(),
    );
  }
}
