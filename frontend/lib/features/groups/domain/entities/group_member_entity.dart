class GroupMemberEntity {
  final String id;
  final String? userId;
  final String name;
  final String email;
  final String role;
  final String status;
  final DateTime joinedAt;

  const GroupMemberEntity({
    required this.id,
    this.userId,
    required this.name,
    required this.email,
    required this.role,
    this.status = 'active',
    required this.joinedAt,
  });
}