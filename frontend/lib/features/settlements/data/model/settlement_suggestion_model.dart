import 'package:frontend/features/settlements/domain/entities/settlement_suggestion_entity.dart';

class SettlementSuggestionModel extends SettlementSuggestionEntity {
  const SettlementSuggestionModel({
    required super.fromMemberId,
    required super.fromMemberName,
    required super.toMemberId,
    required super.toMemberName,
    required super.amountInPaise,
  });

  factory SettlementSuggestionModel.fromJson(Map<String, dynamic> json) {
    return SettlementSuggestionModel(
      fromMemberId: json['fromMemberId']?.toString() ?? '',
      fromMemberName: json['fromMemberName']?.toString() ?? '',
      toMemberId: json['toMemberId']?.toString() ?? '',
      toMemberName: json['toMemberName']?.toString() ?? '',
      amountInPaise:
          int.tryParse(json['amountInPaise']?.toString() ?? '0') ?? 0,
    );
  }
}
