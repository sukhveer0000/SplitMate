import 'package:frontend/features/settlements/domain/entities/sattlement_entity.dart';
import 'package:frontend/features/settlements/domain/repositories/settlement_repository.dart';

class GetSettlementHistoryUseCase {
  final SettlementRepository repository;

  GetSettlementHistoryUseCase(this.repository);

  Future<List<SettlementEntity>> call({required String groupId}) {
    return repository.getSettlementHistory(groupId: groupId);
  }
}
