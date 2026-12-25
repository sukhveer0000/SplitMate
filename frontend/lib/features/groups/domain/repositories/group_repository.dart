import 'package:frontend/features/groups/domain/entities/group_entity.dart';
import 'package:frontend/features/groups/domain/entities/group_member_entity.dart';

abstract class GroupRepository {
  Future<List<GroupEntity>> getGroups();

  Future<GroupEntity> createGroup({
    required String name,
    required String description,
  });

  Future<GroupEntity> getGroupDetails(String groupId);

  Future<List<GroupMemberEntity>> getGroupMembers(String groupId);

  Future<GroupMemberEntity> addGroupMember({
    required String groupId,
    required String email,
  });

  Future<void> removeGroupMember({
    required String groupId,
    required String memberId,
  });

}
