import 'dart:developer';

import 'package:frontend/features/groups/domain/entities/group_entity.dart';

class GroupModel extends GroupEntity {
  const GroupModel({
    required super.id,
    required super.name,
    required super.description,
    required super.createdAt,
    super.memberCount,
    super.currencyCode,
    super.expenseCount,
    super.totalSpentInPaise,
    super.currentUserRole,
  });

  factory GroupModel.fromJson(Map<String, dynamic> json) {
    log('GROUP API JSON: $json');
    log('CURRENT USER ROLE: ${json['current_user_role']}');
    return GroupModel(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
      memberCount: int.tryParse(json['member_count']?.toString() ?? '1') ?? 1,
      currencyCode: json['currency_code'] ?? 'INR',
      expenseCount: int.tryParse(json['expense_count']?.toString() ?? '0') ?? 0,
      totalSpentInPaise:
          int.tryParse(json['total_spent_in_paise']?.toString() ?? '0') ?? 0,
      currentUserRole: json['current_user_role'],
    );
  }
}
