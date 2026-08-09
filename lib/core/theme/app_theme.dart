// The app ships dark-only, matching the web app (`:root, :root.dark` is the
// default there and `.light` is never toggled on in production).

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  const AppTheme._();

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.backgroundCanvas,
      canvasColor: AppColors.backgroundCanvas,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.actionPrimaryDefault,
        onPrimary: AppColors.textOnBrand,
        secondary: AppColors.actionAccentDefault,
        onSecondary: AppColors.textOnAccent,
        surface: AppColors.backgroundSurface,
        onSurface: AppColors.textPrimary,
        error: AppColors.feedbackErrorBgBold,
        onError: AppColors.feedbackErrorOnBold,
        outline: AppColors.borderDefault,
      ),
      textTheme: TextTheme(
        displayLarge: AppTypography.display2xl,
        displayMedium: AppTypography.displayXl,
        displaySmall: AppTypography.displayLg,
        headlineLarge: AppTypography.headingH1,
        headlineMedium: AppTypography.headingH2,
        headlineSmall: AppTypography.headingH3,
        titleLarge: AppTypography.headingH4,
        titleMedium: AppTypography.headingH5,
        titleSmall: AppTypography.headingH6,
        bodyLarge: AppTypography.bodyLg,
        bodyMedium: AppTypography.bodyMd,
        bodySmall: AppTypography.bodySm,
        labelLarge: AppTypography.labelLg,
        labelMedium: AppTypography.labelMd,
        labelSmall: AppTypography.labelSm,
      ).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.backgroundSurfaceRaised,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: AppColors.backgroundSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brXxl,
          side: const BorderSide(color: AppColors.borderDefault),
        ),
      ),
      splashFactory: InkRipple.splashFactory,
    );
  }
}
