import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_spacing.dart';

abstract final class AppTheme {
  static final light = _build();

  static ThemeData _build() {
    const colors = ColorScheme.light(
      primary: AppColors.brand,
      secondary: AppColors.brandDark,
      primaryContainer: AppColors.accentSurface,
      secondaryContainer: AppColors.accentSurface,
      surface: AppColors.surface,
      surfaceContainerLowest: AppColors.surface,
      surfaceContainerLow: AppColors.subtle,
      surfaceContainer: AppColors.subtle,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outlineVariant: AppColors.border,
      error: AppColors.error,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      fontFamily: 'Inter',
      fontFamilyFallback: const ['NotoSansDevanagari'],
    );
    TextStyle type(
      double size,
      FontWeight weight, {
      Color color = AppColors.textPrimary,
    }) => TextStyle(
      fontFamily: 'Inter',
      fontFamilyFallback: const ['NotoSansDevanagari'],
      fontSize: size,
      fontWeight: weight,
      height: 1.35,
      color: color,
      letterSpacing: 0,
    );
    final text = base.textTheme.copyWith(
      displayLarge: type(24, FontWeight.w700),
      headlineLarge: type(24, FontWeight.w700),
      headlineMedium: type(24, FontWeight.w600),
      headlineSmall: type(22, FontWeight.w600),
      titleLarge: type(18, FontWeight.w600),
      titleMedium: type(16, FontWeight.w600),
      titleSmall: type(14, FontWeight.w600),
      bodyLarge: type(14, FontWeight.w400),
      bodyMedium: type(14, FontWeight.w400),
      bodySmall: type(13, FontWeight.w400, color: AppColors.textSecondary),
      labelLarge: type(14, FontWeight.w600),
      labelMedium: type(13, FontWeight.w500),
      labelSmall: type(12, FontWeight.w500, color: AppColors.textSecondary),
    );
    final radius = BorderRadius.circular(AppRadius.md);
    final shape = RoundedRectangleBorder(borderRadius: radius);
    final border = OutlineInputBorder(
      borderRadius: radius,
      borderSide: const BorderSide(color: AppColors.border),
    );
    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: AppColors.background,
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        space: 1,
        thickness: 1,
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.headlineSmall,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: shape.copyWith(side: const BorderSide(color: AppColors.border)),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: AppColors.brand,
        titleTextStyle: text.titleSmall,
        subtitleTextStyle: text.bodySmall,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xxs,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(0, 48),
          backgroundColor: AppColors.brand,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: shape,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          foregroundColor: AppColors.brand,
          side: const BorderSide(color: AppColors.border),
          shape: shape,
          textStyle: text.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: shape,
          textStyle: text.labelLarge,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 0,
        selectedItemColor: AppColors.brand,
        unselectedItemColor: AppColors.textSecondary,
        selectedLabelStyle: text.labelSmall!.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: text.labelSmall,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.subtle,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.brand, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }
}
