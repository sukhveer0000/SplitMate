import 'package:frontend/features/groups/domain/repositories/group_repository.dart';

class RemoveGroupMemberUseCase {
  final GroupRepository repository;

  RemoveGroupMemberUseCase(this.repository);

  Future<void> call({required String groupId, required String memberId}) {
    return repository.removeGroupMember(groupId: groupId, memberId: memberId);
  }
}
