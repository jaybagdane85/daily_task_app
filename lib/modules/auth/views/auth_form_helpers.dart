import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';

Widget authField(
  TextEditingController controller,
  String label,
  IconData icon, {
  TextInputType? keyboardType,
}) => Padding(
  padding: const EdgeInsets.only(bottom: 14),
  child: TextField(
    controller: controller,
    keyboardType: keyboardType,
    textInputAction: TextInputAction.next,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppTheme.muted, size: 20),
    ),
  ),
);

class AuthPasswordField extends StatefulWidget {
  const AuthPasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.confirm = false,
  });

  final TextEditingController controller;
  final String label;
  final bool confirm;

  @override
  State<AuthPasswordField> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends State<AuthPasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextField(
      controller: widget.controller,
      obscureText: _hidden,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: Icon(
          widget.confirm
              ? Icons.lock_reset_rounded
              : Icons.lock_outline_rounded,
          color: AppTheme.muted,
          size: 20,
        ),
        suffixIcon: IconButton(
          tooltip: _hidden ? 'Show password' : 'Hide password',
          onPressed: () => setState(() => _hidden = !_hidden),
          icon: Icon(
            _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            color: AppTheme.muted,
            size: 20,
          ),
        ),
      ),
    ),
  );
}

Widget authButton(String title, bool busy, VoidCallback onPressed) => SizedBox(
  height: 54,
  child: FilledButton(
    onPressed: busy ? null : onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: AppTheme.primary,
      disabledBackgroundColor: AppTheme.primary.withValues(alpha: 0.55),
      foregroundColor: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    child: busy
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
        : Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
  ),
);

Widget authCard({required Widget child, double maxWidth = 440}) =>
    ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Card(
        elevation: 0,
        color: Colors.white,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: const BorderSide(color: AppTheme.border),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: AppTheme.softShadow,
          ),
          padding: const EdgeInsets.all(24),
          child: child,
        ),
      ),
    );

const authBackground = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xffEEF2FF), AppTheme.bg, Color(0xffF8FAFF)],
  ),
);
