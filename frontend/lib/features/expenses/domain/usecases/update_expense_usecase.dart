import 'package:frontend/features/expenses/domain/entities/expense_entity.dart';
import 'package:frontend/features/expenses/domain/repositories/expense_repository.dart';

class UpdateExpenseUseCase {
  final ExpenseRepository repository;

  UpdateExpenseUseCase(this.repository);

  Future<ExpenseEntity> call({
    required String groupId,
    required String expenseId,
    required Map<String, dynamic> updates,
  }) {
    return repository.updateExpense(
      groupId: groupId,
      expenseId: expenseId,
      updates: updates,
    );
  }
}
