import 'package:flutter/material.dart';
import 'package:frontend/app/routes/app_routes.dart';
import 'package:frontend/core/theme/app_text_styles.dart';
import 'package:frontend/features/groups/domain/entities/group_entity.dart';
import 'package:frontend/features/groups/presentation/controllers/group_controller.dart';
import 'package:get/get.dart';

class GroupsScreen extends GetView<GroupController> {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'My Groups',
                      style: AppTextStyles.heading.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                  IconButton.filled(
                    onPressed: () {
                      Get.toNamed(AppRoutes.createGroup);
                    },
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Text(
                'Manage your shared expenses together.',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),

              const SizedBox(height: 24),

              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (controller.groups.isEmpty) {
                    return _buildEmptyState(context);
                  }

                  return RefreshIndicator(
                    onRefresh: controller.fetchGroups,
                    child: ListView.separated(
                      itemCount: controller.groups.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final group = controller.groups[index];

                        return Card(
                          elevation: 0,
                          color: colors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: BorderSide(color: colors.outlineVariant),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: CircleAvatar(
                              radius: 25,
                              backgroundColor: colors.primary.withValues(
                                alpha: 0.12,
                              ),
                              child: Icon(
                                Icons.groups_rounded,
                                color: colors.primary,
                              ),
                            ),
                            title: Text(
                              group.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: colors.onSurface,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                group.description.isEmpty
                                    ? '${group.memberCount} member'
                                    : group.description,
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            trailing: Icon(
                              Icons.chevron_right,
                              color: colors.onSurfaceVariant,
                            ),
                            onTap: () => _handleGroupTap(group),
                          ),
                        );
                      },
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.groups_outlined,
            size: 75,
            color: colors.onSurfaceVariant.withValues(alpha: 0.5),
          ),

          const SizedBox(height: 20),

          Text(
            'No groups yet',
            style: AppTextStyles.title.copyWith(color: colors.onSurface),
          ),

          const SizedBox(height: 8),

          Text(
            'Create your first group and start\nsharing expenses.',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant, height: 1.5),
          ),

          const SizedBox(height: 24),

          ElevatedButton.icon(
            onPressed: () {
              Get.toNamed(AppRoutes.createGroup);
            },
            icon: const Icon(Icons.add),
            label: const Text('Create Group'),
          ),
        ],
      ),
    );
  }

  void _handleGroupTap(GroupEntity group) {
    final arguments = Get.arguments;

    final action = arguments is Map ? arguments['action'] : null;

    switch (action) {
      case 'addExpense':
        Get.toNamed(AppRoutes.addExpense, arguments: group);
        break;

      case 'makePayment':
        Get.toNamed(AppRoutes.settleUp, arguments: group.id);
        break;

      default:
        Get.toNamed(AppRoutes.groupDetails, arguments: group);
    }
  }
}
