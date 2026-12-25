import '../entities/expense_entity.dart';
import '../repositories/expense_repository.dart';

class GetGroupExpensesUseCase {
  final ExpenseRepository repository;

  GetGroupExpensesUseCase(this.repository);

  Future<List<ExpenseEntity>> call({
    required String groupId,
    int? limit,
  }) {
    return repository.getGroupExpenses(
      groupId: groupId,
      limit: limit,
    );
  }
}