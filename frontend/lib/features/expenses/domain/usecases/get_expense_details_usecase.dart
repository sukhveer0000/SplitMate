
import 'package:frontend/features/expenses/domain/entities/expense_entity.dart';
import 'package:frontend/features/expenses/domain/repositories/expense_repository.dart';

class GetExpenseDetailsUseCase {
  final ExpenseRepository repository;

  GetExpenseDetailsUseCase(this.repository);

  Future<ExpenseEntity> call({
    required String groupId,
    required String expenseId,
  }) {
    return repository.getExpenseDetails(
      groupId: groupId,
      expenseId: expenseId,
    );
  }
}