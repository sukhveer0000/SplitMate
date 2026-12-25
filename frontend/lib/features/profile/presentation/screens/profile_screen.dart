import 'package:flutter/material.dart';
import 'package:frontend/app/routes/app_routes.dart';
import 'package:frontend/features/home/presentation/controllers/main_controller.dart';
import 'package:frontend/features/profile/presentation/controllers/profile_controller.dart';
import 'package:get/get.dart';
import 'package:frontend/core/services/storage_service.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  Map<String, dynamic>? get user => StorageService.currentUser;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Profile',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 24),

            _buildProfileHeader(context),

            const SizedBox(height: 32),

            Text(
              'Account Information',
              style: Theme.of(context).textTheme.titleMedium,
            ),

            const SizedBox(height: 12),
            _buildAccountInformation(context),
            const SizedBox(height: 28),

            Text('Preferences', style: Theme.of(context).textTheme.titleMedium),

            const SizedBox(height: 12),

            Card(
              color: colors.surface,
              child: ListTile(
                leading: Icon(Icons.settings_outlined, color: colors.primary),
                title: const Text('Settings'),
                subtitle: const Text('Manage your app preferences'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Get.toNamed(AppRoutes.settings);
                },
              ),
            ),

            const SizedBox(height: 28),

            Text('Account', style: Theme.of(context).textTheme.titleMedium),

            const SizedBox(height: 12),

            Card(
              color: colors.surface,
              child: ListTile(
                leading: const Icon(Icons.logout_rounded, color: Colors.red),
                title: const Text(
                  'Logout',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text('Sign out of your account'),
                onTap: _showLogoutDialog,
              ),
            ),

            const SizedBox(height: 24),

            Center(
              child: Text(
                'SplitMate v1.0.0',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Obx(() {
      final user = controller.currentUser.value;

      final fullName = user?['fullName'] ?? 'User';
      final email = user?['email'] ?? 'No email available';
      final profileImage = user?['profileImage'];

      return Center(
        child: Column(
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: colors.primaryContainer,
              backgroundImage:
                  profileImage != null && profileImage.toString().isNotEmpty
                  ? NetworkImage(profileImage)
                  : null,
              child: profileImage == null || profileImage.toString().isEmpty
                  ? Icon(Icons.person, size: 48, color: colors.primary)
                  : null,
            ),
            const SizedBox(height: 16),
            Text(fullName, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              email,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 6),

            OutlinedButton.icon(
              onPressed: () {
                Get.toNamed(AppRoutes.editProfile);
              },
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit Profile'),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAccountInformation(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Obx(() {
      final user = controller.currentUser.value;

      return Card(
        color: colors.surface,
        child: Column(
          children: [
            ListTile(
              leading: Icon(Icons.person_outline, color: colors.primary),
              title: const Text('Full Name'),
              subtitle: Text(user?['fullName'] ?? 'Not available'),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(Icons.alternate_email, color: colors.primary),
              title: const Text('Username'),
              subtitle: Text(user?['username'] ?? 'Not available'),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(Icons.email_outlined, color: colors.primary),
              title: const Text('Email Address'),
              subtitle: Text(user?['email'] ?? 'Not available'),
            ),
          ],
        ),
      );
    });
  }

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout from SplitMate?'),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              Get.find<MainController>().logout();
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
