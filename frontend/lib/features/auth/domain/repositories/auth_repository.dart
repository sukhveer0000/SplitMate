import 'package:frontend/features/auth/domain/entites/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> login({required String email, required String password});

  Future<UserEntity> register({
    required String fullName,
    required String username,
    required String email,
    required String password,
  });

  Future<UserEntity> getCurrentUser();

  Future<void> forgotPassword({required String email});
}
