import 'package:get/get.dart';
import 'app_routes.dart';
import '../../modules/splash/views/splash_view.dart';
import '../../modules/auth/views/login_view.dart';
import '../../modules/auth/views/register_view.dart';
import '../../modules/auth/views/forgot_password_view.dart';
import '../../modules/dashboard/views/dashboard_view.dart';
import '../bindings/dashboard_binding.dart';

class AppPages {
  static final pages = [
    GetPage(name: Routes.splash, page: () => const SplashView()),
    GetPage(name: Routes.login, page: () => const LoginView()),
    GetPage(name: Routes.register, page: () => const RegisterView()),
    GetPage(name: Routes.forgot, page: () => const ForgotPasswordView()),
    GetPage(name: Routes.dashboard, page: () => const DashboardView(), binding: DashboardBinding()),
  ];
}
