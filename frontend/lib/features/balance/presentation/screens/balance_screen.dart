import 'package:flutter/material.dart';
import 'package:frontend/features/balance/presentation/controllers/balance_controller.dart';
import 'package:get/get.dart';

class BalancesScreen extends StatelessWidget {
  const BalancesScreen({super.key});

  String formatAmount(int amountInPaise) {
    return '₹${(amountInPaise.abs() / 100).toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final String groupId = Get.arguments as String;

    final BalanceController controller = Get.find<BalanceController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchGroupBalances(groupId);
    });
    
    return Scaffold(
      appBar: AppBar(title: const Text('Group Balances')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(controller.errorMessage.value),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => controller.fetchGroupBalances(groupId),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final groupBalance = controller.groupBalance.value;

        if (groupBalance == null || groupBalance.members.isEmpty) {
          return const Center(child: Text('No balance information available.'));
        }

        final balances = groupBalance.members;

        final totalReceivable = groupBalance.totalToReceive;
        final totalPayable = groupBalance.totalToPay;

        // Yahan tumhara existing ListView UI rahega.

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Summary Section
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Members will receive',
                    amount: totalReceivable,
                    icon: Icons.arrow_downward,
                    color: Colors.green,
                    colors: colors,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Members need to pay',
                    amount: totalPayable,
                    icon: Icons.arrow_upward,
                    color: Colors.red,
                    colors: colors,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Members Section
            const Text(
              'Member Balances',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Text(
              'Outstanding balances after settlements.',
              style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
            ),

            const SizedBox(height: 16),

            ...balances.map((member) {
              final balance = member.netBalance;

              final isPositive = balance > 0;
              final isNegative = balance < 0;

              final balanceColor = isPositive
                  ? Colors.green
                  : isNegative
                  ? Colors.red
                  : colors.onSurfaceVariant;

              final symbol = isPositive
                  ? '+'
                  : isNegative
                  ? '−'
                  : '';

              final status = isPositive
                  ? 'Will receive'
                  : isNegative
                  ? 'Needs to pay'
                  : 'All clear';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: colors.primaryContainer,
                            child: Text(
                              member.memberName.isNotEmpty
                                  ? member.memberName[0].toUpperCase()
                                  : '?',
                              style: TextStyle(
                                color: colors.onPrimaryContainer,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  member.memberName,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  status,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: balanceColor,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Text(
                            '$symbol${formatAmount(balance)}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: balanceColor,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      Divider(color: colors.outlineVariant, height: 1),

                      const SizedBox(height: 12),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildDetail(
                            'Total Paid',
                            formatAmount(member.totalPaid),
                            colors,
                          ),
                          _buildDetail(
                            'Total Share',
                            formatAmount(member.totalShare),
                            colors,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      }),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required int amount,
    required IconData icon,
    required Color color,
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
          Icon(icon, color: color, size: 22),

          const SizedBox(height: 12),

          Text(
            title,
            style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
          ),

          const SizedBox(height: 6),

          Text(
            formatAmount(amount),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetail(String title, String amount, ColorScheme colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 4),
        Text(
          amount,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
