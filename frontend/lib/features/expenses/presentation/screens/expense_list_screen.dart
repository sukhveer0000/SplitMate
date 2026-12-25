import 'package:flutter/material.dart';
import 'package:frontend/app/routes/app_routes.dart';
import 'package:frontend/features/expenses/domain/entities/expense_entity.dart';
import 'package:frontend/features/expenses/presentation/controllers/expense_controller.dart';
import 'package:frontend/features/groups/domain/entities/group_entity.dart';
import 'package:frontend/features/groups/presentation/controllers/group_members_controller.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ExpenseController>();
    final group = Get.arguments as GroupEntity;

    final colors = Theme.of(context).colorScheme;

    // Get members belonging to the selected group.
    final groupMembers = Get.find<GroupMembersController>().getMembers(
      group.id,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('All Expenses')),
      body: Column(
        children: [
          // Search and filters
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Column(
              children: [
                TextField(
                  onChanged: (value) {
                    controller.searchQuery.value = value;
                  },
                  decoration: InputDecoration(
                    hintText: 'Search expenses...',
                    prefixIcon: const Icon(LucideIcons.search),
                    filled: true,
                    fillColor: colors.surfaceContainerHighest,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Payer filter and sorting
                Row(
                  children: [
                    Expanded(
                      child: Obx(
                        () => DropdownButtonFormField<String>(
                          value: controller.selectedPayerId.value,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Paid By',
                            prefixIcon: const Icon(LucideIcons.user),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: 'all',
                              child: Text('All Members'),
                            ),
                            ...groupMembers.map(
                              (member) => DropdownMenuItem(
                                value: member.id,
                                child: Text(
                                  member.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              controller.selectedPayerId.value = value;
                            }
                          },
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Obx(
                      () => IconButton.filledTonal(
                        tooltip: controller.sortNewestFirst.value
                            ? 'Newest first'
                            : 'Oldest first',
                        onPressed: () {
                          controller.sortNewestFirst.value =
                              !controller.sortNewestFirst.value;
                        },
                        icon: Icon(
                          controller.sortNewestFirst.value
                              ? LucideIcons.arrowDownWideNarrow
                              : LucideIcons.arrowUpWideNarrow,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Date filter and clear filters
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: controller.selectDateRange,
                        icon: const Icon(LucideIcons.calendarDays, size: 18),
                        label: Obx(() {
                          final start = controller.startDate.value;
                          final end = controller.endDate.value;

                          if (start == null || end == null) {
                            return const Text('Date Range');
                          }

                          return Text(
                            '${DateFormat('dd MMM').format(start)} - '
                            '${DateFormat('dd MMM').format(end)}',
                            overflow: TextOverflow.ellipsis,
                          );
                        }),
                      ),
                    ),

                    TextButton(
                      onPressed: controller.clearFilters,
                      child: const Text('Clear Filters'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Expense list
          Expanded(
            child: Obx(() {
              final expenses = controller.getFilteredExpenses(group.id);

              if (expenses.isEmpty) {
                return _buildEmptyState(
                  colors,
                  controller.getExpenses(group.id).isEmpty
                      ? 'No expenses yet'
                      : 'No matching expenses found',
                  controller.getExpenses(group.id).isEmpty
                      ? 'Add your first expense to get started.'
                      : 'Try changing your search or filters.',
                );
              }

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Expense History',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '${expenses.length} expenses',
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      itemCount: expenses.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final expense = expenses[index];

                        return _ExpenseCard(
                          expense: expense,
                          onTap: () {
                            Get.toNamed(
                              AppRoutes.expenseDetails,
                              arguments: expense,
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ColorScheme colors, String title, String subtitle) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.receipt, size: 52, color: colors.onSurfaceVariant),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ExpenseCard extends StatelessWidget {
  final ExpenseEntity expense;
  final VoidCallback onTap;

  const _ExpenseCard({required this.expense, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: colors.primaryContainer,
              child: Icon(
                LucideIcons.receipt,
                color: colors.onPrimaryContainer,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.title,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    'Paid by ${expense.paidByName}',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    DateFormat('dd MMM yyyy').format(expense.createdAt),
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            Text(
              '₹${(expense.amountInPaise / 100).toStringAsFixed(2)}',
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(width: 6),

            Icon(
              LucideIcons.chevronRight,
              color: colors.onSurfaceVariant,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
