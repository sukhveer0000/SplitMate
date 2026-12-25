import 'package:flutter/material.dart';
import 'package:frontend/app/routes/app_routes.dart';
import 'package:frontend/core/theme/app_text_styles.dart';
import 'package:frontend/core/widgets/empty_state_widgets.dart';
import 'package:frontend/features/activity/domain/entities/activity_entitty.dart';
import 'package:frontend/features/activity/presentation/controllers/activity_controller.dart';
import 'package:frontend/features/expenses/presentation/controllers/expense_controller.dart';
import 'package:frontend/features/groups/domain/entities/group_entity.dart';
import 'package:frontend/features/groups/presentation/controllers/group_controller.dart';
import 'package:frontend/features/groups/presentation/controllers/group_members_controller.dart';
import 'package:frontend/features/home/presentation/controllers/dashboard_controller.dart';
import 'package:frontend/features/home/presentation/controllers/personal_balance_controller.dart';
import 'package:frontend/features/profile/presentation/controllers/profile_controller.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class HomeDashboardScreen extends StatelessWidget {
  HomeDashboardScreen({super.key});

  final GroupController groupController = Get.find();
  final GroupMembersController membersController = Get.find();
  final ExpenseController expenseController = Get.find();
  final ActivityController activityController = Get.find();
  final PersonalBalanceController _personalBalanceController =
      Get.find<PersonalBalanceController>();
  final DashboardController dashboardController = Get.find();
  final ProfileController profileController = Get.find();

  String _formatAmount(int amountInPaise) {
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 2,
    ).format(amountInPaise / 100);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: dashboardController.loadDashboardData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),

                const SizedBox(height: 16),

                // Dashboard loading indicator.
                Obx(
                  () => dashboardController.isLoading.value
                      ? const LinearProgressIndicator()
                      : const SizedBox.shrink(),
                ),

                const SizedBox(height: 12),

                _buildPersonalBalanceCard(context),

                const SizedBox(height: 24),

                _buildSectionHeader(
                  context: context,
                  title: "Quick Actions",
                  subtitle: "Manage your expenses with ease",
                ),

                const SizedBox(height: 16),

                _buildQuickActions(context),

                const SizedBox(height: 28),

                _buildSectionHeader(
                  context: context,
                  title: "Overview",
                  subtitle: "Your activity at a glance",
                ),

                const SizedBox(height: 16),

                _buildDashboardStatistics(colors),

                const SizedBox(height: 28),

                _buildGroupsSection(context),

                const SizedBox(height: 28),

                _buildSectionHeader(
                  context: context,
                  title: "Recent Activity",
                  subtitle:
                      "Stay updated with what's happening in your groups.",
                ),

                const SizedBox(height: 16),

                _buildRecentActivities(colors),

                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final user = profileController.currentUser.value;
    final fullName = user?['fullName'] ?? 'User';
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good evening,',
                style: AppTextStyles.body.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                '$fullName 👋',
                style: AppTextStyles.heading.copyWith(color: colors.onSurface),
              ),
            ],
          ),
        ),

        GestureDetector(
          onTap: () {
            Get.toNamed(AppRoutes.notifications);
          },
          child: Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              color: colors.onSurface,
            ),
          ),
        ),

        const SizedBox(width: 12),

        CircleAvatar(
          radius: 23,
          backgroundColor: colors.primary.withValues(alpha: 0.12),
          child: Text(
            'S',
            style: TextStyle(
              color: colors.primary,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
      ],
    );
  }

  Widget _quickAction(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _quickAction(
            context,
            title: 'Add Expense',
            icon: LucideIcons.receipt,
            color: Colors.blue,
            onTap: () => _handleQuickAction('addExpense'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _quickAction(
            context,
            title: 'Create Group',
            icon: LucideIcons.users,
            color: Colors.purple,
            onTap: () {
              Get.toNamed(AppRoutes.createGroup);
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _quickAction(
            context,
            title: 'Make Payment',
            icon: LucideIcons.arrowLeftRight,
            color: Colors.green,
            onTap: () => _handleQuickAction('makePayment'),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentActivities(ColorScheme colors) {
    return Obx(() {
      final activities = activityController.activities.take(5).toList();

      if (activities.isEmpty) {
        return const EmptyStateWidget(
          icon: Icons.history_rounded,
          title: 'No activity yet',
          message:
              'Your group expenses, payments and other updates will appear here.',
        );
      }

      return Column(
        children: activities.map((activity) {
          final icon = switch (activity.type) {
            ActivityType.expenseAdded => Icons.receipt_long_rounded,
            ActivityType.settlementRecorded => Icons.currency_exchange_rounded,
            ActivityType.memberAdded => Icons.person_add_alt_1_rounded,
            ActivityType.groupCreated => Icons.group_add_rounded,
            ActivityType.memberRemoved => Icons.group_remove_rounded,
          };

          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: colors.primaryContainer,
              child: Icon(icon, color: colors.onPrimaryContainer),
            ),
            title: Text(
              activity.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(activity.description),
            trailing: activity.amountInPaise != null
                ? Text(
                    '₹${(activity.amountInPaise! / 100).toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  )
                : null,
          );
        }).toList(),
      );
    });
  }

  Widget _buildDashboardStatistics(ColorScheme colors) {
    return Obx(() {
      final totalGroups = groupController.totalGroups;
      final totalMembers = groupController.totalMembers;
      final totalExpenses = expenseController.totalExpenses;
      final totalSpent = expenseController.totalSpentInPaise;

      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Groups',
                  value: '$totalGroups',
                  icon: Icons.groups_rounded,
                  colors: colors,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'Members',
                  value: '$totalMembers',
                  icon: Icons.people_alt_rounded,
                  colors: colors,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Expenses',
                  value: '$totalExpenses',
                  icon: Icons.receipt_long_rounded,
                  colors: colors,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'Total Spent',
                  value: '₹${(totalSpent / 100).toStringAsFixed(2)}',
                  icon: Icons.account_balance_wallet_rounded,
                  colors: colors,
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required ColorScheme colors,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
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
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required BuildContext context,
    required String title,
    required String subtitle,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          // 'Overview',
          title,
          style: AppTextStyles.title.copyWith(color: colors.onSurface),
        ),
        const SizedBox(height: 4),
        Text(
          // 'Your activity at a glance',
          subtitle,
          style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
        ),
      ],
    );
  }

  void _handleQuickAction(String action) {
    if (groupController.groups.isEmpty) {
      Get.toNamed(
        AppRoutes.createGroup,
        arguments: {'afterCreateAction': action},
      );
      return;
    }

    Get.toNamed(AppRoutes.groups, arguments: {'action': action});
  }

  Widget _buildGroupsSection(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Obx(() {
      final groups = groupController.groups;

      if (groupController.isLoading.value && groups.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(),
          ),
        );
      }

      if (groups.isEmpty) {
        return EmptyStateWidget(
          icon: Icons.groups_outlined,
          title: 'No groups yet',
          message:
              'Create your first group and start sharing expenses with friends.',
          buttonText: 'Create Group',
          onButtonPressed: () {
            Get.toNamed(AppRoutes.createGroup);
          },
        );
      }

      final recentGroups = groups.take(3).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'My Groups',
                style: AppTextStyles.title.copyWith(color: colors.onSurface),
              ),
            ],
          ),

          const SizedBox(height: 14),

          ...recentGroups.map(
            (group) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildGroupCard(context, group),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildGroupCard(BuildContext context, GroupEntity group) {
    final colors = Theme.of(context).colorScheme;

    // final members = membersController.getMembers(group.id);
    final members = group.memberCount;

    // final expenses = expenseController.getExpenses(group.id);

    // final totalSpent = expenses.fold<int>(
    //   0,
    //   (total, expense) => total + expense.amountInPaise,
    // );
    final totalExpenses = group.expenseCount;
    final totalSpent = group.totalSpentInPaise;
    final formattedAmount = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    ).format(totalSpent / 100);

    return InkWell(
      onTap: () {
        Get.toNamed(AppRoutes.groupDetails, arguments: group);
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    group.name,
                    style: AppTextStyles.subtitle.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ),
                Icon(
                  LucideIcons.chevronRight,
                  color: colors.onSurfaceVariant,
                  size: 20,
                ),
              ],
            ),

            const SizedBox(height: 6),

            Text(
              // '${members.length} Members',
              '$members Members',
              style: AppTextStyles.caption.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 16),

            Divider(color: colors.outlineVariant),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Spent',
                      style: AppTextStyles.caption.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formattedAmount,
                      style: AppTextStyles.title.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                ),

                Text(
                  '$totalExpenses Expenses',
                  style: AppTextStyles.caption.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalBalanceCard(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Obx(() {
      final receive = _personalBalanceController.youWillReceive.value;
      final pay = _personalBalanceController.youNeedToPay.value;
      final net = _personalBalanceController.netBalance.value;

      final netColor = net > 0
          ? Colors.green
          : net < 0
          ? Colors.red
          : colors.onSurfaceVariant;

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your Balance', style: Theme.of(context).textTheme.titleLarge),

            const SizedBox(height: 6),

            Text(
              'Your overall financial position',
              style: Theme.of(context).textTheme.bodySmall,
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: _buildBalanceItem(
                    context,
                    title: 'You Will Receive',
                    amount: _formatAmount(receive),
                    color: Colors.green,
                    icon: Icons.arrow_downward_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildBalanceItem(
                    context,
                    title: 'You Need to Pay',
                    amount: _formatAmount(pay),
                    color: Colors.red,
                    icon: Icons.arrow_upward_rounded,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            Divider(color: colors.outlineVariant),
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Net Balance',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${net > 0
                      ? '+'
                      : net < 0
                      ? '-'
                      : ''}${_formatAmount(net.abs())}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: netColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 4),

            Text(
              net > 0
                  ? 'Overall, you will receive money.'
                  : net < 0
                  ? 'Overall, you need to pay money.'
                  : 'You are all settled up!',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: netColor),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildBalanceItem(
    BuildContext context, {
    required String title,
    required String amount,
    required Color color,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 8),
        Text(title, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 6),
        Text(
          amount,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
