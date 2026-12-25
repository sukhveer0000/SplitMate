import 'package:dio/dio.dart';
import 'package:frontend/core/network/api_client.dart';
import 'package:frontend/core/network/api_endpoints.dart';
import 'package:frontend/core/network/api_exceptions.dart';
import 'package:frontend/core/storage/token_storage.dart';
import 'package:frontend/features/auth/data/model/user_model.dart';
import 'package:frontend/features/auth/domain/entites/user_entity.dart';
import 'package:frontend/features/auth/domain/repositories/auth_repository.dart';

class ApiAuthRepository implements AuthRepository {
  final ApiClient apiClient;

  ApiAuthRepository(this.apiClient);

  @override
  Future<UserEntity> register({
    required String fullName,
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final response = await apiClient.dio.post(
        ApiEndpoints.register,
        data: {
          'fullName': fullName,
          'username': username,
          'email': email,
          'password': password,
        },
      );

      final data = response.data['data'];

      await TokenStorage.saveToken(data['token']);

      return UserModel.fromJson(Map<String, dynamic>.from(data['user']));
    } on DioException catch (error) {
      throw Exception(ApiExceptions.getMessage(error));
    }
  }

  @override
  Future<UserEntity> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await apiClient.dio.post(
        ApiEndpoints.login,
        data: {'email': email, 'password': password},
      );

      final data = response.data['data'];

      await TokenStorage.saveToken(data['token']);

      return UserModel.fromJson(Map<String, dynamic>.from(data['user']));
    } on DioException catch (error) {
      throw Exception(ApiExceptions.getMessage(error));
    }
  }

  @override
  Future<UserEntity> getCurrentUser() async {
    try {
      final response = await apiClient.dio.get(ApiEndpoints.me);

      final data = response.data['data'];

      return UserModel.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (error) {
      if (error.response?.statusCode == 401 ||
          error.response?.statusCode == 403) {
        await TokenStorage.clearToken();
      }

      throw Exception(ApiExceptions.getMessage(error));
    }
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    throw UnimplementedError('Forgot password API is not implemented yet.');
  }
}
