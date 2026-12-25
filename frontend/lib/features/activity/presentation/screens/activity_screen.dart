import 'package:flutter/material.dart';
import 'package:frontend/features/activity/domain/entities/activity_entitty.dart';
import 'package:frontend/features/activity/presentation/controllers/activity_controller.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ActivityScreen extends StatelessWidget {
  ActivityScreen({super.key});

  final ActivityController controller = Get.find<ActivityController>();

  String formatAmount(int amount) {
    return '₹${(amount / 100).toStringAsFixed(2)}';
  }

  String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  IconData getActivityIcon(ActivityType type) {
    switch (type) {
      case ActivityType.expenseAdded:
        return Icons.receipt_long_rounded;

      case ActivityType.settlementRecorded:
        return Icons.currency_exchange_rounded;

      case ActivityType.memberAdded:
        return Icons.person_add_alt_1_rounded;

      case ActivityType.groupCreated:
        return Icons.group_add_rounded;

      case ActivityType.memberRemoved:
        return Icons.group_remove_rounded;
    }
  }

  Color getActivityColor(ActivityType type) {
    switch (type) {
      case ActivityType.expenseAdded:
        return Colors.orange;

      case ActivityType.settlementRecorded:
        return Colors.green;

      case ActivityType.memberAdded:
        return Colors.blue;

      case ActivityType.groupCreated:
        return Colors.purple;

      case ActivityType.memberRemoved:
        return Colors.redAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Activity',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Obx(() {
        final activities = controller.activities.toList();

        if (activities.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 64,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No Activities Yet',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your group expenses and payments '
                    'will appear here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: activities.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final activity = activities[index];

            final activityColor = getActivityColor(activity.type);

            return Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 23,
                      backgroundColor: activityColor.withValues(alpha: 0.12),
                      child: Icon(
                        getActivityIcon(activity.type),
                        color: activityColor,
                        size: 22,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activity.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            activity.description,
                            style: TextStyle(
                              fontSize: 13,
                              color: colors.onSurfaceVariant,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            formatDate(activity.createdAt),
                            style: TextStyle(
                              fontSize: 11,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (activity.amountInPaise != null)
                      Text(
                        formatAmount(activity.amountInPaise!),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color:
                              activity.type == ActivityType.settlementRecorded
                              ? Colors.green
                              : colors.onSurface,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
