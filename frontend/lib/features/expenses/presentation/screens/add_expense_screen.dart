import 'package:flutter/material.dart';
import 'package:frontend/features/expenses/domain/entities/expense_entity.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../features/groups/domain/entities/group_entity.dart';
import '../controllers/expense_controller.dart';

class AddExpenseScreen extends GetView<ExpenseController> {
  const AddExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final group = Get.arguments as GroupEntity;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Add Expense')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              group.name,
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14),
            ),

            const SizedBox(height: 24),

            // Expense Title
            TextField(
              controller: controller.titleController,
              decoration: const InputDecoration(
                labelText: 'Expense Title',
                hintText: 'e.g. Dinner, Hotel, Transport',
                prefixIcon: Icon(LucideIcons.receipt),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            // Expense Amount
            TextField(
              controller: controller.amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Amount',
                hintText: 'Enter amount',
                prefixIcon: Icon(LucideIcons.indianRupee),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 28),

            // Paid By
            Text('Paid By', style: Theme.of(context).textTheme.titleMedium),

            const SizedBox(height: 12),

            Obx(() {
              final paidById = controller.paidByMemberId.value;
              final members = controller.groupMembers;

              return DropdownButtonFormField<String>(
                value: members.any((member) => member.id == paidById)
                    ? paidById
                    : null,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(LucideIcons.user),
                ),
                items: members.map((member) {
                  return DropdownMenuItem<String>(
                    value: member.id,
                    child: Text(member.name),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    controller.paidByMemberId.value = value;
                  }
                },
              );
            }),

            const SizedBox(height: 28),

            // Split Between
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

            Obx(() {
              final selectedIds = controller.selectedMembers.toList();

              return Column(
                children: controller.groupMembers.map((member) {
                  final isSelected = selectedIds.contains(member.id);

                  return CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: isSelected,
                    title: Text(member.name),
                    subtitle: Text(member.email),
                    secondary: CircleAvatar(
                      child: Text(member.name[0].toUpperCase()),
                    ),
                    onChanged: (_) {
                      controller.toggleMember(member.id);
                    },
                  );
                }).toList(),
              );
            }),

            const SizedBox(height: 24),

            // Split Type
            _buildSplitTypeSelector(),

            const SizedBox(height: 20),

            // Split Inputs
            _buildSplitInputs(),

            const SizedBox(height: 12),

            // Split Summary
            _buildSplitSummary(context),

            const SizedBox(height: 28),

            // Save Expense
            SizedBox(
              width: double.infinity,
              height: 52,
              child: Obx(
                () => ElevatedButton(
                  onPressed: controller.isSaving.value
                      ? null
                      : () => controller.addExpense(group.id),
                  child: controller.isSaving.value
                      ? const CircularProgressIndicator()
                      : const Text('Save Expense'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Split Type Selector
  Widget _buildSplitTypeSelector() {
    return Obx(() {
      final selectedType = controller.splitType.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Split Type',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: SegmentedButton<ExpenseSplitType>(
              segments: const [
                ButtonSegment(
                  value: ExpenseSplitType.equal,
                  label: Text('Equal'),
                  icon: Icon(Icons.people_outline),
                ),
                ButtonSegment(
                  value: ExpenseSplitType.exact,
                  label: Text('Exact'),
                  icon: Icon(Icons.currency_rupee),
                ),
                ButtonSegment(
                  value: ExpenseSplitType.percentage,
                  label: Text('%'),
                  icon: Icon(Icons.percent),
                ),
              ],
              selected: {selectedType},
              onSelectionChanged: (selection) {
                controller.changeSplitType(selection.first);
              },
            ),
          ),
        ],
      );
    });
  }

  // Custom Split Inputs
  Widget _buildSplitInputs() {
    return Obx(() {
      final selectedIds = controller.selectedMembers.toList();
      final splitType = controller.splitType.value;

      final selectedMembers = controller.groupMembers
          .where((member) => selectedIds.contains(member.id))
          .toList();

      if (selectedMembers.isEmpty) {
        return const Text('Select members to configure their split.');
      }

      if (splitType == ExpenseSplitType.equal) {
        return const Text(
          'The expense will be divided equally among selected members.',
        );
      }

      final exactValues = Map<String, String>.from(controller.exactAmounts);

      final percentageValues = Map<String, String>.from(
        controller.percentageAmounts,
      );

      return Column(
        children: selectedMembers.map((member) {
          final isExact = splitType == ExpenseSplitType.exact;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextFormField(
              key: ValueKey('${splitType.name}_${member.id}'),
              initialValue: isExact
                  ? exactValues[member.id] ?? ''
                  : percentageValues[member.id] ?? '',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (value) {
                if (isExact) {
                  controller.updateExactAmount(member.id, value);
                } else {
                  controller.updatePercentage(member.id, value);
                }
              },
              decoration: InputDecoration(
                labelText: isExact
                    ? '${member.name} - Amount'
                    : '${member.name} - Percentage',
                prefixIcon: Icon(
                  isExact ? Icons.currency_rupee : Icons.percent,
                ),
                border: const OutlineInputBorder(),
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  Widget _buildSplitSummary(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller.amountController,
      builder: (context, amountValue, child) {
        return Obx(() {
          final selectedCount = controller.selectedMembers.length;
          final splitType = controller.splitType.value;

          if (selectedCount == 0) {
            return _buildPreviewMessage(
              'Select members to see their individual shares.',
              Icons.people_outline,
              context,
            );
          }

          final validationMessage = controller.validateSplit(amountValue.text);

          if (validationMessage != null) {
            return _buildPreviewMessage(
              validationMessage,
              Icons.warning_amber_rounded,
              context,
            );
          }

          final splits = controller.getPreviewSplits(amountValue.text);

          if (splits == null) {
            return _buildPreviewMessage(
              'Unable to calculate expense splits.',
              Icons.error_outline,
              context,
            );
          }
          final totalAllocated = splits.fold<int>(
            0,
            (sum, split) => sum + split.amountInPaise,
          );

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Split Preview',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Chip(label: Text(splitType.name.toUpperCase())),
                    ],
                  ),

                  const SizedBox(height: 12),

                  ...splits.map((split) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            child: Text(split.memberName[0].toUpperCase()),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  split.memberName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),

                                if (split.percentage != null)
                                  Text(
                                    '${split.percentage!.toStringAsFixed(2)}%',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ),

                          Text(
                            '₹${(split.amountInPaise / 100).toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    );
                  }),

                  const Divider(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Distributed',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '₹${(totalAllocated / 100).toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Split is valid',
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
  }

  Widget _buildPreviewMessage(
    String message,
    IconData icon,
    BuildContext context,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
