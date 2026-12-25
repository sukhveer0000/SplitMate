import 'package:frontend/app/routes/app_routes.dart';
import 'package:frontend/features/auth/presentation/bindings/auth_binding.dart';
import 'package:frontend/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:frontend/features/auth/presentation/screens/login_screen.dart';
import 'package:frontend/features/auth/presentation/screens/register_screen.dart';
import 'package:frontend/features/balance/presentation/screens/balance_screen.dart';
import 'package:frontend/features/expenses/presentation/bindings/add_expense_binding.dart';
import 'package:frontend/features/expenses/presentation/bindings/edit_expense_binding.dart';
import 'package:frontend/features/expenses/presentation/screens/add_expense_screen.dart';
import 'package:frontend/features/expenses/presentation/screens/edit_expense_screen.dart';
import 'package:frontend/features/expenses/presentation/screens/expense_details_screen.dart';
import 'package:frontend/features/expenses/presentation/screens/expense_list_screen.dart';
import 'package:frontend/features/groups/presentation/screens/add_member_screen.dart';
import 'package:frontend/features/groups/presentation/screens/create_group_screen.dart';
import 'package:frontend/features/groups/presentation/screens/grooup_members_screen.dart';
import 'package:frontend/features/groups/presentation/screens/group_details_screen.dart';
import 'package:frontend/features/groups/presentation/screens/group_screen.dart';
import 'package:frontend/features/home/presentation/bindings/main_binding.dart';
import 'package:frontend/features/home/presentation/screens/main_screen.dart';
import 'package:frontend/features/notifications/presentation/bindings/notification_binding.dart';
import 'package:frontend/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:frontend/features/onboarding/presentation/bindings/onboarding_binding.dart';
import 'package:frontend/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:frontend/features/profile/presentation/bindings.dart/profile_binding.dart';
import 'package:frontend/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:frontend/features/settings/presentation/bindings/settings_binding.dart';
import 'package:frontend/features/settings/presentation/screens/settings_screen.dart';
import 'package:frontend/features/settlements/presentation/screens/settle_up_screen.dart';
import 'package:frontend/features/splash/presentation/bindings/splash_binding.dart';
import 'package:frontend/features/splash/presentation/screens/splash_screen.dart';
import 'package:get/get.dart';

class AppPages {
  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
    ),

    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingScreen(),
      binding: OnboardingBinding(),
    ),

    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      binding: AuthBinding(),
    ),

    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterScreen(),
      binding: AuthBinding(),
    ),

    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordScreen(),
      binding: AuthBinding(),
    ),

    GetPage(
      name: AppRoutes.main,
      page: () => const MainScreen(),
      binding: MainBinding(),
    ),

    GetPage(name: AppRoutes.createGroup, page: () => const CreateGroupScreen()),

    GetPage(
      name: AppRoutes.groupDetails,
      page: () => const GroupDetailsScreen(),
    ),

    GetPage(
      name: AppRoutes.groupMembers,
      page: () => const GroupMembersScreen(),
    ),

    GetPage(
      name: AppRoutes.addExpense,
      page: () => const AddExpenseScreen(),
      binding: AddExpenseBinding(),
    ),
    GetPage(name: AppRoutes.expenses, page: () => const ExpensesScreen()),

    GetPage(
      name: AppRoutes.expenseDetails,
      page: () => const ExpenseDetailsScreen(),
    ),
    GetPage(name: AppRoutes.balances, page: () => const BalancesScreen()),
    GetPage(name: AppRoutes.settleUp, page: () => SettleUpScreen()),
    GetPage(name: AppRoutes.groups, page: () => const GroupsScreen()),
    GetPage(
      name: AppRoutes.editProfile,
      page: () => const EditProfileScreen(),
      binding: ProfileBinding(),
    ),

    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsScreen(),
      binding: SettingsBinding(),
    ),

    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsScreen(),
      binding: NotificationsBinding(),
    ),

    GetPage(
      name: AppRoutes.editExpense,
      page: () => EditExpenseScreen(),
      binding: EditExpenseBinding(),
    ),

    GetPage(
      name: AppRoutes.addMember,
      page: () => AddMemberScreen(),
      binding: EditExpenseBinding(),
    ),
  ];
}
