import 'package:frontend/features/balance/domain/entities/member_balance_entity.dart';

class MemberBalanceModel extends MemberBalanceEntity {
  const MemberBalanceModel({
    required super.memberId,
    required super.memberName,
    required super.memberEmail,
    required super.role,
    required super.status,
    required super.totalPaid,
    required super.totalShare,
    required super.settlementsPaid,
    required super.settlementsReceived,
    required super.toReceive,
    required super.toPay,
    required super.netBalance,
  });

  factory MemberBalanceModel.fromJson(Map<String, dynamic> json) {
    int parseAmount(dynamic value) {
      return int.tryParse(value?.toString() ?? '0') ?? 0;
    }

    return MemberBalanceModel(
      memberId: json['memberId']?.toString() ?? '',

      memberName: json['memberName']?.toString() ?? '',

      memberEmail: json['memberEmail']?.toString() ?? '',

      role: json['role']?.toString() ?? 'member',

      status: json['status']?.toString() ?? 'active',

      totalPaid: parseAmount(json['totalPaidInPaise']),

      totalShare: parseAmount(json['totalShareInPaise']),

      settlementsPaid: parseAmount(json['settlementsPaidInPaise']),

      settlementsReceived: parseAmount(json['settlementsReceivedInPaise']),

      toReceive: parseAmount(json['toReceiveInPaise']),

      toPay: parseAmount(json['toPayInPaise']),

      netBalance: parseAmount(json['netBalanceInPaise']),
    );
  }
}
