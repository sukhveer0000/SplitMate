import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:frontend/features/activity/domain/entities/activity_entitty.dart';
import 'package:frontend/features/activity/presentation/controllers/activity_controller.dart';
import 'package:frontend/features/balance/presentation/controllers/balance_controller.dart';
import 'package:frontend/features/expenses/domain/entities/expense_entity.dart';
import 'package:frontend/features/expenses/domain/entities/expense_split_entity.dart';
import 'package:frontend/features/expenses/domain/usecases/create_expense_usecase.dart';
import 'package:frontend/features/expenses/domain/usecases/delete_expense_usecase.dart';
import 'package:frontend/features/expenses/domain/usecases/get_expense_details_usecase.dart';
import 'package:frontend/features/expenses/domain/usecases/get_group_expenses_usecase.dart';
import 'package:frontend/features/expenses/domain/usecases/update_expense_usecase.dart';
import 'package:frontend/features/groups/domain/entities/group_member_entity.dart';
import 'package:frontend/features/groups/presentation/controllers/group_members_controller.dart';
import 'package:frontend/features/home/presentation/controllers/personal_balance_controller.dart';
import 'package:frontend/features/notifications/domain/entities/notification_entity.dart';
import 'package:frontend/features/notifications/presentation/controllers/notifications_controller.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

class ExpenseController extends GetxController {
  final GetGroupExpensesUseCase getGroupExpensesUseCase;
  final CreateExpenseUseCase createExpenseUseCase;
  final GetExpenseDetailsUseCase getExpenseDetailsUseCase;
  final UpdateExpenseUseCase updateExpenseUseCase;
  final DeleteExpenseUseCase deleteExpenseUseCase;

  ExpenseController({
    required this.getGroupExpensesUseCase,
    required this.createExpenseUseCase,
    required this.getExpenseDetailsUseCase,
    required this.updateExpenseUseCase,
    required this.deleteExpenseUseCase,
  });
  final isLoadingExpenses = false.obs;
  final GroupMembersController membersController = Get.find();
  final ActivityController _activityController = Get.find<ActivityController>();
  final NotificationsController _notificationsController =
      Get.find<NotificationsController>();
  final GroupMembersController _membersController =
      Get.find<GroupMembersController>();
  final titleController = TextEditingController();
  final amountController = TextEditingController();

  final expenses = <String, List<ExpenseEntity>>{}.obs;

  final selectedMembers = <String>[].obs;
  final paidByMemberId = ''.obs;
  final isSaving = false.obs;
  final _uuid = const Uuid();
  final searchQuery = ''.obs;
  final selectedPayerId = 'all'.obs;
  final startDate = Rxn<DateTime>();
  final endDate = Rxn<DateTime>();
  final sortNewestFirst = true.obs;

  final Set<String> _requestedExpenseDetails = {};

  final Rxn<ExpenseEntity> expenseDetails = Rxn<ExpenseEntity>();

  final RxBool isLoadingExpenseDetails = false.obs;

  List<GroupMemberEntity> groupMembers = [];

  final splitType = ExpenseSplitType.equal.obs;

  // Member ID -> entered amount
  final exactAmounts = <String, String>{}.obs;

  // Member ID -> entered percentage
  final percentageAmounts = <String, String>{}.obs;

  void changeSplitType(ExpenseSplitType type) {
    splitType.value = type;
  }

  void updateExactAmount(String memberId, String value) {
    exactAmounts[memberId] = value;
  }

  void updatePercentage(String memberId, String value) {
    percentageAmounts[memberId] = value;
  }

  int get totalExpenses {
    return expenses.values.fold<int>(
      0,
      (total, groupExpenses) => total + groupExpenses.length,
    );
  }

  int get totalSpentInPaise {
    return expenses.values.fold<int>(0, (total, groupExpenses) {
      return total +
          groupExpenses.fold<int>(
            0,
            (groupTotal, expense) => groupTotal + expense.amountInPaise,
          );
    });
  }

