import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import 'package:frontend/features/notifications/domain/entities/notification_entity.dart';

class NotificationsController extends GetxController {
  final _uuid = const Uuid();

  final notifications = <NotificationEntity>[].obs;

  int get unreadCount =>
      notifications.where((notification) => !notification.isRead).length;

  @override
  void onInit() {
    super.onInit();
    loadMockNotifications();
  }

  void loadMockNotifications() {
    notifications.assignAll([
      NotificationEntity(
        id: _uuid.v4(),
        title: 'New Expense Added',
        message: 'Sukh added a new expense of ₹500.',
        type: NotificationType.expense,
        createdAt: DateTime.now(),
      ),
      NotificationEntity(
        id: _uuid.v4(),
        title: 'New Member Joined',
        message: 'Rahul joined your Goa Trip group.',
        type: NotificationType.member,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      NotificationEntity(
        id: _uuid.v4(),
        title: 'Settlement Recorded',
        message: 'Your settlement of ₹300 was recorded.',
        type: NotificationType.settlement,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ]);
  }

  void addNotification({
    required String title,
    required String message,
    required NotificationType type,
    String? groupId,
  }) {
    notifications.insert(
      0,
      NotificationEntity(
        id: _uuid.v4(),
        title: title,
        message: message,
        type: type,
        groupId: groupId,
        createdAt: DateTime.now(),
      ),
    );
  }

  void markAsRead(String id) {
    final index = notifications.indexWhere(
      (notification) => notification.id == id,
    );
    if (index == -1) return;
    notifications[index] = notifications[index].copyWith(isRead: true);
  }

  void markAllAsRead() {
    notifications.assignAll(
      notifications.map((notification) => notification.copyWith(isRead: true)),
    );
  }

  void deleteNotification(String id) {
    notifications.removeWhere((notification) => notification.id == id);
  }

  void clearAll() {
    notifications.clear();
  }
}
