import 'package:get/get.dart';

import 'package:frontend/features/expenses/domain/entities/expense_entity.dart';
import 'package:frontend/features/expenses/presentation/controllers/expense_controller.dart';

class EditExpenseController extends GetxController {
  final ExpenseController expenseController = Get.find();

  late ExpenseEntity expense;

  @override
  void onInit() {
    super.onInit();

    expense = Get.arguments as ExpenseEntity;

    expenseController.initializeForEdit(expense);
  }

  @override
  void onClose() {
    expenseController.resetExpenseForm();
    super.onClose();
  }
}
