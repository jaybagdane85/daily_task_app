import 'package:flutter/material.dart';
import 'taskflow_logo.dart';
import '../../app/theme/app_theme.dart';

class AuthHeader extends StatelessWidget {
  final String title, subtitle;
  const AuthHeader({super.key, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext c) => Column(
    children: [
      const TaskFlowLogo(),
      const SizedBox(height: 16),
      const Text(
        'TaskFlow',
        style: TextStyle(
          fontSize: 23,
          fontWeight: FontWeight.w700,
          color: AppTheme.ink,
        ),
      ),
      const SizedBox(height: 24),
      Text(
        title,
        style: const TextStyle(
          fontSize: 27,
          fontWeight: FontWeight.w700,
          color: AppTheme.ink,
        ),
      ),
      const SizedBox(height: 7),
      Text(
        subtitle,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppTheme.muted),
      ),
    ],
  );
}
