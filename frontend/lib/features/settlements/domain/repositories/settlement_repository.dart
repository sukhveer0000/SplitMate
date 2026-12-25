import 'package:frontend/features/settlements/domain/entities/sattlement_entity.dart';
import 'package:frontend/features/settlements/domain/entities/settlement_suggestion_entity.dart';

abstract class SettlementRepository {
  Future<List<SettlementSuggestionEntity>> getSuggestions({
    required String groupId,
  });

  Future<List<SettlementEntity>> getSettlementHistory({
    required String groupId,
  });

  Future<SettlementEntity> createSettlement({
    required String groupId,
    required String fromMemberId,
    required String toMemberId,
    required int amountInPaise,
  });

  Future<void> deleteSettlement({
    required String groupId,
    required String settlementId,
  });
}
