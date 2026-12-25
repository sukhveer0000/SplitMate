import 'package:frontend/features/settlements/domain/repositories/settlement_repository.dart';

class DeleteSettlementUseCase {
  final SettlementRepository repository;

  DeleteSettlementUseCase(this.repository);

  Future<void> call({required String groupId, required String settlementId}) {
    return repository.deleteSettlement(
      groupId: groupId,
      settlementId: settlementId,
    );
  }
}
