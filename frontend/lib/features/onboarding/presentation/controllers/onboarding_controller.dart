import 'package:frontend/app/routes/app_routes.dart';
import 'package:frontend/core/services/storage_service.dart';
import 'package:get/get.dart';

class OnboardingController extends GetxController {
  final currentPage = 0.obs;

  final pages = [
    {
      'title': 'Track Shared Expenses',
      'description': 'Keep all your group expenses organized in one place.',
      'icon': 'wallet',
    },
    {
      'title': 'Split Bills Easily',
      'description': 'Split expenses equally or customize everyone\'s share.',
      'icon': 'users',
    },
    {
      'title': 'Settle Up Faster',
      'description':
          'Know exactly who Needs to pay whom and settle balances easily.',
      'icon': 'check',
    },
  ];

  void nextPage() {
    if (currentPage.value < pages.length - 1) {
      currentPage.value++;
    } else {
      completeOnboarding();
    }
  }

  void skipOnboarding() {
    completeOnboarding();
  }

  Future<void> completeOnboarding() async {
    await StorageService.saveOnboardingStatus(true);
    Get.offAllNamed(AppRoutes.login);
  }
}
