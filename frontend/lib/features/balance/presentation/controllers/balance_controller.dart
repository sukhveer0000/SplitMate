import 'package:frontend/features/balance/domain/entities/group_balance_entity.dart';
import 'package:frontend/features/balance/domain/usecases/get_group_balances_usecase.dart';
import 'package:get/get.dart';

class BalanceController extends GetxController {
  final GetGroupBalancesUseCase getGroupBalancesUseCase;

  BalanceController(this.getGroupBalancesUseCase);

  // Currently selected group's balance.
  final Rxn<GroupBalanceEntity> groupBalance = Rxn<GroupBalanceEntity>();

  // Cache balances separately for every group.
  final RxMap<String, GroupBalanceEntity> balancesByGroup =
      <String, GroupBalanceEntity>{}.obs;

  final isLoading = false.obs;
  final errorMessage = ''.obs;

  final Set<String> _loadedGroups = {};

  // Prevent duplicate requests for the same group.
  final Map<String, Future<bool>> _inFlightRequests = {};

  String? _currentGroupId;

  // Fetch balances for the currently selected group.
  Future<bool> fetchGroupBalances(
    String groupId, {
    bool forceRefresh = false,
  }) async {
    _currentGroupId = groupId;

    // Restore cached data.
    if (!forceRefresh && _loadedGroups.contains(groupId)) {
      groupBalance.value = balancesByGroup[groupId];
      errorMessage.value = '';
      return true;
    }

    return _fetchBalances(
      groupId,
      forceRefresh: forceRefresh,
      updateCurrentGroup: true,
    );
  }

  // Fetch balances without changing the currently selected group.
  // Used by PersonalBalanceController.
  Future<bool> ensureGroupBalances(String groupId) async {
    if (_loadedGroups.contains(groupId)) {
      return true;
    }

    return _fetchBalances(groupId, updateCurrentGroup: false);
  }

  Future<bool> _fetchBalances(
    String groupId, {
    bool forceRefresh = false,
    required bool updateCurrentGroup,
  }) async {
    if (updateCurrentGroup) {
      _currentGroupId = groupId;
    }

    // Reuse an existing request if one is running.
    final existingRequest = _inFlightRequests[groupId];

    if (existingRequest != null) {
      return existingRequest;
    }

    if (!forceRefresh && _loadedGroups.contains(groupId)) {
      if (_currentGroupId == groupId) {
        groupBalance.value = balancesByGroup[groupId];
      }

      return true;
    }

    final request = _requestBalances(groupId);

    _inFlightRequests[groupId] = request;

    isLoading.value = true;

    final success = await request;

    _inFlightRequests.remove(groupId);

    isLoading.value = _inFlightRequests.isNotEmpty;

    return success;
  }

  Future<bool> _requestBalances(String groupId) async {
    try {
      final result = await getGroupBalancesUseCase(groupId: groupId);

      balancesByGroup[groupId] = result;

      _loadedGroups.add(groupId);

      // Update visible balance only if this group is selected.
      if (_currentGroupId == groupId) {
        groupBalance.value = result;
      }

      errorMessage.value = '';

      return true;
    } catch (e) {
      errorMessage.value = e.toString();

      return false;
    }
  }

  // Force refresh a group's balances.
  Future<bool> refreshBalances(String groupId) async {
    return fetchGroupBalances(groupId, forceRefresh: true);
  }

  // Get cached balance without making an API request.
  GroupBalanceEntity? getBalancesForGroup(String groupId) {
    return balancesByGroup[groupId];
  }

  // Clear cached balances when required.
  void clearBalanceCache() {
    balancesByGroup.clear();
    _loadedGroups.clear();
    groupBalance.value = null;
    _currentGroupId = null;
  }
}
