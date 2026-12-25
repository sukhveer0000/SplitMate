import 'dart:developer';

import 'package:frontend/app/routes/app_routes.dart';
import 'package:frontend/core/services/storage_service.dart';
import 'package:frontend/core/storage/token_storage.dart';
import 'package:frontend/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  final GetCurrentUserUseCase getCurrentUserUseCase =
      Get.find<GetCurrentUserUseCase>();

  @override
  void onReady() {
    super.onReady();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    await Future.delayed(const Duration(seconds: 2));

    final token = TokenStorage.token;

    if (token == null || token.isEmpty) {
      await StorageService.clearSession();
      _navigateToLoginOrOnboarding();
      return;
    }

    try {
      final user = await getCurrentUserUseCase();

      await StorageService.saveCurrentUser(
        id: user.id,
        fullName: user.fullName,
        username: user.username,
        email: user.email,
        profileImage: user.profileImage,
      );

      await StorageService.saveLoginStatus(true);

      log('Session validated successfully');

      Get.offAllNamed(AppRoutes.main);
    } catch (error, stackTrace) {
      log('Session validation failed: $error', stackTrace: stackTrace);

      // Invalid token par repository already token clear kar chuka hai.
      // Network error par token preserve rahega.
      await StorageService.clearSession();

      _navigateToLoginOrOnboarding();
    }
  }

  void _navigateToLoginOrOnboarding() {
    if (StorageService.hasSeenOnboarding) {
      Get.offAllNamed(AppRoutes.login);
    } else {
      Get.offAllNamed(AppRoutes.onboarding);
    }
  }
}
