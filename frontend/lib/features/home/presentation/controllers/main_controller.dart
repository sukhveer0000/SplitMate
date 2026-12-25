import 'dart:developer';

import 'package:frontend/app/routes/app_routes.dart';
import 'package:frontend/core/services/storage_service.dart';
import 'package:frontend/core/storage/token_storage.dart';
import 'package:get/get.dart';

class MainController extends GetxController {
  final currentIndex = 0.obs;

  void changeTab(int index) {
    currentIndex.value = index;
  }

  Future<void> logout() async {
    try {
      await TokenStorage.clearToken();
      await StorageService.clearSession();

      Get.offAllNamed(AppRoutes.login);
    } catch (error) {
      log('Logout error: $error');
    }
  }
}
