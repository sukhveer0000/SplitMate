import 'package:frontend/features/home/presentation/controllers/personal_balance_controller.dart';
import 'package:frontend/features/settlements/domain/entities/sattlement_entity.dart';
import 'package:frontend/features/settlements/domain/entities/settlement_suggestion_entity.dart';
import 'package:frontend/features/settlements/domain/usecases/create_settlement_usecase.dart';
import 'package:frontend/features/settlements/domain/usecases/delete_settlement_usecase.dart';
import 'package:frontend/features/settlements/domain/usecases/get_settlement_history_usecase.dart';
import 'package:frontend/features/settlements/domain/usecases/get_settlement_suggestions_usecase.dart';
import 'package:get/get.dart';

import 'package:frontend/features/balance/presentation/controllers/balance_controller.dart';

class SettlementController extends GetxController {
  final GetSettlementSuggestionsUseCase getSuggestionsUseCase;
  final GetSettlementHistoryUseCase getHistoryUseCase;
  final CreateSettlementUseCase createSettlementUseCase;
  final DeleteSettlementUseCase deleteSettlementUseCase;

  final BalanceController balanceController;

  SettlementController({
    required this.getSuggestionsUseCase,
    required this.getHistoryUseCase,
    required this.createSettlementUseCase,
    required this.deleteSettlementUseCase,
    required this.balanceController,
  });

  // Currently displayed data.
  final RxList<SettlementSuggestionEntity> suggestions =
      <SettlementSuggestionEntity>[].obs;

  final RxList<SettlementEntity> settlements = <SettlementEntity>[].obs;

  final isLoading = false.obs;
  final isSaving = false.obs;
  final errorMessage = ''.obs;

  // Group-wise cache.
  final Map<String, List<SettlementSuggestionEntity>> suggestionsByGroup = {};

  final Map<String, List<SettlementEntity>> settlementsByGroup = {};

  final Set<String> _loadedGroups = {};
  final Set<String> _loadingGroups = {};

  String? _currentGroupId;

  // Load suggestions and history.
  Future<bool> loadSettlementData(
    String groupId, {
    bool forceRefresh = false,
  }) async {
    _currentGroupId = groupId;

    // Restore cached data.
    if (!forceRefresh && _loadedGroups.contains(groupId)) {
      suggestions.assignAll(suggestionsByGroup[groupId] ?? []);

      settlements.assignAll(settlementsByGroup[groupId] ?? []);

      errorMessage.value = '';

      return true;
    }

    // Avoid duplicate requests.
    if (_loadingGroups.contains(groupId)) {
      return false;
    }

    // Don't show another group's data while loading.
    suggestions.clear();
    settlements.clear();

    _loadingGroups.add(groupId);

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final results = await Future.wait([
        getSuggestionsUseCase(groupId: groupId),
        getHistoryUseCase(groupId: groupId),
      ]);

      final groupSuggestions = results[0] as List<SettlementSuggestionEntity>;

      final groupSettlements = results[1] as List<SettlementEntity>;

      // Cache separately.
      suggestionsByGroup[groupId] = groupSuggestions;
      settlementsByGroup[groupId] = groupSettlements;

      _loadedGroups.add(groupId);

      // Update visible lists only for the active group.
      if (_currentGroupId == groupId) {
        suggestions.assignAll(groupSuggestions);
        settlements.assignAll(groupSettlements);
      }

      return true;
    } catch (e) {
      if (_currentGroupId == groupId) {
        errorMessage.value = e.toString();
      }

      return false;
    } finally {
      _loadingGroups.remove(groupId);

      isLoading.value = _loadingGroups.isNotEmpty;
    }
  }

  // Refresh settlement data.
  Future<bool> refreshSettlementData(String groupId) {
    return loadSettlementData(groupId, forceRefresh: true);
  }

  // Refresh all dependent data after a settlement mutation.
  Future<void> _refreshDependentData(String groupId) async {
    await loadSettlementData(groupId, forceRefresh: true);

    await balanceController.refreshBalances(groupId);

    if (Get.isRegistered<PersonalBalanceController>()) {
      await Get.find<PersonalBalanceController>().refreshPersonalBalance();
    }
  }

  // Create settlement.
  Future<bool> recordSettlement({
    required String groupId,
    required SettlementSuggestionEntity suggestion,
  }) async {
    if (isSaving.value) return false;

    try {
      isSaving.value = true;
      errorMessage.value = '';

      await createSettlementUseCase(
        groupId: groupId,
        fromMemberId: suggestion.fromMemberId,
        toMemberId: suggestion.toMemberId,
        amountInPaise: suggestion.amountInPaise,
      );

      await _refreshDependentData(groupId);

      Get.snackbar('Success', 'Settlement recorded successfully');

      return true;
    } catch (e) {
      errorMessage.value = e.toString();

      Get.snackbar('Error', errorMessage.value);

      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // Delete settlement.
  Future<bool> deleteSettlement({
    required String groupId,
    required String settlementId,
  }) async {
    if (isSaving.value) return false;

    try {
      isSaving.value = true;
      errorMessage.value = '';

      await deleteSettlementUseCase(
        groupId: groupId,
        settlementId: settlementId,
      );

      await _refreshDependentData(groupId);

      Get.snackbar('Success', 'Settlement deleted successfully');

      return true;
    } catch (e) {
      errorMessage.value = e.toString();

      Get.snackbar('Error', errorMessage.value);

      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // Clear settlement caches.
  void clearSettlementCache() {
    suggestionsByGroup.clear();
    settlementsByGroup.clear();

    _loadedGroups.clear();

    suggestions.clear();
    settlements.clear();

    _currentGroupId = null;
  }
}
