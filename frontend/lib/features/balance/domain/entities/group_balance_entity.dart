import 'member_balance_entity.dart';

class GroupBalanceEntity {
  final List<MemberBalanceEntity> members;

  final int totalToReceive;
  final int totalToPay;
  final int netBalance;

  const GroupBalanceEntity({
    required this.members,
    required this.totalToReceive,
    required this.totalToPay,
    required this.netBalance,
  });
}
