import 'package:frontend/core/network/api_client.dart';
import 'package:frontend/core/network/api_endpoints.dart';
import 'package:frontend/features/expenses/data/models/expense_model.dart';
import 'package:frontend/features/expenses/domain/entities/expense_entity.dart';
import 'package:frontend/features/expenses/domain/entities/expense_split_entity.dart';
import 'package:frontend/features/expenses/domain/repositories/expense_repository.dart';

class ApiExpenseRepository implements ExpenseRepository {
  final ApiClient apiClient;

  ApiExpenseRepository(this.apiClient);

  @override
  Future<List<ExpenseEntity>> getGroupExpenses({
    required String groupId,
    int? limit,
  }) async {
    final response = await apiClient.dio.get(
      ApiEndpoints.groupExpenses(groupId),
      queryParameters: limit != null ? {'limit': limit} : null,
    );

    final responseData = response.data;

    if (responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Failed to fetch group expenses.',
      );
    }

    final List<dynamic> expensesJson = responseData['data'] ?? [];

    return expensesJson
        .map((json) => ExpenseModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  @override
  Future<ExpenseEntity> createExpense({
    required String groupId,
    required String title,
    required int amountInPaise,
    required String paidByMemberId,
    required ExpenseSplitType splitType,
    required List<ExpenseSplitEntity> splits,
  }) async {
    final requestBody = {
      'title': title,
      'amountInPaise': amountInPaise,
      'paidByMemberId': paidByMemberId,
      'splitType': splitType.name,
      'splits': splits.map((split) {
        final Map<String, dynamic> data = {'memberId': split.memberId};

        if (splitType == ExpenseSplitType.exact) {
          data['amountInPaise'] = split.amountInPaise;
        }

        if (splitType == ExpenseSplitType.percentage) {
          data['percentageBasisPoints'] = ((split.percentage ?? 0) * 100)
              .round();
        }

        return data;
      }).toList(),
    };

    final response = await apiClient.dio.post(
      ApiEndpoints.groupExpenses(groupId),
      data: requestBody,
    );

    final responseData = response.data;

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Failed to create expense.');
    }

    final expenseJson = Map<String, dynamic>.from(responseData['data']);

    return ExpenseModel.fromJson(expenseJson);
  }

  @override
  Future<ExpenseEntity> getExpenseDetails({
    required String groupId,
    required String expenseId,
  }) async {
    final response = await apiClient.dio.get(
      ApiEndpoints.expenseDetails(groupId, expenseId),
    );

    final responseData = response.data;

    if (responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Failed to fetch expense details.',
      );
    }

    final expenseJson = Map<String, dynamic>.from(responseData['data']);

    return ExpenseModel.fromJson(expenseJson);
  }

  @override
  Future<ExpenseEntity> updateExpense({
    required String groupId,
    required String expenseId,
    required Map<String, dynamic> updates,
  }) async {
    final response = await apiClient.dio.patch(
      ApiEndpoints.updateExpense(groupId, expenseId),
      data: updates,
    );

    final responseData = response.data;

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Failed to update expense.');
    }

    // Fetch complete details, including payer and split member names.
    return getExpenseDetails(groupId: groupId, expenseId: expenseId);
  }

  @override
  Future<void> deleteExpense({
    required String groupId,
    required String expenseId,
  }) async {
    final response = await apiClient.dio.delete(
      ApiEndpoints.deleteExpense(groupId, expenseId),
    );

    final responseData = response.data;

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Failed to delete expense.');
    }
  }

  
}
