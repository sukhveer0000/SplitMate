import 'package:frontend/features/expenses/presentation/controllers/expense_controller.dart';
import 'package:frontend/features/groups/domain/entities/group_entity.dart';
import 'package:get/get.dart';

class AddExpenseBinding extends Bindings {
  @override
  void dependencies() {
    final group = Get.arguments as GroupEntity;

    Get.find<ExpenseController>().initialize(group.id);
  }
}
