import '../entities/expense_entity.dart';
import '../entities/expense_split_entity.dart';
import '../repositories/expense_repository.dart';

class CreateExpenseUseCase {
  final ExpenseRepository repository;

  CreateExpenseUseCase(this.repository);

  Future<ExpenseEntity> call({
    required String groupId,
    required String title,
    required int amountInPaise,
    required String paidByMemberId,
    required ExpenseSplitType splitType,
    required List<ExpenseSplitEntity> splits,
  }) {
    return repository.createExpense(
      groupId: groupId,
      title: title,
      amountInPaise: amountInPaise,
      paidByMemberId: paidByMemberId,
      splitType: splitType,
      splits: splits,
    );
  }
}