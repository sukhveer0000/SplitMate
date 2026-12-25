import 'package:frontend/features/groups/domain/entities/group_member_entity.dart';
import 'package:frontend/features/groups/domain/repositories/group_repository.dart';

class AddGroupMemberUseCase {
  final GroupRepository repository;

  AddGroupMemberUseCase(this.repository);

  Future<GroupMemberEntity> call({
    required String groupId,
    required String email,
  }) {
    return repository.addGroupMember(
      groupId: groupId,
      email: email,
    );
  }
}