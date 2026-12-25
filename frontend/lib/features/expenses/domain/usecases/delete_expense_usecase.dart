import 'package:frontend/features/expenses/domain/repositories/expense_repository.dart';

class DeleteExpenseUseCase {
  final ExpenseRepository repository;

  DeleteExpenseUseCase(this.repository);

  Future<void> call({required String groupId, required String expenseId}) {
    return repository.deleteExpense(groupId: groupId, expenseId: expenseId);
  }
}
