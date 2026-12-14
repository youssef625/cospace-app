import 'package:flutter/material.dart';
import 'package:cospace_vendor/core/constants/app_colors.dart';

/// Defines Light & Dark [ThemeData] for the entire Vendor App.
abstract final class AppTheme {
  // ── Light Theme ──
  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamilyFallback: const ['NotoSansArabic'],
        colorScheme: const ColorScheme.light(
          primary: AppColors.lightPrimary,
          onPrimary: AppColors.lightOnPrimary,
          surface: AppColors.lightSurface,
          onSurface: AppColors.lightOnSurface,
          outline: AppColors.lightOutline,
          surfaceContainerHighest: AppColors.lightSurfaceContainerHighest,
          error: AppColors.lightError,
        ),
        scaffoldBackgroundColor: AppColors.lightBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.lightSurface,
          foregroundColor: AppColors.lightOnSurface,
          elevation: 0,
          centerTitle: true,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppColors.lightSurface,
          indicatorColor: AppColors.lightPrimary.withValues(alpha: 0.15),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.lightPrimary,
              );
            }
            return const TextStyle(color: AppColors.lightOnSurface);
          }),
        ),
      );

  // ── Dark Theme ──
  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamilyFallback: const ['NotoSansArabic'],
        colorScheme: const ColorScheme.dark(
          primary: AppColors.darkPrimary,
          onPrimary: AppColors.darkOnPrimary,
          surface: AppColors.darkSurface,
          onSurface: AppColors.darkOnSurface,
          outline: AppColors.darkOutline,
          surfaceContainerHighest: AppColors.darkSurfaceContainerHighest,
          error: AppColors.darkError,
        ),
        scaffoldBackgroundColor: AppColors.darkBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.darkSurface,
          foregroundColor: AppColors.darkOnSurface,
          elevation: 0,
          centerTitle: true,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppColors.darkSurface,
          indicatorColor: AppColors.darkPrimary.withValues(alpha: 0.2),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.darkPrimary,
              );
            }
            return const TextStyle(color: AppColors.darkOnSurface);
          }),
        ),
      );
}
