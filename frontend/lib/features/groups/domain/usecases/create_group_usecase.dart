import 'package:frontend/features/groups/domain/entities/group_entity.dart';
import 'package:frontend/features/groups/domain/repositories/group_repository.dart';

class CreateGroupUseCase {
  final GroupRepository repository;

  CreateGroupUseCase(this.repository);

  Future<GroupEntity> call({
    required String name,
    required String description,
  }) {
    return repository.createGroup(name: name, description: description);
  }
}
