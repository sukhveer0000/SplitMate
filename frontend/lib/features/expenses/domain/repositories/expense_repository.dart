import 'package:frontend/features/expenses/domain/entities/expense_split_entity.dart';

import '../entities/expense_entity.dart';

abstract class ExpenseRepository {
  Future<List<ExpenseEntity>> getGroupExpenses({
    required String groupId,
    int? limit,
  });

  Future<ExpenseEntity> createExpense({
    required String groupId,
    required String title,
    required int amountInPaise,
    required String paidByMemberId,
    required ExpenseSplitType splitType,
    required List<ExpenseSplitEntity> splits,
  });

  Future<ExpenseEntity> getExpenseDetails({
    required String groupId,
    required String expenseId,
  });

  Future<ExpenseEntity> updateExpense({
    required String groupId,
    required String expenseId,
    required Map<String, dynamic> updates,
  });

  Future<void> deleteExpense({
    required String groupId,
    required String expenseId,
  });
}
