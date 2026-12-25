import 'package:flutter/material.dart';
import 'package:frontend/features/groups/domain/entities/group_entity.dart';
import 'package:frontend/features/groups/presentation/controllers/group_members_controller.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AddMemberScreen extends GetView<GroupMembersController> {
  const AddMemberScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final group = Get.arguments as GroupEntity;
    final groupId = group.id;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Add Member')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(LucideIcons.users, size: 42, color: colors.primary),
              const SizedBox(height: 20),
              Text(
                'Invite a member',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add an existing Split Mate user to your group using their registered email address.',
                style: TextStyle(color: colors.onSurfaceVariant, height: 1.5),
              ),
              const SizedBox(height: 28),
              TextField(
                controller: controller.emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'user@example.com',
                  prefixIcon: Icon(LucideIcons.mail),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: Obx(
                  () => ElevatedButton.icon(
                    onPressed: controller.isAddingMember.value
                        ? null
                        : () => controller.addMember(groupId),
                    icon: controller.isAddingMember.value
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(LucideIcons.userPlus),
                    label: Text(
                      controller.isAddingMember.value
                          ? 'Adding Member...'
                          : 'Add Member',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
