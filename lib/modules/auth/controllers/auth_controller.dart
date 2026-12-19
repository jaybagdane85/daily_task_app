import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';
import '../../../data/models/user_model.dart';

class AuthController extends GetxController {
  final _auth = Get.find<AuthService>();
  final loading = false.obs;
  final remember = false.obs;
  UserModel? current;

  Future<void> login(String name, String password) async {
    if (name.trim().isEmpty || password.isEmpty) {
      Get.snackbar('Check your details', 'Enter your name and password.');
      return;
    }
    if (loading.value) return;
    loading.value = true;
    try {
      current = await _auth.login(name, password, remember.value);
      if (current == null) {
        Get.snackbar('Sign in failed', 'Incorrect name or password.');
        return;
      }
      Get.offAllNamed(Routes.dashboard);
    } catch (_) {
      Get.snackbar('Sign in failed', 'Please try again.');
    } finally {
      loading.value = false;
    }
  }

  Future<void> register(String name, String email, String password) async {
    if (loading.value) return;
    loading.value = true;
    try {
      await _auth.register(name, email, password);
      Get.snackbar('Account created', 'You can now sign in with your name.');
      Get.offNamed(Routes.login);
    } catch (error) {
      Get.snackbar(
        'Could not create account',
        error.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      loading.value = false;
    }
  }

  Future<List<UserModel>> recoveryAccounts() => _auth.recoveryAccounts();

  Future<void> resetPassword(String accountId, String password) async {
    if (accountId.isEmpty) {
      Get.snackbar('Choose an account', 'Select the account to update.');
      return;
    }
    if (loading.value) return;
    loading.value = true;
    try {
      final updated = await _auth.resetPasswordForAccount(accountId, password);
      if (!updated) {
        Get.snackbar(
          'Reset failed',
          'The selected account could not be updated.',
        );
        return;
      }
      Get.snackbar('Password updated', 'Sign in using your new password.');
      Get.offNamed(Routes.login);
    } catch (_) {
      Get.snackbar('Reset failed', 'Please try again.');
    } finally {
      loading.value = false;
    }
  }
}
