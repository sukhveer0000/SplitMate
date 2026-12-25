import 'package:frontend/features/activity/domain/entities/activity_entitty.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

class ActivityController extends GetxController {
  final Uuid _uuid = const Uuid();

  final RxList<ActivityEntity> activities = <ActivityEntity>[].obs;

  void addActivity({
    required String groupId,
    required String title,
    required String description,
    required ActivityType type,
    int? amountInPaise,
  }) {
    final activity = ActivityEntity(
      id: _uuid.v4(),
      groupId: groupId,
      title: title,
      description: description,
      type: type,
      amountInPaise: amountInPaise,
      createdAt: DateTime.now(),
    );

    activities.insert(0, activity);
  }

  List<ActivityEntity> getGroupActivities(String groupId) {
    return activities.where((activity) => activity.groupId == groupId).toList();
  }

  List<ActivityEntity> getRecentActivities({int limit = 5}) {
    return activities.take(limit).toList();
  }
}
