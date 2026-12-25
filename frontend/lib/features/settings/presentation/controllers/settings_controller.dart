import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:frontend/core/services/storage_service.dart';

class SettingsController extends GetxController {
  final isDarkMode = StorageService.isDarkMode.obs;

  void toggleTheme(bool value) async {
    isDarkMode.value = value;

    await StorageService.saveTheme(value);

    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
  }
}
