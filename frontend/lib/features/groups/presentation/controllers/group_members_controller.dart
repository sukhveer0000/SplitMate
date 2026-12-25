import 'package:flutter/material.dart';
import 'package:frontend/features/activity/domain/entities/activity_entitty.dart';
import 'package:frontend/features/activity/presentation/controllers/activity_controller.dart';
import 'package:frontend/features/groups/domain/entities/group_member_entity.dart';
import 'package:frontend/features/groups/domain/usecases/add_group_member_usecase.dart';
import 'package:frontend/features/groups/domain/usecases/get_group_members_usecase.dart';
import 'package:frontend/features/groups/domain/usecases/remove_group_member_usecase.dart';
import 'package:frontend/features/groups/presentation/controllers/group_details_controller.dart';
import 'package:frontend/features/notifications/domain/entities/notification_entity.dart';
import 'package:frontend/features/notifications/presentation/controllers/notifications_controller.dart';
import 'package:get/get.dart';

class GroupMembersController extends GetxController {
  final GetGroupMembersUseCase getGroupMembersUseCase;
  final AddGroupMemberUseCase addGroupMemberUseCase;
  final RemoveGroupMemberUseCase removeGroupMemberUseCase;

  GroupMembersController({
    required this.getGroupMembersUseCase,
    required this.addGroupMemberUseCase,
    required this.removeGroupMemberUseCase,
  });

  final ActivityController _activityController = Get.find<ActivityController>();

  final NotificationsController _notificationsController =
      Get.find<NotificationsController>();

  // Group members stored by group ID
  final RxMap<String, List<GroupMemberEntity>> members =
      <String, List<GroupMemberEntity>>{}.obs;

  // Text controllers
  final emailController = TextEditingController();

  // Loading states
  final isLoadingMembers = false.obs;
  final isAddingMember = false.obs;
  final isRemovingMember = false.obs;

  // Fetch group members
  Future<void> fetchMembers(String groupId) async {
    try {
      isLoadingMembers.value = true;

      final result = await getGroupMembersUseCase(groupId);

      members[groupId] = result;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Unable to load group members.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingMembers.value = false;
    }
  }

  // Get cached members
  List<GroupMemberEntity> getMembers(String groupId) {
    return members[groupId] ?? [];
  }

  // Add group member
  Future<void> addMember(String groupId) async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      Get.snackbar('Required', 'Please enter an email address.');
      return;
    }

    if (!GetUtils.isEmail(email)) {
      Get.snackbar('Invalid Email', 'Please enter a valid email address.');
      return;
    }

    final currentMembers = getMembers(groupId);

    if (currentMembers.any(
      (member) => member.email.toLowerCase() == email.toLowerCase(),
    )) {
      Get.snackbar('Already Added', 'This member is already in the group.');
      return;
    }

    try {
      isAddingMember.value = true;

      final newMember = await addGroupMemberUseCase(
        groupId: groupId,
        email: email,
      );

      // Update local reactive list
      members[groupId] = [...currentMembers, newMember];

      // Add activity
      _activityController.addActivity(
        groupId: groupId,
        title: 'Member Added',
        description: '${newMember.name} was added to the group',
        type: ActivityType.memberAdded,
      );

      // Add notification
      _notificationsController.addNotification(
        title: 'New Member Added',
        message: '${newMember.name} was added to the group.',
        type: NotificationType.member,
        groupId: groupId,
      );

      emailController.clear();

      Get.back();

      Get.snackbar(
        'Success',
        '${newMember.name} added to the group.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isAddingMember.value = false;
    }
  }

  Future<void> removeMember({
    required String groupId,
    required String memberId,
  }) async {
    try {
      final currentMembers = getMembers(groupId);

      final member = currentMembers.firstWhereOrNull(
        (item) => item.id == memberId,
      );

      if (member == null) {
        Get.snackbar(
          'Error',
          'Member not found.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      isRemovingMember.value = true;

      // Call backend API.
      await removeGroupMemberUseCase(groupId: groupId, memberId: memberId);
      await Get.find<GroupDetailsController>().fetchGroupData(
        groupId,
        refresh: true,
      );

      // Update local list only after API success.
      members[groupId] = currentMembers
          .where((item) => item.id != memberId)
          .toList();

      // Add activity.
      _activityController.addActivity(
        groupId: groupId,
        title: 'Member Removed',
        description: '${member.name} was removed from the group.',
        type: ActivityType.memberRemoved,
      );

      // Add notification.
      _notificationsController.addNotification(
        title: 'Member Removed',
        message: '${member.name} was removed from the group.',
        type: NotificationType.member,
        groupId: groupId,
      );

      Get.snackbar(
        'Success',
        '${member.name} removed from the group.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isRemovingMember.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}
