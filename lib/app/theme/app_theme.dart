import 'package:flutter/material.dart';

/// Application color palette tokens.
abstract final class AppColors {
  static const Color primary = Color(0xFF0891B2);
  static const Color softCyan = Color(0xFFE6F6FA);
  static const Color deepNavy = Color(0xFF0F2530);
  static const Color coralRed = Color(0xFFE5484D);
}

/// Light and dark Material 3 themes for the application.
abstract final class AppTheme {
  static ThemeData get light {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    );
    final colorScheme = baseScheme.copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.softCyan,
      onPrimaryContainer: AppColors.deepNavy,
      surface: Colors.white,
      onSurface: AppColors.deepNavy,
      error: AppColors.coralRed,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.softCyan,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.deepNavy,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.deepNavy.withValues(alpha: 0.7),
        indicatorColor: AppColors.primary,
        dividerColor: AppColors.deepNavy.withValues(alpha: 0.12),
      ),
      cardTheme: const CardThemeData(
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  static ThemeData get dark {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    );
    final colorScheme = baseScheme.copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFF153646),
      onPrimaryContainer: AppColors.softCyan,
      surface: AppColors.deepNavy,
      onSurface: AppColors.softCyan,
      error: AppColors.coralRed,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.deepNavy,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.deepNavy,
        foregroundColor: AppColors.softCyan,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.softCyan.withValues(alpha: 0.7),
        indicatorColor: AppColors.primary,
        dividerColor: AppColors.softCyan.withValues(alpha: 0.14),
      ),
      cardTheme: const CardThemeData(
        color: Color(0xFF15313F),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }
}
