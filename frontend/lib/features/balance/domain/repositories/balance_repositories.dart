
import 'package:frontend/features/balance/domain/entities/group_balance_entity.dart';

abstract class BalanceRepository {
  Future<GroupBalanceEntity> getGroupBalances({required String groupId});
}
