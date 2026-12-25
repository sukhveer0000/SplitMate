import 'package:frontend/features/auth/domain/entites/user_entity.dart';
import 'package:frontend/features/auth/domain/repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  Future<UserEntity> call({
    required String fullName,
    required String username,
    required String email,
    required String password,
  }) {
    return repository.register(
      fullName: fullName,
      username: username,
      email: email,
      password: password,
    );
  }
}
