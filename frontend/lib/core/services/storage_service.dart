import 'package:get_storage/get_storage.dart';

class StorageService {
  static final GetStorage _storage = GetStorage();

  static const String _isLoggedInKey = 'is_logged_in';
  static const String _isDarkModeKey = 'is_dark_mode';
  static const String _hasSeenOnboardingKey = 'has_seen_onboarding';
  static const String _currentUserKey = 'current_user';

  static bool get isLoggedIn => _storage.read(_isLoggedInKey) ?? false;

  static bool get isDarkMode => _storage.read(_isDarkModeKey) ?? false;

  static bool get hasSeenOnboarding =>
      _storage.read(_hasSeenOnboardingKey) ?? false;

  static Future<void> saveLoginStatus(bool value) async {
    await _storage.write(_isLoggedInKey, value);
  }

  static Future<void> saveTheme(bool value) async {
    await _storage.write(_isDarkModeKey, value);
  }

  static Future<void> saveOnboardingStatus(bool value) async {
    await _storage.write(_hasSeenOnboardingKey, value);
  }

  static Map<String, dynamic>? get currentUser {
    final data = _storage.read(_currentUserKey);

    if (data == null) return null;

    return Map<String, dynamic>.from(data);
  }

  static Future<void> saveCurrentUser({
    required String id,
    required String fullName,
    required String username,
    required String email,
    String? profileImage,
  }) async {
    await _storage.write(_currentUserKey, {
      'id': id,
      'fullName': fullName,
      'username': username,
      'email': email,
      'profileImage': profileImage,
    });
  }

  static Future<void> clearCurrentUser() async {
    await _storage.remove(_currentUserKey);
  }

  static Future<void> clearSession() async {
    await _storage.remove(_isLoggedInKey);
    await _storage.remove(_currentUserKey);
  }
}
