
import 'package:frontend/features/settlements/domain/entities/settlement_suggestion_entity.dart';
import 'package:frontend/features/settlements/domain/repositories/settlement_repository.dart';

class GetSettlementSuggestionsUseCase {
  final SettlementRepository repository;

  GetSettlementSuggestionsUseCase(this.repository);

  Future<List<SettlementSuggestionEntity>> call({
    required String groupId,
  }) {
    return repository.getSuggestions(groupId: groupId);
  }
}