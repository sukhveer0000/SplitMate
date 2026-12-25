import 'package:flutter/material.dart';
import 'package:frontend/features/expenses/presentation/controllers/edit_expense_controller.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class EditExpenseScreen extends GetView<EditExpenseController> {
  const EditExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final expenseController = controller.expenseController;
    final expense = controller.expense;
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Expense')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Update expense details',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),

            TextField(
              controller: expenseController.titleController,
              decoration: const InputDecoration(
                labelText: 'Expense Title',
                prefixIcon: Icon(LucideIcons.receipt),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: expenseController.amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixIcon: Icon(LucideIcons.indianRupee),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 28),

            Text('Paid By', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),

            Obx(
              () => DropdownButtonFormField<String>(
                value: expenseController.paidByMemberId.value.isEmpty
                    ? null
                    : expenseController.paidByMemberId.value,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(LucideIcons.user),
                ),
                items: expenseController.groupMembers.map((member) {
                  return DropdownMenuItem<String>(
                    value: member.id,
                    child: Text(member.name),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    expenseController.paidByMemberId.value = value;
                  }
                },
              ),
            ),
            const SizedBox(height: 28),

            Text(
              'Split Between',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),

            Text(
              'Select members who participated in this expense.',
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
            const SizedBox(height: 12),

            Obx(
              () => Column(
                children: expenseController.groupMembers.map((member) {
                  final isSelected = expenseController.selectedMembers.contains(
                    member.id,
                  );

                  return CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: isSelected,
                    title: Text(member.name),
                    subtitle: Text(member.email),
                    secondary: CircleAvatar(
                      child: Text(member.name[0].toUpperCase()),
                    ),
                    onChanged: (_) {
                      expenseController.toggleMember(member.id);
                    },
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () async {
                  final selectedMembers = expenseController.groupMembers
                      .where(
                        (member) => expenseController.selectedMembers.contains(
                          member.id,
                        ),
                      )
                      .toList();

                  await expenseController.updateExpense(
                    existingExpense: expense,
                    title: expenseController.titleController.text,
                    amount:
                        double.tryParse(
                          expenseController.amountController.text.trim(),
                        ) ??
                        0,
                    paidByMemberId: expenseController.paidByMemberId.value,
                    selectedMembers: selectedMembers,
                  );
                },
                child: const Text('Save Changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
