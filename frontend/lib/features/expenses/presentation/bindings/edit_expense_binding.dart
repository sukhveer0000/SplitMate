import 'package:get/get.dart';
import '../controllers/edit_expense_controller.dart';

class EditExpenseBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EditExpenseController>(() => EditExpenseController());
  }
}
