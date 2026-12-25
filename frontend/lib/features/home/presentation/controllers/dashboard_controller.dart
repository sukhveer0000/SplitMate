import 'package:flutter/material.dart';
import 'package:frontend/features/groups/presentation/controllers/group_controller.dart';
import 'package:frontend/features/expenses/presentation/controllers/expense_controller.dart';
import 'package:frontend/features/home/presentation/controllers/personal_balance_controller.dart';
import 'package:get/get.dart';

class DashboardController extends GetxController {
  final GroupController groupController;
  final ExpenseController expenseController;
  final PersonalBalanceController personalBalanceController;

  DashboardController({
    required this.groupController,
    required this.expenseController,
    required this.personalBalanceController,
  });

  final isLoading = false.obs;
  final errorMessage = RxnString();

  Future<void>? _loadingFuture;

  @override
  void onInit() {
    super.onInit();

    loadDashboardData();
  }

  Future<void> loadDashboardData() {
    // Prevent duplicate requests.
    if (_loadingFuture != null) {
      return _loadingFuture!;
    }

    final request = _fetchDashboardData();

    _loadingFuture = request;

    return request.whenComplete(() {
      if (identical(_loadingFuture, request)) {
        _loadingFuture = null;
      }
    });
  }

  Future<void> _fetchDashboardData() async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      // 1. Fetch groups.
      final groupsLoaded = await groupController.fetchGroups();

      if (!groupsLoaded) {
        errorMessage.value = 'Unable to load dashboard data.';
        return;
      }

      final groups = groupController.groups.toList();

      // 2. Fetch expenses for all groups.
      await Future.wait(
        groups.map((group) async {
          try {
            await expenseController.fetchGroupExpenses(groupId: group.id);
          } catch (e) {
            debugPrint('Expense loading failed for ${group.id}: $e');
          }
        }),
      );

      // 3. Fetch latest personal balance.
      try {
        await personalBalanceController.refreshPersonalBalance();
      } catch (e) {
        debugPrint('Personal balance loading error: $e');
      }
    } catch (e) {
      errorMessage.value = 'Something went wrong while loading dashboard.';
      debugPrint('Dashboard error: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