  List<ExpenseSplitEntity>? calculateExpenseSplits({
    required int totalAmountInPaise,
    required List<GroupMemberEntity> selectedMembers,
  }) {
    if (selectedMembers.isEmpty || totalAmountInPaise <= 0) {
      return null;
    }

    final splits = <ExpenseSplitEntity>[];

    switch (splitType.value) {
      case ExpenseSplitType.equal:
        final baseAmount = totalAmountInPaise ~/ selectedMembers.length;

        final remainder = totalAmountInPaise % selectedMembers.length;

        for (int i = 0; i < selectedMembers.length; i++) {
          final member = selectedMembers[i];

          splits.add(
            ExpenseSplitEntity(
              memberId: member.id,
              memberName: member.name,
              amountInPaise: baseAmount + (i < remainder ? 1 : 0),
            ),
          );
        }

        break;

      case ExpenseSplitType.exact:
        int allocatedAmount = 0;

        for (final member in selectedMembers) {
          final amount = _parseAmountToPaise(exactAmounts[member.id] ?? '');

          if (amount == null) return null;

          allocatedAmount += amount;

          splits.add(
            ExpenseSplitEntity(
              memberId: member.id,
              memberName: member.name,
              amountInPaise: amount,
            ),
          );
        }

        if (allocatedAmount != totalAmountInPaise) {
          return null;
        }

        break;

      case ExpenseSplitType.percentage:
        int totalBasisPoints = 0;
        int allocatedAmount = 0;

        final percentages = <String, int>{};

        for (final member in selectedMembers) {
          final percentage = _parsePercentageToBasisPoints(
            percentageAmounts[member.id] ?? '',
          );

          if (percentage == null) return null;

          percentages[member.id] = percentage;
          totalBasisPoints += percentage;
        }

        if (totalBasisPoints != 10000) {
          return null;
        }

        for (int i = 0; i < selectedMembers.length; i++) {
          final member = selectedMembers[i];
          final basisPoints = percentages[member.id]!;

          final amount = i == selectedMembers.length - 1
              ? totalAmountInPaise - allocatedAmount
              : (totalAmountInPaise * basisPoints) ~/ 10000;

          allocatedAmount += amount;

          splits.add(
            ExpenseSplitEntity(
              memberId: member.id,
              memberName: member.name,
              amountInPaise: amount,
              percentage: basisPoints / 100,
            ),
          );
        }

        break;
    }

    return splits;
  }

  List<ExpenseSplitEntity>? getPreviewSplits(String amountText) {
    if (validateSplit(amountText) != null) {
      return null;
    }

    final totalAmountInPaise = _parseAmountToPaise(amountText)!;

    final participants = groupMembers
        .where((member) => selectedMembers.contains(member.id))
        .toList();

    return calculateExpenseSplits(
      totalAmountInPaise: totalAmountInPaise,
      selectedMembers: participants,
    );
  }

  String? validateSplit(String amountText) {
    final totalAmount = _parseAmountToPaise(amountText);

    if (totalAmount == null || totalAmount <= 0) {
      return 'Please enter a valid expense amount.';
    }

    final participants = groupMembers
        .where((member) => selectedMembers.contains(member.id))
        .toList();

    if (participants.isEmpty) {
      return 'Please select at least one member.';
    }

    switch (splitType.value) {
      case ExpenseSplitType.equal:
        return null;

      case ExpenseSplitType.exact:
        int allocated = 0;

        for (final member in participants) {
          final amount = _parseAmountToPaise(exactAmounts[member.id] ?? '');

          if (amount == null) {
            return 'Enter a valid amount for ${member.name}.';
          }

          allocated += amount;
        }

        if (allocated != totalAmount) {
          final difference = (totalAmount - allocated).abs();

          final formatted = '₹${(difference / 100).toStringAsFixed(2)}';

          return allocated < totalAmount
              ? '$formatted remaining. Allocate the remaining amount.'
              : '$formatted overallocated. Reduce the split amounts.';
        }

        return null;

      case ExpenseSplitType.percentage:
        int totalPercentage = 0;

        for (final member in participants) {
          final percentage = _parsePercentageToBasisPoints(
            percentageAmounts[member.id] ?? '',
          );

          if (percentage == null) {
            return 'Enter a valid percentage for ${member.name}.';
          }

          totalPercentage += percentage;
        }

        if (totalPercentage != 10000) {
          final difference = (10000 - totalPercentage).abs();

          final formatted = (difference / 100).toStringAsFixed(2);

          return totalPercentage < 10000
              ? '$formatted% remaining. Total must be 100%.'
              : '$formatted% overallocated. Total must be 100%.';
        }

        return null;
    }
  }

