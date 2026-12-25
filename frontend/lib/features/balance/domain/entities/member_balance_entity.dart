class MemberBalanceEntity {
  final String memberId;
  final String memberName;
  final String memberEmail;
  final String role;
  final String status;

  final int totalPaid;
  final int totalShare;

  final int settlementsPaid;
  final int settlementsReceived;

  final int toReceive;
  final int toPay;
  final int netBalance;

  const MemberBalanceEntity({
    required this.memberId,
    required this.memberName,
    required this.memberEmail,
    required this.role,
    required this.status,
    required this.totalPaid,
    required this.totalShare,
    required this.settlementsPaid,
    required this.settlementsReceived,
    required this.toReceive,
    required this.toPay,
    required this.netBalance,
  });
}
