import 'package:frontend/features/settlements/domain/entities/sattlement_entity.dart';
import 'package:frontend/features/settlements/domain/repositories/settlement_repository.dart';

class CreateSettlementUseCase {
  final SettlementRepository repository;

  CreateSettlementUseCase(this.repository);

  Future<SettlementEntity> call({
    required String groupId,
    required String fromMemberId,
    required String toMemberId,
    required int amountInPaise,
  }) {
    return repository.createSettlement(
      groupId: groupId,
      fromMemberId: fromMemberId,
      toMemberId: toMemberId,
      amountInPaise: amountInPaise,
    );
  }
}
