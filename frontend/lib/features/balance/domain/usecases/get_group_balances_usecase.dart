import 'package:frontend/features/balance/domain/entities/group_balance_entity.dart';
import 'package:frontend/features/balance/domain/repositories/balance_repositories.dart';


class GetGroupBalancesUseCase {
  final BalanceRepository repository;

  GetGroupBalancesUseCase(this.repository);

  Future<GroupBalanceEntity> call({required String groupId}) {
    return repository.getGroupBalances(groupId: groupId);
  }
}
