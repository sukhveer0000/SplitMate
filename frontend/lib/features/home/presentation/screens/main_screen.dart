import 'package:flutter/material.dart';
import 'package:frontend/features/activity/presentation/screens/activity_screen.dart';
import 'package:frontend/features/groups/presentation/screens/group_screen.dart';
import 'package:frontend/features/home/presentation/controllers/main_controller.dart';
import 'package:frontend/features/home/presentation/screens/home_dashboard_screen.dart';
import 'package:frontend/features/profile/presentation/screens/profile_screen.dart';
import 'package:get/get.dart';

class MainScreen extends GetView<MainController> {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: [
            HomeDashboardScreen(),
            GroupsScreen(),
            ActivityScreen(),
            ProfileScreen(),
          ],
        ),

        bottomNavigationBar: NavigationBar(
          selectedIndex: controller.currentIndex.value,
          onDestinationSelected: controller.changeTab,

          backgroundColor: Theme.of(context).colorScheme.surface,
          indicatorColor: Theme.of(
            context,
          ).colorScheme.primary.withValues(alpha: 0.15),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.groups_outlined),
              selectedIcon: Icon(Icons.groups),
              label: 'Groups',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history),
              label: 'Activity',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
