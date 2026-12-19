import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';

class TaskFlowLogo extends StatelessWidget {
  final double size;
  const TaskFlowLogo({super.key, this.size = 68});
  @override
  Widget build(BuildContext c) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [AppTheme.blue, AppTheme.purple]),
      borderRadius: BorderRadius.circular(size * .28),
      boxShadow: [
        BoxShadow(
          color: AppTheme.blue.withOpacity(.23),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Icon(Icons.checklist_rounded, color: Colors.white, size: size * .62),
  );
}
