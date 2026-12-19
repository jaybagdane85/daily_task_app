import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../data/models/user_model.dart';
import '../controllers/auth_controller.dart';
import '../../../shared/widgets/auth_header.dart';
import 'auth_form_helpers.dart';

class ForgotPasswordView extends GetView<AuthController> {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    final password = TextEditingController();
    final confirm = TextEditingController();
    final accountId = RxnString();
    final accountsFuture = controller.recoveryAccounts();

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
                      title: 'Reset password',
                      subtitle:
                          'Choose your local account and set a new password.',
                    ),
                    const SizedBox(height: 24),
                    FutureBuilder<List<UserModel>>(
                      future: accountsFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppTheme.primary,
                              ),
                            ),
                          );
                        }
                        final accounts = snapshot.data ?? const <UserModel>[];
                        if (accounts.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.only(bottom: 16),
                            child: Text(
                              'No local accounts are available to reset.',
                              style: TextStyle(color: AppTheme.muted),
                            ),
                          );
                        }
                        return Obx(
                          () => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: DropdownButtonFormField<String>(
                              value: accountId.value,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Select account',
                                prefixIcon: Icon(
                                  Icons.person_search_rounded,
                                  color: AppTheme.muted,
                                ),
                              ),
                              items: accounts
                                  .map(
                                    (user) => DropdownMenuItem(
                                      value: user.id,
                                      child: Text(
                                        '${user.fullName} · ${user.email ?? user.username}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) => accountId.value = value,
                            ),
                          ),
                        );
                      },
                    ),
                    AuthPasswordField(
                      controller: password,
                      label: 'New Password',
                    ),
                    AuthPasswordField(
                      controller: confirm,
                      label: 'Confirm Password',
                      confirm: true,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Text(
                        'Use 8+ characters with uppercase, lowercase, and a number.',
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: AppTheme.muted),
                      ),
                    ),
                    Obx(
                      () => authButton(
                        'Reset password',
                        controller.loading.value,
                        () {
                          final value = password.text;
                          final strong =
                              value.length >= 8 &&
                              RegExp(r'[a-z]').hasMatch(value) &&
                              RegExp(r'[A-Z]').hasMatch(value) &&
                              RegExp(r'[0-9]').hasMatch(value);
                          if (accountId.value == null) {
                            Get.snackbar(
                              'Choose an account',
                              'Select the local account to update.',
                            );
                          } else if (!strong) {
                            Get.snackbar(
                              'Password too weak',
                              'Use 8+ characters with uppercase, lowercase, and a number.',
                            );
                          } else if (value != confirm.text) {
                            Get.snackbar(
                              'Passwords do not match',
                              'Confirm the new password.',
                            );
                          } else {
                            controller.resetPassword(accountId.value!, value);
                          }
                        },
                      ),
                    ),
                    Center(
                      child: TextButton(
                        onPressed: () => Get.offNamed(Routes.login),
                        child: const Text('Back to sign in'),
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
