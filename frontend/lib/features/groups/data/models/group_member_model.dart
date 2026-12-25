import 'package:frontend/features/groups/domain/entities/group_member_entity.dart';

class GroupMemberModel extends GroupMemberEntity {
  const GroupMemberModel({
    required super.id,
    super.userId,
    required super.name,
    required super.email,
    required super.role,
    super.status,
    required super.joinedAt,
  });

  factory GroupMemberModel.fromJson(Map<String, dynamic> json) {
    return GroupMemberModel(
      id: json['id'].toString(),
      userId: json['user_id']?.toString(),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'member',
      status: json['status'] ?? 'active',
      joinedAt: DateTime.parse(json['joined_at']),
    );
  }
}
