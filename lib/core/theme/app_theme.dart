import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static final _controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
  );

  static final light = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      primary: AppColors.accent,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondaryOnBackground,
      error: AppColors.negative,
    ),
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: AppTypography.fontFamily,
    textTheme: AppTypography.light,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: AppSpacing.md,
      centerTitle: false,
      toolbarHeight: 54,
      titleTextStyle: TextStyle(
        color: AppColors.textPrimary,
        fontFamily: AppTypography.fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -.4,
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.divider,
      thickness: 1,
      space: 1,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        textStyle: AppTypography.quoteSymbol,
        disabledBackgroundColor: AppColors.disabledFill,
        disabledForegroundColor: AppColors.textPrimary,
        minimumSize: const Size(0, AppSpacing.tapTarget),
        shape: _controlShape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, AppSpacing.tapTarget),
        shape: _controlShape,
        side: const BorderSide(color: AppColors.accent),
        foregroundColor: AppColors.accent,
        textStyle: AppTypography.quoteSymbol,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.inputBorder),
        borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
      ),
      errorMaxLines: 2,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 12,
      ),
      filled: true,
      fillColor: AppColors.surface,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: Colors.transparent,
      height: AppSpacing.navigationHeight,
      labelPadding: const EdgeInsets.only(top: 3),
      elevation: 0,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 22,
          color: states.contains(WidgetState.selected)
              ? AppColors.accent
              : AppColors.textSecondary,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => AppTypography.navigation.copyWith(
          fontFamily: AppTypography.fontFamily,
          letterSpacing: 0,
          color: states.contains(WidgetState.selected)
              ? AppColors.accent
              : AppColors.textSecondary,
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      elevation: 0,
      backgroundColor: AppColors.surface,
      shape: _controlShape,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      modalElevation: 0,
      modalBarrierColor: AppColors.modalScrim,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.sheetRadius),
        ),
      ),
    ),
  );
}