  void initialize(String groupId) {
    groupMembers = membersController.getMembers(groupId);

    selectedMembers.assignAll(groupMembers.map((member) => member.id));

    if (groupMembers.isNotEmpty) {
      paidByMemberId.value = groupMembers.first.id;
    }
  }

  List<ExpenseEntity> getExpenses(String groupId) {
    return expenses[groupId] ?? [];
  }

  void toggleMember(String memberId) {
    if (selectedMembers.contains(memberId)) {
      selectedMembers.remove(memberId);
    } else {
      selectedMembers.add(memberId);
    }
  }

  Future<void> addExpense(String groupId) async {
    final title = titleController.text.trim();

    final totalAmountInPaise = _parseAmountToPaise(
      amountController.text.trim(),
    );

    if (title.isEmpty ||
        totalAmountInPaise == null ||
        totalAmountInPaise <= 0) {
      Get.snackbar(
        'Invalid Details',
        'Enter a valid expense title and amount.',
      );
      return;
    }

    if (selectedMembers.isEmpty) {
      Get.snackbar('Select Members', 'At least one member must participate.');
      return;
    }

    if (!groupMembers.any((member) => member.id == paidByMemberId.value)) {
      Get.snackbar('Invalid Payer', 'Please select who paid for this expense.');
      return;
    }

    final participantMembers = groupMembers
        .where((member) => selectedMembers.contains(member.id))
        .toList();

    if (participantMembers.length != selectedMembers.length) {
      Get.snackbar(
        'Invalid Members',
        'Some selected members are no longer available.',
      );
      return;
    }

    final validationMessage = validateSplit(amountController.text.trim());

    if (validationMessage != null) {
      Get.snackbar(
        'Invalid Split',
        validationMessage,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final calculatedSplits = calculateExpenseSplits(
      totalAmountInPaise: totalAmountInPaise,
      selectedMembers: participantMembers,
    );

    if (calculatedSplits == null) {
      Get.snackbar('Invalid Split', 'Please check your split details.');
      return;
    }

    isSaving.value = true;

    try {
      final payer = groupMembers.firstWhere(
        (member) => member.id == paidByMemberId.value,
      );

      // 1. Call backend API.
      final responseExpense = await createExpenseUseCase(
        groupId: groupId,
        title: title,
        amountInPaise: totalAmountInPaise,
        paidByMemberId: payer.id,
        splitType: splitType.value,
        splits: calculatedSplits,
      );

      // 2. Attach member names to the returned splits.
      final enrichedSplits = responseExpense.splits.map((split) {
        final member = participantMembers.firstWhereOrNull(
          (member) => member.id == split.memberId,
        );

        return ExpenseSplitEntity(
          memberId: split.memberId,
          memberName: member?.name ?? 'Unknown',
          amountInPaise: split.amountInPaise,
          percentage: split.percentage,
        );
      }).toList();

      // 3. Build final expense using server-generated data.
      final expense = ExpenseEntity(
        id: responseExpense.id,
        groupId: responseExpense.groupId,
        title: responseExpense.title,
        amountInPaise: responseExpense.amountInPaise,
        paidByMemberId: responseExpense.paidByMemberId,
        paidByName: payer.name,
        createdAt: responseExpense.createdAt,
        splits: enrichedSplits,
        splitType: responseExpense.splitType,
      );

      // 4. Update reactive local cache.
      expenses[groupId] = [
        expense,
        ...getExpenses(groupId).where((item) => item.id != expense.id),
      ];

      await _refreshFinancialData(groupId);

      // 5. Add activity only after successful API response.
      _activityController.addActivity(
        groupId: groupId,
        title: 'Expense Added',
        description: '${expense.paidByName} added ${expense.title}',
        type: ActivityType.expenseAdded,
        amountInPaise: expense.amountInPaise,
      );

      // 6. Add notification.
      _notificationsController.addNotification(
        title: 'New Expense Added',
        message:
            '$title expense of '
            '₹${(totalAmountInPaise / 100).toStringAsFixed(2)} was added.',
        type: NotificationType.expense,
        groupId: groupId,
      );

      // 7. Reset form.
      resetExpenseForm();

      // 8. Close screen.
      Get.back();

      Get.snackbar(
        'Expense Added',
        'Your expense has been created successfully.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      debugPrint('Create Expense Error: $e');

      Get.snackbar(
        'Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSaving.value = false;
    }
  }

  void resetExpenseForm() {
    titleController.clear();
    amountController.clear();

    selectedMembers.clear();
    paidByMemberId.value = '';

    splitType.value = ExpenseSplitType.equal;

    exactAmounts.clear();
    percentageAmounts.clear();

    isSaving.value = false;
  }

  void resetSplitInputs() {
    splitType.value = ExpenseSplitType.equal;
    exactAmounts.clear();
    percentageAmounts.clear();
  }

  Future<void> updateExpense({
    required ExpenseEntity existingExpense,
    required String title,
    required double amount,
    required String paidByMemberId,
    required List<GroupMemberEntity> selectedMembers,
  }) async {
    // Validate title and amount.
    if (title.trim().isEmpty || !amount.isFinite || amount <= 0) {
      Get.snackbar(
        'Invalid Details',
        'Enter a valid expense title and amount.',
      );
      return;
    }

    // Validate participants.
    if (selectedMembers.isEmpty) {
      Get.snackbar('Select Members', 'At least one member must participate.');
      return;
    }

    // Validate payer.
    final payer = groupMembers.firstWhereOrNull(
      (member) => member.id == paidByMemberId,
    );

    if (payer == null) {
      Get.snackbar('Invalid Payer', 'Please select who paid for this expense.');
      return;
    }

    // Validate selected members belong to this group.
    final validMembers = groupMembers
        .where(
          (member) =>
              selectedMembers.any((selected) => selected.id == member.id),
        )
        .toList();

    if (validMembers.length != selectedMembers.length) {
      Get.snackbar(
        'Invalid Members',
        'Some selected members are not available.',
      );
      return;
    }

    final totalAmountInPaise = (amount * 100).round();

    if (totalAmountInPaise <= 0) {
      Get.snackbar('Invalid Amount', 'Amount is too small.');
      return;
    }

    // Calculate splits using the selected split type.
    final calculatedSplits = calculateExpenseSplits(
      totalAmountInPaise: totalAmountInPaise,
      selectedMembers: selectedMembers,
    );

    if (calculatedSplits == null) {
      Get.snackbar(
        'Invalid Split',
        'Please check your split amounts and percentages.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );

      return;
    }

    isSaving.value = true;

    try {
      final updates = {
        'title': title.trim(),
        'amountInPaise': totalAmountInPaise,
        'paidByMemberId': payer.id,
        'splitType': splitType.value.name,
        'splits': calculatedSplits.map((split) {
          final Map<String, dynamic> data = {'memberId': split.memberId};

          if (splitType.value == ExpenseSplitType.exact) {
            data['amountInPaise'] = split.amountInPaise;
          }

          if (splitType.value == ExpenseSplitType.percentage) {
            data['percentageBasisPoints'] = ((split.percentage ?? 0) * 100)
                .round();
          }

          return data;
        }).toList(),
      };

      final updatedExpense = await updateExpenseUseCase(
        groupId: existingExpense.groupId,
        expenseId: existingExpense.id,
        updates: updates,
      );

      // Update local reactive expense list after API success.
      final updatedExpenses = [...getExpenses(existingExpense.groupId)];

      final index = updatedExpenses.indexWhere(
        (expense) => expense.id == existingExpense.id,
      );
      await _refreshFinancialData(existingExpense.groupId);

      if (index != -1) {
        updatedExpenses[index] = updatedExpense;
        expenses[existingExpense.groupId] = updatedExpenses;
      }

      // Refresh currently opened expense details.
      expenseDetails.value = updatedExpense;

      Get.back();

      Get.snackbar(
        'Expense Updated',
        'Your expense has been updated successfully.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Update Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSaving.value = false;
    }
  }

  ExpenseEntity? getExpenseById(String groupId, String expenseId) {
    final groupExpenses = expenses[groupId] ?? [];

    for (final expense in groupExpenses) {
      if (expense.id == expenseId) {
        return expense;
      }
    }

    return null;
  }

  Future<bool> deleteExpense(String groupId, String expenseId) async {
    if (isSaving.value) return false;

    isSaving.value = true;

    try {
      await deleteExpenseUseCase(groupId: groupId, expenseId: expenseId);

      final groupExpenses = [...getExpenses(groupId)];

      groupExpenses.removeWhere((expense) => expense.id == expenseId);

      expenses[groupId] = groupExpenses;

      if (expenseDetails.value?.id == expenseId &&
          expenseDetails.value?.groupId == groupId) {
        expenseDetails.value = null;
      }

      await _refreshFinancialData(groupId);

      Get.snackbar('Success', 'Expense deleted successfully.');

      return true;
    } catch (e) {
      Get.snackbar('Delete Failed', e.toString());

      return false;
    } finally {
      isSaving.value = false;
    }
  }

  void initializeForEdit(ExpenseEntity expense) {
    groupMembers = _membersController.getMembers(expense.groupId);
    titleController.text = expense.title;
    amountController.text = (expense.amountInPaise / 100).toStringAsFixed(2);
    paidByMemberId.value = expense.paidByMemberId;
    selectedMembers.assignAll(expense.splits.map((split) => split.memberId));
    // Restore original split type.
    splitType.value = expense.splitType;
    exactAmounts.clear();
    percentageAmounts.clear();
    for (final split in expense.splits) {
      exactAmounts[split.memberId] = (split.amountInPaise / 100)
          .toStringAsFixed(2);

      if (split.percentage != null) {
        percentageAmounts[split.memberId] = split.percentage!.toString();
      }
    }
  }

  List<ExpenseEntity> getFilteredExpenses(String groupId) {
    final query = searchQuery.value.trim().toLowerCase();

    final result = getExpenses(groupId).where((expense) {
      // Search by expense title
      final matchesSearch = expense.title.toLowerCase().contains(query);

      // Filter by payer
      final matchesPayer =
          selectedPayerId.value == 'all' ||
          expense.paidByMemberId == selectedPayerId.value;

      // Filter by date
      final expenseDate = DateTime(
        expense.createdAt.year,
        expense.createdAt.month,
        expense.createdAt.day,
      );

      final matchesStartDate =
          startDate.value == null ||
          !expenseDate.isBefore(
            DateTime(
              startDate.value!.year,
              startDate.value!.month,
              startDate.value!.day,
            ),
          );

      final matchesEndDate =
          endDate.value == null ||
          !expenseDate.isAfter(
            DateTime(
              endDate.value!.year,
              endDate.value!.month,
              endDate.value!.day,
            ),
          );

      return matchesSearch &&
          matchesPayer &&
          matchesStartDate &&
          matchesEndDate;
    }).toList();

    result.sort((a, b) {
      return sortNewestFirst.value
          ? b.createdAt.compareTo(a.createdAt)
          : a.createdAt.compareTo(b.createdAt);
    });

    return result;
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedPayerId.value = 'all';
    startDate.value = null;
    endDate.value = null;
    sortNewestFirst.value = true;
  }

  Future<void> selectDateRange() async {
    final selectedRange = await showDateRangePicker(
      context: Get.context!,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: startDate.value ?? DateTime.now(),
        end: endDate.value ?? DateTime.now(),
      ),
    );

    if (selectedRange != null) {
      startDate.value = selectedRange.start;
      endDate.value = selectedRange.end;
    }
  }

  int? _parseAmountToPaise(String value) {
    final parts = value.trim().split('.');
    if (parts.length > 2) return null;
    final rupees = int.tryParse(parts[0]);
    if (rupees == null || rupees < 0) return null;
    final decimalPart = parts.length == 2 ? parts[1] : '';
    if (decimalPart.length > 2 ||
        (decimalPart.isNotEmpty && int.tryParse(decimalPart) == null)) {
      return null;
    }
    final paise = int.tryParse(decimalPart.padRight(2, '0')) ?? 0;
    return rupees * 100 + paise;
  }

  int? _parsePercentageToBasisPoints(String value) {
    final parts = value.trim().split('.');
    if (parts.length > 2) return null;
    final whole = int.tryParse(parts[0]);
    if (whole == null || whole < 0) return null;

    final decimalPart = parts.length == 2 ? parts[1] : '';
    if (decimalPart.length > 2 ||
        (decimalPart.isNotEmpty && int.tryParse(decimalPart) == null)) {
      return null;
    }
    final fraction = int.tryParse(decimalPart.padRight(2, '0')) ?? 0;

    final basisPoints = whole * 100 + fraction;
    if (basisPoints > 10000) return null;

    return basisPoints;
  }

  Future<void> fetchGroupExpenses({required String groupId, int? limit}) async {
    try {
      isLoadingExpenses.value = true;

      final result = await getGroupExpensesUseCase(
        groupId: groupId,
        limit: limit,
      );

      expenses[groupId] = result;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Unable to load group expenses.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingExpenses.value = false;
    }
  }

  Future<void> fetchExpenseDetails({
    required String groupId,
    required String expenseId,
  }) async {
    try {
      isLoadingExpenseDetails.value = true;
      log('Fetching expense: $groupId / $expenseId');

      final expense = await getExpenseDetailsUseCase(
        groupId: groupId,
        expenseId: expenseId,
      );

      log('Expense fetched: ${expense.title}');
      log('Splits count: ${expense.splits.length}');
      expenseDetails.value = expense;

      // Keep the existing expense cache updated.
      final currentExpenses = getExpenses(groupId);

      expenses[groupId] = [
        expense,
        ...currentExpenses.where((item) => item.id != expenseId),
      ];
    } catch (e) {
      debugPrint('Fetch Expense Details Error: $e');

      Get.snackbar(
        'Error',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingExpenseDetails.value = false;
    }
  }

  Future<void> ensureExpenseDetailsLoaded({
    required String groupId,
    required String expenseId,
  }) async {
    final key = '$groupId:$expenseId';

    // Already loaded successfully?
    if (expenseDetails.value?.id == expenseId &&
        expenseDetails.value?.groupId == groupId) {
      return;
    }

    // Already fetching?
    if (_requestedExpenseDetails.contains(key)) return;

    _requestedExpenseDetails.add(key);

    try {
      await fetchExpenseDetails(groupId: groupId, expenseId: expenseId);
    } finally {
      _requestedExpenseDetails.remove(key);
    }
  }

  Future<void> _refreshFinancialData(String groupId) async {
    try {
      if (Get.isRegistered<BalanceController>()) {
        await Get.find<BalanceController>().refreshBalances(groupId);
      }

      if (Get.isRegistered<PersonalBalanceController>()) {
        await Get.find<PersonalBalanceController>().refreshPersonalBalance();
      }
    } catch (e) {
      debugPrint('Financial data refresh failed: $e');
    }
  }

  @override
  void onClose() {
    resetExpenseForm();
    titleController.dispose();
    amountController.dispose();
    super.onClose();
  }
}
