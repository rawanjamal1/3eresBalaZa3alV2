import 'package:flutter/material.dart';
import 'colors.dart';

class AppTheme {
  static final ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'Alexandria',
    scaffoldBackgroundColor: AppColors.background,

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.bronze,
      elevation: 0,
    ),

    colorScheme: const ColorScheme.light(
      primary: AppColors.gold,
      secondary: AppColors.turquoise,
      surface: AppColors.surface,
      error: AppColors.danger,
      onPrimary: AppColors.ivory,
      onSurface: AppColors.ivory,
      outlineVariant: AppColors.border,
    ),
  );

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: 'Alexandria',
    scaffoldBackgroundColor: const Color(0xFF211E2C),

    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF343048),
      foregroundColor: Color(0xFFFF795C),
      elevation: 0,
    ),

    colorScheme: const ColorScheme.dark(
      primary: Color(0xFFFF795C),
      secondary: Color(0xFF79C6A3),
      surface: Color(0xFF343048),
      error: Color(0xFFFF737D),
      onPrimary: Color(0xFF343048),
      onSurface: Color(0xFFFFF5E9),
      outlineVariant: Color(0xFF514354),
    ),
  );
}
