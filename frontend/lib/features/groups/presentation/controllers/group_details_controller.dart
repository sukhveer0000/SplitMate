import 'package:get/get.dart';

import 'package:frontend/features/groups/domain/entities/group_entity.dart';
import 'package:frontend/features/groups/domain/usecases/get_group_detail_usecase.dart';
import 'package:frontend/features/groups/presentation/controllers/group_members_controller.dart';
import 'package:frontend/features/expenses/presentation/controllers/expense_controller.dart';

class GroupDetailsController extends GetxController {
  final GetGroupDetailsUseCase getGroupDetailsUseCase;
  final GroupMembersController membersController;
  final ExpenseController expenseController;

  GroupDetailsController({
    required this.getGroupDetailsUseCase,
    required this.membersController,
    required this.expenseController,
  });

  final Rxn<GroupEntity> groupDetails = Rxn<GroupEntity>();

  final isLoading = false.obs;
  final errorMessage = ''.obs;

  String? _loadedGroupId;

  Future<void> fetchGroupData(String groupId, {bool refresh = false}) async {
    if (isLoading.value) return;

    if (!refresh && _loadedGroupId == groupId && groupDetails.value != null) {
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Fetch group details
      final group = await getGroupDetailsUseCase(groupId);

      groupDetails.value = group;

      // Fetch members and recent expenses together
      await Future.wait([
        membersController.fetchMembers(groupId),
        expenseController.fetchGroupExpenses(groupId: groupId),
      ]);

      _loadedGroupId = groupId;
    } catch (e) {
      errorMessage.value = e.toString();

      Get.snackbar(
        'Error',
        'Unable to load group details.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
