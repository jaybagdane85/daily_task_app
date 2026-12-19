import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';

class SplashController extends GetxController {
  final _auth = Get.find<AuthService>();
  @override
  void onReady() {
    super.onReady();
    _start();
  }

  Future<void> _start() async {
    final elapsed = Stopwatch()..start();
    try {
      final u = await _auth.restore();
      // Let the black title finish its short fade while session restoration
      // runs; then replace it with the same authenticated destination as before.
      await _finishSplashFade(elapsed);
      if (u != null)
        Get.offAllNamed(Routes.dashboard);
      else
        Get.offAllNamed(Routes.login);
    } catch (_) {
      await _finishSplashFade(elapsed);
      Get.offAllNamed(Routes.login);
    }
  }

  Future<void> _finishSplashFade(Stopwatch elapsed) async {
    const fadeDuration = Duration(milliseconds: 420);
    final remaining = fadeDuration - elapsed.elapsed;
    if (remaining > Duration.zero) await Future<void>.delayed(remaining);
  }
}
