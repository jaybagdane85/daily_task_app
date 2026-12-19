import 'package:get/get.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/session_service.dart';
import '../../modules/auth/controllers/auth_controller.dart';
import '../../modules/splash/controllers/splash_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(SessionService());
    Get.put(AuthService());
    Get.put(AuthController());
    Get.put(SplashController());
  }
}
