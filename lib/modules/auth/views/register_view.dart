import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../../../shared/widgets/auth_header.dart';
import 'auth_form_helpers.dart';

class RegisterView extends GetView<AuthController> {
  const RegisterView({super.key});
  @override
  Widget build(BuildContext context) {
    final name = TextEditingController(),
        email = TextEditingController(),
        password = TextEditingController(),
        confirm = TextEditingController();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Container(
            decoration: authBackground,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Center(
                child: authCard(
                  maxWidth: 470,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AuthHeader(
                        title: 'Create your account',
                        subtitle: 'A clearer day starts with a plan.',
                      ),
                      const SizedBox(height: 24),
                      authField(name, 'Name', Icons.badge_outlined),
                      authField(
                        email,
                        'Email',
                        Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      AuthPasswordField(
                        controller: password,
                        label: 'Password',
                      ),
                      AuthPasswordField(
                        controller: confirm,
                        label: 'Confirm Password',
                        confirm: true,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          'Use 8+ characters, including uppercase, lowercase and a number.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppTheme.muted),
                        ),
                      ),
                      Obx(
                        () => authButton(
                          'Create account',
                          controller.loading.value,
                          () {
                            final emailValid = RegExp(
                              r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                            ).hasMatch(email.text.trim());
                            final strongPassword =
                                password.text.length >= 8 &&
                                RegExp(r'[a-z]').hasMatch(password.text) &&
                                RegExp(r'[A-Z]').hasMatch(password.text) &&
                                RegExp(r'[0-9]').hasMatch(password.text);
                            if (name.text.trim().isEmpty ||
                                !emailValid ||
                                !strongPassword ||
                                password.text != confirm.text) {
                              Get.snackbar(
                                'Check your details',
                                !emailValid
                                    ? 'Enter a valid email address.'
                                    : !strongPassword
                                    ? 'Use 8+ characters with uppercase, lowercase, and a number.'
                                    : password.text != confirm.text
                                    ? 'Passwords do not match.'
                                    : 'Enter your name.',
                              );
                              return;
                            }
                            controller.register(
                              name.text,
                              email.text,
                              password.text,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text(
                              'Already have an account? ',
                              style: TextStyle(color: AppTheme.muted),
                            ),
                            TextButton(
                              onPressed: () => Get.offNamed(Routes.login),
                              child: const Text('Sign in'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
