
import 'package:frontend/features/groups/domain/entities/group_entity.dart';
import 'package:frontend/features/groups/domain/repositories/group_repository.dart';

class GetGroupsUseCase {
  final GroupRepository repository;

  GetGroupsUseCase(this.repository);

  Future<List<GroupEntity>> call() {
    return repository.getGroups();
  }
}