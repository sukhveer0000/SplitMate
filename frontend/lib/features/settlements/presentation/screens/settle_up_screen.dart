import 'package:flutter/material.dart';
import 'package:frontend/features/settlements/domain/entities/settlement_suggestion_entity.dart';
import 'package:frontend/features/settlements/presentation/controllers/settlement_controller.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SettleUpScreen extends StatelessWidget {
  SettleUpScreen({super.key});

  final String groupId = Get.arguments as String;

  final SettlementController controller = Get.find();

  String formatAmount(int amountInPaise) {
    return '₹${(amountInPaise / 100).toStringAsFixed(2)}';
  }

  void confirmSettlement(SettlementSuggestionEntity suggestion) {
    Get.dialog(
      AlertDialog(
        title: const Text('Confirm Settlement'),
        content: Text(
          '${suggestion.fromMemberName} has paid '
          '${formatAmount(suggestion.amountInPaise)} to '
          '${suggestion.toMemberName}?',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          Builder(
            builder: (dialogContext) {
              return Obx(
                () => ElevatedButton(
                  onPressed: controller.isSaving.value
                      ? null
                      : () async {
                          final success = await controller.recordSettlement(
                            groupId: groupId,
                            suggestion: suggestion,
                          );

                          if (success && dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                          }
                        },
                  child: controller.isSaving.value
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Confirm'),
                ),
              );
            },
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    // Fetch API data once. Controller prevents duplicate requests.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadSettlementData(groupId);
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Settle Up')),

      body: Obx(() {
        if (controller.isLoading.value &&
            controller.suggestions.isEmpty &&
            controller.settlements.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.isNotEmpty &&
            controller.suggestions.isEmpty &&
            controller.settlements.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48),

                  const SizedBox(height: 12),

                  Text(
                    controller.errorMessage.value,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 16),

                  ElevatedButton(
                    onPressed: () {
                      controller.loadSettlementData(
                        groupId,
                        forceRefresh: true,
                      );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final suggestions = controller.suggestions;
        final history = controller.settlements;

        return RefreshIndicator(
          onRefresh: () {
            return controller.loadSettlementData(groupId, forceRefresh: true);
          },

          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),

            children: [
              // Suggested Payments
              _buildSectionTitle(
                'Suggested Payments',
                'Complete these payments to settle all balances.',
              ),

              const SizedBox(height: 16),

              if (suggestions.isEmpty)
                _buildEmptyState(colors)
              else
                ...suggestions.map(
                  (suggestion) => _buildSuggestionCard(suggestion, colors),
                ),

              const SizedBox(height: 32),

              // Settlement History
              _buildSectionTitle(
                'Settlement History',
                'Previously recorded payments.',
              ),

              const SizedBox(height: 16),

              if (history.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No settlements recorded yet.'),
                  ),
                )
              else
                ...history.reversed.map(
                  (settlement) => Card(
                    margin: const EdgeInsets.only(bottom: 12),

                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: colors.primaryContainer,
                        child: Icon(
                          LucideIcons.check,
                          color: colors.onPrimaryContainer,
                        ),
                      ),

                      title: Text(
                        '${settlement.fromMemberName} → '
                        '${settlement.toMemberName}',
                      ),

                      subtitle: Text(
                        'Recorded on '
                        '${settlement.settledAt.day}/'
                        '${settlement.settledAt.month}/'
                        '${settlement.settledAt.year}',
                      ),

                      trailing: Text(
                        formatAmount(settlement.amountInPaise),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: colors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 4),

        Text(subtitle, style: const TextStyle(fontSize: 13)),
      ],
    );
  }

  Widget _buildSuggestionCard(
    SettlementSuggestionEntity suggestion,
    ColorScheme colors,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),

      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    suggestion.fromMemberName,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),

                Icon(LucideIcons.arrowRight, color: colors.primary),

                Expanded(
                  child: Text(
                    suggestion.toMemberName,
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Text(
              formatAmount(suggestion.amountInPaise),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: colors.primary,
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,

              child: Obx(
                () => ElevatedButton.icon(
                  onPressed: controller.isSaving.value
                      ? null
                      : () => confirmSettlement(suggestion),

                  icon: const Icon(LucideIcons.check),

                  label: const Text('Mark as Settled'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ColorScheme colors) {
    return Container(
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        children: [
          Icon(LucideIcons.checkCircle, size: 48, color: colors.primary),

          const SizedBox(height: 12),

          const Text(
            'All Settled!',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 4),

          const Text(
            'Everyone is up to date. '
            'There are no pending payments.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
