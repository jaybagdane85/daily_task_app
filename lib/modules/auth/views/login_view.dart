import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../controllers/auth_controller.dart';
import '../../../shared/widgets/auth_header.dart';
import 'auth_form_helpers.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});
  @override
  Widget build(BuildContext context) {
    final username = TextEditingController();
    final password = TextEditingController();
    return Scaffold(
      body: Container(
        decoration: authBackground,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: authCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AuthHeader(
                      title: 'Welcome back',
                      subtitle: 'Your next great day starts with a plan.',
                    ),
                    const SizedBox(height: 24),
                    authField(username, 'Name', Icons.person_outline_rounded),
                    AuthPasswordField(controller: password, label: 'Password'),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Obx(
                              () => Checkbox(
                                value: controller.remember.value,
                                onChanged: (v) =>
                                    controller.remember.value = v ?? false,
                              ),
                            ),
                            const Text('Remember me'),
                          ],
                        ),
                        TextButton(
                          onPressed: () => Get.toNamed(Routes.forgot),
                          child: const Text('Forgot password?'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Obx(
                      () => authButton(
                        'Sign in',
                        controller.loading.value,
                        () => controller.login(username.text, password.text),
                      ),
                    ),
                    Center(
                      child: TextButton(
                        onPressed: () => Get.toNamed(Routes.register),
                        child: const Text('Create a new account'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
