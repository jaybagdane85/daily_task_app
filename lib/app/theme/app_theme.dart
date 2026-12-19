import 'package:flutter/material.dart';

class AppTheme {
  static const primary = Color(0xff4F46E5);
  static const primaryDark = Color(0xff3730A3);
  static const blue = Color(0xff356DF5);
  static const purple = Color(0xff6554F0);
  static const navy = Color(0xff1A1C20);
  static const ink = Color(0xff111827);
  static const muted = Color(0xff6B7280);
  static const soft = Color(0xff9CA3AF);
  static const bg = Color(0xffF3F4F8);
  static const card = Colors.white;
  static const border = Color(0xffE5E7EB);
  static const lavender = Color(0xffEEF2FF);
  static const success = Color(0xff10B981);
  static const warning = Color(0xffF59E0B);
  static const danger = Color(0xffEF4444);
  static const info = Color(0xff0EA5E9);
  static const violet = Color(0xff8B5CF6);

  static const cardColors = [
    Color(0xff1E3A8A),
    Color(0xff4F46E5),
    Color(0xff7C3AED),
    Color(0xff0F766E),
    Color(0xffB45309),
    Color(0xffBE123C),
  ];

  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: const Color(0xff1A1C20).withValues(alpha: 0.06),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
        BoxShadow(
          color: const Color(0xff1A1C20).withValues(alpha: 0.03),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  static final light = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      surface: card,
    ),
    fontFamily: 'Inter',
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      foregroundColor: ink,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      hintStyle: const TextStyle(color: soft),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: primary, width: 1.4),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: lavender,
      side: const BorderSide(color: border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      labelStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: lavender,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? primary : muted,
        );
      }),
    ),
  );
}
