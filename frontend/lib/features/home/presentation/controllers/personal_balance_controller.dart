import 'dart:developer';

import 'package:get/get.dart';

import 'package:frontend/core/services/storage_service.dart';

import 'package:frontend/features/groups/presentation/controllers/group_controller.dart';

import 'package:frontend/features/balance/presentation/controllers/balance_controller.dart';

class PersonalBalanceController extends GetxController {
  final GroupController _groupController = Get.find<GroupController>();

  final BalanceController _balanceController = Get.find<BalanceController>();

  final youNeedToPay = 0.obs;
  final youWillReceive = 0.obs;
  final netBalance = 0.obs;

  final isLoading = false.obs;
  final errorMessage = ''.obs;

  bool _isRefreshing = false;
  bool _refreshAgain = false;

  @override
  void onInit() {
    super.onInit();

    // Refresh when group list changes.
    ever(_groupController.groups, (_) {
      refreshPersonalBalance();
    });

    refreshPersonalBalance();
  }

  Future<void> refreshPersonalBalance() async {
    if (_isRefreshing) {
      _refreshAgain = true;
      return;
    }

    _isRefreshing = true;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final currentUser = StorageService.currentUser;
      log("StorageService  ${StorageService.currentUser}");
      final currentUserEmail = currentUser?['email']
          ?.toString()
          .trim()
          .toLowerCase();

      if (currentUserEmail == null || currentUserEmail.isEmpty) {
        _resetBalance();
        return;
      }

      int totalPay = 0;
      int totalReceive = 0;

      final groups = _groupController.groups.toList();

      for (final group in groups) {
        // Fetch or reuse cached group balances.
        final success = await _balanceController.ensureGroupBalances(group.id);

        if (!success) {
          throw Exception('Unable to fetch balances for group: ${group.name}');
        }

        final groupBalance = _balanceController.getBalancesForGroup(group.id);

        if (groupBalance == null) {
          throw Exception('Balance data missing for group: ${group.name}');
        }

        // Find logged-in user's balance.
        final personalBalance = groupBalance.members.firstWhereOrNull(
          (member) =>
              member.memberEmail.trim().toLowerCase() == currentUserEmail,
        );

        if (personalBalance == null) continue;

        totalPay += personalBalance.toPay;
        totalReceive += personalBalance.toReceive;
      }

      // Update only after all group requests succeed.
      youNeedToPay.value = totalPay;
      youWillReceive.value = totalReceive;

      netBalance.value = totalReceive - totalPay;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      _isRefreshing = false;
      isLoading.value = false;

      // Run again if a refresh was requested during this one.
      if (_refreshAgain) {
        _refreshAgain = false;
        refreshPersonalBalance();
      }
    }
  }

  void _resetBalance() {
    youNeedToPay.value = 0;
    youWillReceive.value = 0;
    netBalance.value = 0;
  }
}
