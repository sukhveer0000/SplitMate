import 'package:frontend/core/network/api_client.dart';
import 'package:frontend/features/activity/presentation/controllers/activity_controller.dart';
import 'package:frontend/features/balance/data/repositories/api_balance_repository.dart';
import 'package:frontend/features/balance/domain/repositories/balance_repositories.dart';
import 'package:frontend/features/balance/domain/usecases/get_group_balances_usecase.dart';
import 'package:frontend/features/balance/presentation/controllers/balance_controller.dart';
import 'package:frontend/features/expenses/data/repositories/api_expense_repository.dart';
import 'package:frontend/features/expenses/domain/repositories/expense_repository.dart';
import 'package:frontend/features/expenses/domain/usecases/create_expense_usecase.dart';
import 'package:frontend/features/expenses/domain/usecases/delete_expense_usecase.dart';
import 'package:frontend/features/expenses/domain/usecases/get_expense_details_usecase.dart';
import 'package:frontend/features/expenses/domain/usecases/get_group_expenses_usecase.dart';
import 'package:frontend/features/expenses/domain/usecases/update_expense_usecase.dart';
import 'package:frontend/features/expenses/presentation/controllers/expense_controller.dart';
import 'package:frontend/features/groups/data/repositories/api_group_repositories.dart';
import 'package:frontend/features/groups/domain/repositories/group_repository.dart';
import 'package:frontend/features/groups/domain/usecases/add_group_member_usecase.dart';
import 'package:frontend/features/groups/domain/usecases/create_group_usecase.dart';
import 'package:frontend/features/groups/domain/usecases/get_group_detail_usecase.dart';
import 'package:frontend/features/groups/domain/usecases/get_group_members_usecase.dart';
import 'package:frontend/features/groups/domain/usecases/get_group_usecase.dart';
import 'package:frontend/features/groups/domain/usecases/remove_group_member_usecase.dart';
import 'package:frontend/features/groups/presentation/controllers/group_controller.dart';
import 'package:frontend/features/groups/presentation/controllers/group_details_controller.dart';
import 'package:frontend/features/groups/presentation/controllers/group_members_controller.dart';
import 'package:frontend/features/home/presentation/controllers/dashboard_controller.dart';
import 'package:frontend/features/home/presentation/controllers/main_controller.dart';
import 'package:frontend/features/home/presentation/controllers/personal_balance_controller.dart';
import 'package:frontend/features/notifications/presentation/controllers/notifications_controller.dart';
import 'package:frontend/features/profile/presentation/controllers/profile_controller.dart';
import 'package:frontend/features/settlements/data/repositories/api_settlement_repository.dart';
import 'package:frontend/features/settlements/domain/repositories/settlement_repository.dart';
import 'package:frontend/features/settlements/domain/usecases/create_settlement_usecase.dart';
import 'package:frontend/features/settlements/domain/usecases/delete_settlement_usecase.dart';
import 'package:frontend/features/settlements/domain/usecases/get_settlement_history_usecase.dart';
import 'package:frontend/features/settlements/domain/usecases/get_settlement_suggestions_usecase.dart';
import 'package:frontend/features/settlements/presentation/controllers/settlement_controller.dart';
import 'package:get/get.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<MainController>(MainController());

    Get.put<NotificationsController>(
      NotificationsController(),
      permanent: true,
    );

    Get.put<ActivityController>(ActivityController(), permanent: true);

    // Repository
    Get.put<GroupRepository>(ApiGroupRepository(Get.find<ApiClient>()));
    Get.put<ExpenseRepository>(ApiExpenseRepository(Get.find<ApiClient>()));
    Get.put<BalanceRepository>(ApiBalanceRepository(Get.find<ApiClient>()));
    Get.put<SettlementRepository>(
      ApiSettlementRepository(Get.find<ApiClient>()),
    );

    // Existing Use Cases
    Get.put(GetGroupsUseCase(Get.find<GroupRepository>()));
    Get.put(CreateGroupUseCase(Get.find<GroupRepository>()));
    Get.put(GetGroupExpensesUseCase(Get.find<ExpenseRepository>()));
    Get.put(GetExpenseDetailsUseCase(Get.find<ExpenseRepository>()));

    // New Use Cases
    Get.put(GetGroupDetailsUseCase(Get.find<GroupRepository>()));
    Get.put(GetGroupMembersUseCase(Get.find<GroupRepository>()));
    Get.put(AddGroupMemberUseCase(Get.find<GroupRepository>()));
    Get.put(RemoveGroupMemberUseCase(Get.find<GroupRepository>()));
    Get.put(CreateExpenseUseCase(Get.find<ExpenseRepository>()));
    Get.put(UpdateExpenseUseCase(Get.find<ExpenseRepository>()));
    Get.put(DeleteExpenseUseCase(Get.find<ExpenseRepository>()));
    Get.put(GetGroupBalancesUseCase(Get.find<BalanceRepository>()));
    Get.put(GetSettlementSuggestionsUseCase(Get.find<SettlementRepository>()));
    Get.put(GetSettlementHistoryUseCase(Get.find<SettlementRepository>()));
    Get.put(CreateSettlementUseCase(Get.find<SettlementRepository>()));
    Get.put(DeleteSettlementUseCase(Get.find<SettlementRepository>()));

    // Group Controller
    Get.put(
      GroupController(
        getGroupsUseCase: Get.find(),
        createGroupUseCase: Get.find(),
      ),
    );

    // Group Members Controller
    Get.put(
      GroupMembersController(
        getGroupMembersUseCase: Get.find(),
        addGroupMemberUseCase: Get.find(),
        removeGroupMemberUseCase: Get.find(),
      ),
    );

    Get.put<ExpenseController>(
      ExpenseController(
        getGroupExpensesUseCase: Get.find<GetGroupExpensesUseCase>(),
        createExpenseUseCase: Get.find<CreateExpenseUseCase>(),
        getExpenseDetailsUseCase: Get.find<GetExpenseDetailsUseCase>(),
        updateExpenseUseCase: Get.find<UpdateExpenseUseCase>(),
        deleteExpenseUseCase: Get.find<DeleteExpenseUseCase>(),
      ),
    );

    Get.put<GroupDetailsController>(
      GroupDetailsController(
        getGroupDetailsUseCase: Get.find<GetGroupDetailsUseCase>(),
        membersController: Get.find<GroupMembersController>(),
        expenseController: Get.find<ExpenseController>(),
      ),
    );
    Get.put<BalanceController>(
      // BalanceController(),
      BalanceController(Get.find<GetGroupBalancesUseCase>()),
    );

    Get.put<SettlementController>(
      SettlementController(
        getSuggestionsUseCase: Get.find<GetSettlementSuggestionsUseCase>(),
        getHistoryUseCase: Get.find<GetSettlementHistoryUseCase>(),
        createSettlementUseCase: Get.find<CreateSettlementUseCase>(),
        deleteSettlementUseCase: Get.find<DeleteSettlementUseCase>(),
        balanceController: Get.find<BalanceController>(),
      ),
    );
    Get.put<PersonalBalanceController>(PersonalBalanceController());
    Get.lazyPut<DashboardController>(
      () => DashboardController(
        groupController: Get.find<GroupController>(),
        expenseController: Get.find<ExpenseController>(),
        personalBalanceController: Get.find<PersonalBalanceController>(),
      ),
      fenix: true,
    );
    Get.put<ProfileController>(ProfileController());
  }
}
