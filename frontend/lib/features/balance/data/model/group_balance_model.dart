import 'package:frontend/features/balance/domain/entities/group_balance_entity.dart';

import 'member_balance_model.dart';

class GroupBalanceModel extends GroupBalanceEntity {
  const GroupBalanceModel({
    required super.members,
    required super.totalToReceive,
    required super.totalToPay,
    required super.netBalance,
  });

  factory GroupBalanceModel.fromJson(Map<String, dynamic> json) {
    final membersJson = json['members'] as List? ?? [];

    final summary = json['summary'] is Map
        ? Map<String, dynamic>.from(json['summary'])
        : <String, dynamic>{};

    int parseAmount(dynamic value) {
      return int.tryParse(value?.toString() ?? '0') ?? 0;
    }

    return GroupBalanceModel(
      members: membersJson
          .map(
            (member) =>
                MemberBalanceModel.fromJson(Map<String, dynamic>.from(member)),
          )
          .toList(),

      totalToReceive: parseAmount(summary['totalToReceiveInPaise']),

      totalToPay: parseAmount(summary['totalToPayInPaise']),

      netBalance: parseAmount(summary['netBalanceInPaise']),
    );
  }
}
