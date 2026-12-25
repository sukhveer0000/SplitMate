import 'package:frontend/features/groups/domain/entities/group_member_entity.dart';
import 'package:frontend/features/groups/domain/repositories/group_repository.dart';

class GetGroupMembersUseCase {
  final GroupRepository repository;

  GetGroupMembersUseCase(this.repository);

  Future<List<GroupMemberEntity>> call(String groupId) {
    return repository.getGroupMembers(groupId);
  }
}