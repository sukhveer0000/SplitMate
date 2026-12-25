import 'package:flutter/material.dart';
import 'package:frontend/app/routes/app_routes.dart';
import 'package:frontend/features/activity/domain/entities/activity_entitty.dart';
import 'package:frontend/features/activity/presentation/controllers/activity_controller.dart';
import 'package:frontend/features/groups/domain/entities/group_entity.dart';
import 'package:frontend/features/groups/domain/usecases/create_group_usecase.dart';
import 'package:frontend/features/groups/domain/usecases/get_group_usecase.dart';
import 'package:get/get.dart';

class GroupController extends GetxController {
  final GetGroupsUseCase getGroupsUseCase;
  final CreateGroupUseCase createGroupUseCase;
  final ActivityController _activityController = Get.find<ActivityController>();

  GroupController({
    required this.getGroupsUseCase,
    required this.createGroupUseCase,
  });

  final groups = <GroupEntity>[].obs;

  final isLoading = false.obs;
  final isCreating = false.obs;

  final nameController = TextEditingController();
  final descriptionController = TextEditingController();

  int get totalGroups => groups.length;
  Future<bool>? _fetchGroupsFuture;

  int get totalMembers {
    return groups.fold<int>(0, (total, group) => total + group.memberCount);
  }

  @override
  void onInit() {
    super.onInit();
    fetchGroups();
  }

  Future<bool> fetchGroups() {
    // Reuse an ongoing request instead of making duplicate API calls.
    if (_fetchGroupsFuture != null) {
      return _fetchGroupsFuture!;
    }

    final request = _loadGroups();

    _fetchGroupsFuture = request;

    return request.whenComplete(() {
      if (identical(_fetchGroupsFuture, request)) {
        _fetchGroupsFuture = null;
      }
    });
  }

  Future<bool> _loadGroups() async {
    try {
      isLoading.value = true;

      final result = await getGroupsUseCase();

      groups.assignAll(result);

      return true;
    } catch (e) {
      debugPrint('Fetch groups error: $e');

      Get.snackbar(
        'Error',
        'Unable to load groups.',
        snackPosition: SnackPosition.BOTTOM,
      );

      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createGroup() async {
    final name = nameController.text.trim();
    final description = descriptionController.text.trim();

    if (name.isEmpty) {
      Get.snackbar(
        'Required',
        'Please enter a group name.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isCreating.value = true;

      final group = await createGroupUseCase(
        name: name,
        description: description,
      );

      groups.insert(0, group);

      _activityController.addActivity(
        groupId: group.id,
        title: 'Group Created',
        description: '${group.name} group was created',
        type: ActivityType.groupCreated,
      );

      clearForm();

      final arguments = Get.arguments;

      final nextAction = arguments is Map
          ? arguments['afterCreateAction']
          : null;

      switch (nextAction) {
        case 'addExpense':
          Get.offNamed(AppRoutes.addExpense, arguments: group);
          break;

        case 'makePayment':
          Get.offNamed(AppRoutes.settleUp, arguments: group.id);
          break;

        default:
          Get.back();
      }

      Get.snackbar(
        'Success',
        'Group created successfully!',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Unable to create group.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isCreating.value = false;
    }
  }

  void clearForm() {
    nameController.clear();
    descriptionController.clear();
  }

  @override
  void onClose() {
    nameController.dispose();
    descriptionController.dispose();
    super.onClose();
  }
}
