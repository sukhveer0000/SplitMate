import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:frontend/features/groups/domain/entities/group_entity.dart';
import 'package:frontend/features/groups/domain/entities/group_member_entity.dart';
import 'package:frontend/features/groups/presentation/controllers/group_members_controller.dart';
import 'package:frontend/features/groups/presentation/screens/add_member_screen.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:intl/intl.dart';

class GroupMembersScreen extends GetView<GroupMembersController> {
  const GroupMembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final group = Get.arguments as GroupEntity;
    final colors = Theme.of(context).colorScheme;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!controller.members.containsKey(group.id)) {
        controller.fetchMembers(group.id);
      }
    });

    final currentUserRole = group.currentUserRole?.toLowerCase() ?? 'member';
    log('Current User Role: $currentUserRole');
    log('Group ID: ${group.id}');
    final canManageMembers = ['owner', 'admin'].contains(currentUserRole);

    return Scaffold(
      appBar: AppBar(title: const Text('Group Members')),

      floatingActionButton: canManageMembers
          ? FloatingActionButton.extended(
              onPressed: () {
                controller.emailController.clear();
                Get.to(() => AddMemberScreen(), arguments: group);
              },
              icon: const Icon(LucideIcons.userPlus),
              label: const Text('Add Member'),
            )
          : null,

      body: Obx(() {
        if (controller.isLoadingMembers.value &&
            !controller.members.containsKey(group.id)) {
          return const Center(child: CircularProgressIndicator());
        }

        final members = controller.getMembers(group.id);

        if (members.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.users,
                    size: 52,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No members found',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Group members will appear here.',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchMembers(group.id),
          child: ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: members.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final member = members[index];

              final memberRole = member.role.toLowerCase();

              // Owners cannot be removed.
              // Admins cannot remove other admins.
              final canRemoveMember =
                  canManageMembers &&
                  memberRole != 'owner' &&
                  !(currentUserRole == 'admin' && memberRole == 'admin');

              return _buildMemberCard(
                context: context,
                member: member,
                groupId: group.id,
                canRemoveMember: canRemoveMember,
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildMemberCard({
    required BuildContext context,
    required GroupMemberEntity member,
    required String groupId,
    required bool canRemoveMember,
  }) {
    final colors = Theme.of(context).colorScheme;
    final isOwner = member.role.toLowerCase() == 'owner';
    log('Member: ${member.name}');
    log('Member Role: ${member.role}');
    log('Can Manage: $canRemoveMember');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: colors.primaryContainer,
            child: Text(
              member.name.isNotEmpty ? member.name[0].toUpperCase() : '?',
              style: TextStyle(
                color: colors.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  member.email,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Joined ${DateFormat('dd MMM yyyy').format(member.joinedAt)}',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isOwner
                      ? colors.primaryContainer
                      : colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  member.role.capitalizeFirst ?? member.role,
                  style: TextStyle(
                    color: isOwner
                        ? colors.onPrimaryContainer
                        : colors.onSurfaceVariant,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              if (canRemoveMember)
                Obx(() {
                  final isRemoving = controller.isRemovingMember.value;

                  return IconButton(
                    tooltip: 'Remove member',
                    visualDensity: VisualDensity.compact,
                    onPressed: isRemoving
                        ? null
                        : () {
                            _confirmRemoveMember(context, groupId, member);
                          },
                    icon: Icon(
                      LucideIcons.userMinus,
                      size: 19,
                      color: isRemoving
                          ? colors.onSurfaceVariant
                          : colors.error,
                    ),
                  );
                }),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmRemoveMember(
    BuildContext context,
    String groupId,
    GroupMemberEntity member,
  ) {
    final colors = Theme.of(context).colorScheme;

    Get.dialog(
      AlertDialog(
        icon: Icon(LucideIcons.userMinus, color: colors.error, size: 30),
        title: const Text('Remove Member?'),
        content: Text(
          'Are you sure you want to remove ${member.name} from this group?\n\n'
          'Their previous expenses and transactions will remain in the group history.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: () {
              Get.back();

              controller.removeMember(groupId: groupId, memberId: member.id);
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}
