import 'package:get_storage/get_storage.dart';

class TokenStorage {
  TokenStorage._();

  static final GetStorage _storage = GetStorage();

  static const String _tokenKey = 'access_token';

  static String? get token => _storage.read(_tokenKey);

  static Future<void> saveToken(String token) async {
    await _storage.write(_tokenKey, token);
  }

  static Future<void> clearToken() async {
    await _storage.remove(_tokenKey);
  }
}