import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:frontend/features/settings/presentation/controllers/settings_controller.dart';

class SettingsScreen extends GetView<SettingsController> {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),

          Card(
            child: Obx(
              () => SwitchListTile(
                secondary: Icon(
                  controller.isDarkMode.value
                      ? Icons.dark_mode_outlined
                      : Icons.light_mode_outlined,
                  color: colors.primary,
                ),
                title: const Text('Dark Mode'),
                subtitle: const Text('Enable dark theme for the app'),
                value: controller.isDarkMode.value,
                onChanged: controller.toggleTheme,
              ),
            ),
          ),

          const SizedBox(height: 28),

          Text('Notifications', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),

          Card(
            child: ListTile(
              leading: Icon(
                Icons.notifications_outlined,
                color: colors.primary,
              ),
              title: const Text('Notifications'),
              subtitle: const Text('Notification preferences'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Get.snackbar(
                  'Coming Soon',
                  'Notification settings will be available soon.',
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
