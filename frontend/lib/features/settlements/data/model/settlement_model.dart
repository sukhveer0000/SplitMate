import 'package:frontend/features/settlements/domain/entities/sattlement_entity.dart';

class SettlementModel extends SettlementEntity {
  const SettlementModel({
    required super.id,
    required super.groupId,
    required super.fromMemberId,
    required super.fromMemberName,
    required super.toMemberId,
    required super.toMemberName,
    required super.amountInPaise,
    required super.settledAt,
  });

  factory SettlementModel.fromJson(Map<String, dynamic> json) {
    final settledAt = DateTime.tryParse(json['settled_at']?.toString() ?? '');

    if (settledAt == null) {
      throw FormatException('Invalid settled_at in settlement response');
    }

    return SettlementModel(
      id: json['id']?.toString() ?? '',
      groupId: json['group_id']?.toString() ?? '',
      fromMemberId: json['from_member_id']?.toString() ?? '',
      fromMemberName: json['from_member_name']?.toString() ?? '',
      toMemberId: json['to_member_id']?.toString() ?? '',
      toMemberName: json['to_member_name']?.toString() ?? '',
      amountInPaise:
          int.tryParse(json['amount_in_paise']?.toString() ?? '0') ?? 0,
      settledAt: settledAt,
    );
  }
}
