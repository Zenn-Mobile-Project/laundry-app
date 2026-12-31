import 'package:flutter/material.dart';

/// Colours sampled from the Step/*.jpg mockups (deep teal primary).
class AppColors {
  static const primary = Color(0xFF116B6B);
  static const primaryDark = Color(0xFF0B4F4F);
  static const background = Colors.white;
  static const textDark = Color(0xFF1A2E2E);
  static const textGrey = Color(0xFF6B7A7A);
}

class AppTheme {
  static ThemeData get light => ThemeData(
        fontFamily: 'Roboto',
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.textDark,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
          ),
        ),
      );
}
