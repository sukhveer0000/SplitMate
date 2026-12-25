import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'package:frontend/features/notifications/domain/entities/notification_entity.dart';
import 'package:frontend/features/notifications/presentation/controllers/notifications_controller.dart';

class NotificationsScreen extends GetView<NotificationsController> {
  const NotificationsScreen({super.key});

  IconData getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.expense:
        return Icons.receipt_long_outlined;
      case NotificationType.member:
        return Icons.person_add_alt_1_outlined;
      case NotificationType.settlement:
        return Icons.account_balance_wallet_outlined;
      case NotificationType.general:
        return Icons.notifications_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'read') {
                controller.markAllAsRead();
              } else if (value == 'clear') {
                controller.clearAll();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'read', child: Text('Mark all as read')),
              PopupMenuItem(value: 'clear', child: Text('Clear all')),
            ],
          ),
        ],
      ),
      body: Obx(() {
        final items = controller.notifications;

        if (items.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.notifications_none,
                  size: 60,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(height: 12),
                Text(
                  'No notifications yet',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'You are all caught up!',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final notification = items[index];

            return Dismissible(
              key: ValueKey(notification.id),
              direction: DismissDirection.endToStart,
              onDismissed: (_) {
                controller.deleteNotification(notification.id);
              },
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: colors.error,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.delete_outline, color: colors.onError),
              ),
              child: Card(
                elevation: 0,
                color: notification.isRead
                    ? colors.surface
                    : colors.primaryContainer.withValues(alpha: 0.35),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      getNotificationIcon(notification.type),
                      color: colors.primary,
                    ),
                  ),
                  title: Text(
                    notification.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 5),
                      Text(notification.message),
                      const SizedBox(height: 8),
                      Text(
                        DateFormat(
                          'dd MMM, hh:mm a',
                        ).format(notification.createdAt),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  trailing: notification.isRead
                      ? null
                      : CircleAvatar(
                          radius: 5,
                          backgroundColor: colors.primary,
                        ),
                  onTap: () {
                    controller.markAsRead(notification.id);
                  },
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
