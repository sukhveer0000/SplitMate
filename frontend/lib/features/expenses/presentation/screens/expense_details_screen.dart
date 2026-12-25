import 'package:flutter/material.dart';
import 'package:frontend/app/routes/app_routes.dart';
import 'package:frontend/features/expenses/domain/entities/expense_entity.dart';
import 'package:frontend/features/expenses/domain/entities/expense_split_entity.dart';
import 'package:frontend/features/expenses/presentation/controllers/expense_controller.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ExpenseDetailsScreen extends StatelessWidget {
  const ExpenseDetailsScreen({super.key});

  String formatAmount(int amountInPaise) {
    return '₹${(amountInPaise / 100).toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final initialExpense = Get.arguments as ExpenseEntity;

    final groupId = initialExpense.groupId;
    final expenseId = initialExpense.id;

    final controller = Get.find<ExpenseController>();
    final colors = Theme.of(context).colorScheme;

    // Fetch complete expense details.
    // The controller should prevent duplicate requests for the same expense.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.ensureExpenseDetailsLoaded(
        groupId: groupId,
        expenseId: expenseId,
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Details'),
        actions: [
          Obx(() {
            final expense = controller.expenseDetails.value;

            if (expense == null || expense.id != expenseId) {
              return const SizedBox.shrink();
            }

            return IconButton(
              onPressed: () {
                Get.toNamed(AppRoutes.editExpense, arguments: expense);
              },
              icon: const Icon(Icons.edit_outlined),
            );
          }),
        ],
      ),

      body: Obx(() {
        final expense = controller.expenseDetails.value;

        // Loading state
        if (controller.isLoadingExpenseDetails.value &&
            (expense == null || expense.id != expenseId)) {
          return const Center(child: CircularProgressIndicator());
        }

        // Error / empty state
        if (expense == null || expense.id != expenseId) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.receipt,
                    size: 48,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Unable to load expense details.',
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () {
                      controller.fetchExpenseDetails(
                        groupId: groupId,
                        expenseId: expenseId,
                      );
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Expense Summary Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    const Icon(
                      LucideIcons.receipt,
                      color: Colors.white,
                      size: 36,
                    ),

                    const SizedBox(height: 16),

                    Text(
                      expense.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      formatAmount(expense.amountInPaise),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Added on ${DateFormat('dd MMM yyyy, hh:mm a').format(expense.createdAt)}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 12),

                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        _showDeleteConfirmation(context, controller, expense);
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Split Type
              _buildSplitTypeBadge(expense),

              const SizedBox(height: 28),

              // Payment Information
              Text(
                'Payment Information',
                style: Theme.of(context).textTheme.titleMedium,
              ),

              const SizedBox(height: 12),

              _infoTile(
                icon: LucideIcons.user,
                title: 'Paid By',
                value: expense.paidByName,
                colors: colors,
              ),

              _infoTile(
                icon: LucideIcons.users,
                title: 'Split Between',
                value: '${expense.splits.length} members',
                colors: colors,
              ),

              const SizedBox(height: 28),

              // Split Breakdown
              Text(
                'Split Breakdown',
                style: Theme.of(context).textTheme.titleMedium,
              ),

              const SizedBox(height: 12),

              if (expense.splits.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'No split information available.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                )
              else
                ...expense.splits.map((split) {
                  return _buildSplitTile(split, expense.splitType, colors);
                }),
            ],
          ),
        );
      }),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    ExpenseController controller,
    ExpenseEntity expense,
  ) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Expense?'),
        content: const Text('Are you sure you want to delete this expense?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final success = await controller.deleteExpense(expense.groupId, expense.id);

    if (success) {
      Get.back(); // Return to previous screen.
    }
  }

  Widget _buildSplitTile(
    ExpenseSplitEntity split,
    ExpenseSplitType splitType,
    ColorScheme colors,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: colors.primaryContainer,
            child: Text(
              split.memberName.isNotEmpty
                  ? split.memberName[0].toUpperCase()
                  : '?',
              style: TextStyle(color: colors.onPrimaryContainer),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  split.memberName.isNotEmpty
                      ? split.memberName
                      : 'Unknown Member',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                if (splitType == ExpenseSplitType.percentage &&
                    split.percentage != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${split.percentage!.toStringAsFixed(2)}%',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),

          Text(
            formatAmount(split.amountInPaise),
            style: TextStyle(
              color: colors.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String title,
    required String value,
    required ColorScheme colors,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: colors.primary),
      title: Text(
        title,
        style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
      ),
      subtitle: Text(
        value,
        style: TextStyle(color: colors.onSurface, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildSplitTypeBadge(ExpenseEntity expense) {
    final label = switch (expense.splitType) {
      ExpenseSplitType.equal => 'Equal Split',
      ExpenseSplitType.exact => 'Exact Split',
      ExpenseSplitType.percentage => 'Percentage Split',
    };

    return Chip(
      avatar: const Icon(Icons.call_split, size: 16),
      label: Text(label),
    );
  }
}
