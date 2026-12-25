import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../controllers/onboarding_controller.dart';

class OnboardingScreen extends GetView<OnboardingController> {
  const OnboardingScreen({super.key});

  IconData _getIcon(String icon) {
    switch (icon) {
      case 'wallet':
        return LucideIcons.wallet;
      case 'users':
        return LucideIcons.users;
      default:
        return LucideIcons.checkCircle;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: controller.skipOnboarding,
                  child: const Text('Skip'),
                ),
              ),

              const Spacer(),

              Obx(() {
                final page = controller.pages[controller.currentPage.value];

                return Column(
                  children: [
                    Container(
                      height: 220,
                      width: 220,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Icon(
                        _getIcon(page['icon']!),
                        size: 100,
                        color: AppColors.primary,
                      ),
                    ),

                    const SizedBox(height: 48),

                    Text(
                      page['title']!,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.heading,
                    ),

                    const SizedBox(height: 16),

                    Text(
                      page['description']!,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.6,
                      ),
                    ),
                  ],
                );
              }),

              const Spacer(),

              Obx(() {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(controller.pages.length, (index) {
                    final isActive = controller.currentPage.value == index;

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      width: isActive ? 26 : 8,
                      decoration: BoxDecoration(
                        color: isActive ? AppColors.primary : AppColors.border,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    );
                  }),
                );
              }),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: controller.nextPage,
                  child: Obx(
                    () => Text(
                      controller.currentPage.value ==
                              controller.pages.length - 1
                          ? 'Get Started'
                          : 'Continue',
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
