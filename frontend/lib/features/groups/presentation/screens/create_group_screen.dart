import 'package:flutter/material.dart';
import 'package:frontend/core/theme/app_text_styles.dart';
import 'package:frontend/features/groups/presentation/controllers/group_controller.dart';
import 'package:get/get.dart';

class CreateGroupScreen extends GetView<GroupController> {
  const CreateGroupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Create Group')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Let’s create a group',
              style: AppTextStyles.heading.copyWith(color: colors.onSurface),
            ),

            const SizedBox(height: 8),

            Text(
              'Create a space to manage shared expenses.',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),

            const SizedBox(height: 32),

            Text(
              'Group Name',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: controller.nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'e.g. Goa Trip, Flat Expenses',
                prefixIcon: Icon(Icons.groups_outlined),
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Description (Optional)',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: controller.descriptionController,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'What is this group for?',
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 36),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: Obx(
                () => ElevatedButton(
                  onPressed: controller.isCreating.value
                      ? null
                      : controller.createGroup,
                  child: controller.isCreating.value
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Create Group'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
