import 'package:flutter/material.dart';
import 'package:frontend/app/routes/app_routes.dart';
import 'package:frontend/core/widgets/empty_state_widgets.dart';
import 'package:frontend/features/expenses/presentation/controllers/expense_controller.dart';
import 'package:frontend/features/groups/domain/entities/group_entity.dart';
import 'package:frontend/features/groups/presentation/controllers/group_details_controller.dart';
import 'package:frontend/features/groups/presentation/controllers/group_members_controller.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class GroupDetailsScreen extends StatelessWidget {
  const GroupDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final initialGroup = Get.arguments as GroupEntity;
    final controller = Get.find<GroupDetailsController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchGroupData(initialGroup.id);
    });

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Obx(() {
      // API se updated group milega, otherwise initial group use hoga.
      final group = controller.groupDetails.value ?? initialGroup;

      return Scaffold(
        appBar: AppBar(title: const Text('Group Details'), centerTitle: true),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGroupHeader(group, colors),
              const SizedBox(height: 24),

              _buildStatistics(group, colors),
              const SizedBox(height: 20),

              _buildBalanceAndSettlement(group),
              const SizedBox(height: 28),

              // Members
              _buildSectionHeader('Members', 'View all', colors, () {
                Get.toNamed(AppRoutes.groupMembers, arguments: group);
              }),
              const SizedBox(height: 12),

              _buildEmptyMembers(colors, group),
              const SizedBox(height: 12),

              _buildSectionActionButton(
                title: 'Add Member',
                icon: LucideIcons.userPlus,
                colors: colors,
                onTap: () {
                  Get.toNamed(AppRoutes.addMember, arguments: group);
                },
              ),

              const SizedBox(height: 28),

              // Recent Expenses
              _buildSectionHeader('Recent Expenses', 'View all', colors, () {
                Get.toNamed(AppRoutes.expenses, arguments: group);
              }),
              const SizedBox(height: 12),

              _buildRecetExpenses(colors, group),
              const SizedBox(height: 12),

              _buildSectionActionButton(
                title: 'Add Expense',
                icon: LucideIcons.plus,
                colors: colors,
                onTap: () {
                  Get.toNamed(AppRoutes.addExpense, arguments: group);
                },
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildGroupHeader(GroupEntity group, ColorScheme colors) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(LucideIcons.users, color: Colors.white, size: 32),
          const SizedBox(height: 20),
          Text(
            group.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            group.description.isEmpty
                ? 'No description added'
                : group.description,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 16),
          Text(
            'Created on ${DateFormat('dd MMM yyyy').format(group.createdAt)}',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics(GroupEntity group, ColorScheme colors) {
    final expenseController = Get.find<ExpenseController>();
    final membersController = Get.find<GroupMembersController>();

    return Obx(() {
      final expenses = expenseController.getExpenses(group.id);
      final memberCount = membersController.getMembers(group.id).length;

      final totalAmount = expenses.fold<int>(
        0,
        (total, expense) => total + expense.amountInPaise,
      );

      return Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'Members',
              '$memberCount',
              LucideIcons.users,
              colors,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Total Spent',
              '₹${(totalAmount / 100).toStringAsFixed(2)}',
              LucideIcons.wallet,
              colors,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    ColorScheme colors,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colors.primary),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    String action,
    ColorScheme colors,
    VoidCallback onTap,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        TextButton(onPressed: onTap, child: Text(action)),
      ],
    );
  }

  // Reusable action button
  Widget _buildSectionActionButton({
    required String title,
    required IconData icon,
    required ColorScheme colors,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(title),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyMembers(ColorScheme colors, GroupEntity group) {
    final membersController = Get.find<GroupMembersController>();

    return Obx(() {
      if (membersController.isLoadingMembers.value) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(),
          ),
        );
      }

      final members = membersController.getMembers(group.id);

      if (members.isEmpty) {
        return const EmptyStateWidget(
          icon: Icons.people_outline,
          title: 'No members found',
          message: 'Add members to start sharing expenses.',
        );
      }

      return Column(
        children: members.take(3).map((member) {
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(child: Text(member.name[0].toUpperCase())),
            title: Text(member.name),
            subtitle: Text(member.email),
            trailing: Text(member.role),
          );
        }).toList(),
      );
    });
  }

  Widget _buildRecetExpenses(ColorScheme colors, GroupEntity group) {
    final expenseController = Get.find<ExpenseController>();

    return Obx(() {
      if (expenseController.isLoadingExpenses.value) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(),
          ),
        );
      }

      final expenses = expenseController.getExpenses(group.id);

      if (expenses.isEmpty) {
        return const EmptyStateWidget(
          icon: Icons.receipt_long_outlined,
          title: 'No expenses yet',
          message: 'Add your first expense to start tracking shared spending.',
        );
      }

      return Column(
        children: expenses.take(3).map((expense) {
          return InkWell(
            onTap: () {
              Get.toNamed(AppRoutes.expenseDetails, arguments: expense);
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Row(
                children: [
                  Container(
                    height: 44,
                    width: 44,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      LucideIcons.receipt,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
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
                        const SizedBox(height: 4),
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
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  Widget _buildBalanceAndSettlement(GroupEntity group) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              Get.toNamed(AppRoutes.balances, arguments: group.id);
            },
            icon: const Icon(LucideIcons.wallet, size: 18),
            label: const Text(
              'Balances',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              minimumSize: const Size(0, 52),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              Get.toNamed(AppRoutes.settleUp, arguments: group.id);
            },
            icon: const Icon(LucideIcons.arrowLeftRight, size: 18),
            label: const Text(
              'Make Payment',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              minimumSize: const Size(0, 52),
            ),
          ),
        ),
      ],
    );
  }
}
