import 'package:frontend/features/groups/domain/entities/group_entity.dart';
import 'package:frontend/features/groups/domain/repositories/group_repository.dart';

class GetGroupDetailsUseCase {
  final GroupRepository repository;

  GetGroupDetailsUseCase(this.repository);

  Future<GroupEntity> call(String groupId) {
    return repository.getGroupDetails(groupId);
  }
}