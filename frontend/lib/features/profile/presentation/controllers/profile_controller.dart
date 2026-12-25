import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:frontend/core/services/storage_service.dart';

class ProfileController extends GetxController {
  late TextEditingController nameController;
  late TextEditingController usernameController;

  final currentUser = Rxn<Map<String, dynamic>>();
  final isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();

    loadProfile();
  }

  void loadProfile() {
    final user = StorageService.currentUser;

    currentUser.value = user;

    nameController = TextEditingController(text: user?['fullName'] ?? '');

    usernameController = TextEditingController(text: user?['username'] ?? '');
  }

  String get email => currentUser.value?['email'] ?? '';

  Future<void> updateProfile() async {
    final fullName = nameController.text.trim();
    final username = usernameController.text.trim();

    if (fullName.isEmpty || username.isEmpty) {
      Get.snackbar('Validation Error', 'Please fill all required fields.');
      return;
    }

    final user = currentUser.value;

    if (user == null) {
      Get.snackbar('Error', 'User information not found.');
      return;
    }

    try {
      isSaving.value = true;

      await StorageService.saveCurrentUser(
        id: user['id'],
        fullName: fullName,
        username: username,
        email: user['email'],
        profileImage: user['profileImage'],
      );

      // Update reactive state.
      currentUser.value = {...user, 'fullName': fullName, 'username': username};

      Get.back();

      Get.snackbar('Success', 'Profile updated successfully.');
    } catch (e) {
      Get.snackbar('Error', 'Unable to update profile.');
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    usernameController.dispose();
    super.onClose();
  }
}
