import 'package:frontend/core/network/api_client.dart';
import 'package:frontend/features/auth/data/repositories/api_auth_repository.dart';
import 'package:frontend/features/auth/domain/repositories/auth_repository.dart';
import 'package:frontend/features/auth/domain/usecases/forgot_password_usecase.dart';
import 'package:frontend/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:frontend/features/auth/domain/usecases/login_usecase.dart';
import 'package:frontend/features/auth/domain/usecases/register_usecase.dart';
import 'package:get/get.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<ApiClient>(ApiClient(), permanent: true);

    Get.put<AuthRepository>(
      ApiAuthRepository(Get.find<ApiClient>()),
      permanent: true,
    );

    Get.put(LoginUseCase(Get.find<AuthRepository>()), permanent: true);

    Get.put(RegisterUseCase(Get.find<AuthRepository>()), permanent: true);

    Get.put(ForgotPasswordUseCase(Get.find<AuthRepository>()), permanent: true);

    Get.put(GetCurrentUserUseCase(Get.find<AuthRepository>()), permanent: true);
  }
}
