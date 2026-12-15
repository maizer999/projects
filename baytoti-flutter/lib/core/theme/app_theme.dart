import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Builds the Material 3 ThemeData that pairs with [AppColors].
///
/// The Material 3 ColorScheme + ThemeExtension split keeps stock Material
/// widgets rendering correctly while giving our bespoke clay widgets the
/// extra warm tokens that don't exist in ColorScheme.
ThemeData buildAppTheme({required Brightness brightness}) {
  final isDark = brightness == Brightness.dark;
  final c = isDark ? AppColors.dark : AppColors.light;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.primary,
    onPrimary: Colors.white,
    primaryContainer: c.primarySoft,
    onPrimaryContainer: c.primaryDark,
    secondary: c.accent,
    onSecondary: Colors.white,
    secondaryContainer: c.accentSoft,
    onSecondaryContainer: c.textPrimary,
    tertiary: c.primaryDark,
    onTertiary: Colors.white,
    surface: c.surface,
    onSurface: c.textPrimary,
    surfaceContainerHighest: c.surfaceSoft,
    outline: c.borderStrong,
    outlineVariant: c.border,
    error: c.danger,
    onError: Colors.white,
    errorContainer: c.dangerSoft,
    onErrorContainer: c.danger,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: c.textPrimary,
    onInverseSurface: c.surface,
  );

  final textTheme = AppTypography.build(
    body: c.textPrimary,
    display: c.textPrimary,
  );

  final titleStyle = textTheme.titleLarge!.copyWith(color: c.primaryDark);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.canvas,
    canvasColor: c.surface,
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    extensions: <ThemeExtension<dynamic>>[c],
    splashFactory: InkRipple.splashFactory,

    appBarTheme: AppBarTheme(
      backgroundColor: c.canvas,
      foregroundColor: c.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      titleTextStyle: titleStyle,
      iconTheme: IconThemeData(color: c.textPrimary, size: 22),
    ),

    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.cardR),
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        minimumSize: const Size.fromHeight(AppSpacing.minTap),
        textStyle: textTheme.labelLarge,
        shape: const StadiumBorder(),
        elevation: 0,
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.primaryDark,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        minimumSize: const Size.fromHeight(AppSpacing.minTap),
        side: BorderSide(color: c.borderStrong, width: 1.5),
        shape: const StadiumBorder(),
        textStyle: textTheme.labelLarge,
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.primaryDark,
        textStyle: textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        minimumSize: const Size(AppSpacing.minTap, AppSpacing.minTap),
        shape: const StadiumBorder(),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surfaceSoft,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      border: OutlineInputBorder(
        borderRadius: AppRadius.inputR,
        borderSide: BorderSide(color: c.border, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.inputR,
        borderSide: BorderSide(color: c.border, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadius.inputR,
        borderSide: BorderSide(color: c.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: AppRadius.inputR,
        borderSide: BorderSide(color: c.danger, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: AppRadius.inputR,
        borderSide: BorderSide(color: c.danger, width: 2),
      ),
      labelStyle: textTheme.bodyMedium?.copyWith(color: c.textMuted),
      floatingLabelStyle:
          textTheme.bodyMedium?.copyWith(color: c.primaryDark),
      hintStyle: textTheme.bodyMedium?.copyWith(color: c.textMuted),
    ),

    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.primary,
      foregroundColor: Colors.white,
      elevation: 6,
      focusElevation: 8,
      hoverElevation: 8,
      shape: const CircleBorder(),
      extendedTextStyle: textTheme.labelLarge,
    ),

    chipTheme: ChipThemeData(
      backgroundColor: c.surfaceSoft,
      selectedColor: c.primary,
      side: BorderSide.none,
      labelStyle: textTheme.labelMedium?.copyWith(color: c.textPrimary),
      secondaryLabelStyle:
          textTheme.labelMedium?.copyWith(color: Colors.white),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      shape: const StadiumBorder(),
    ),

    dividerTheme: DividerThemeData(
      color: c.border,
      thickness: 1,
      space: 1,
    ),

    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTopR),
    ),

    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.textPrimary,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: c.surface),
      behavior: SnackBarBehavior.floating,
      shape: const StadiumBorder(),
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.cardR),
      titleTextStyle: titleStyle,
      contentTextStyle: textTheme.bodyMedium,
    ),

    listTileTheme: ListTileThemeData(
      iconColor: c.textSecondary,
      titleTextStyle: textTheme.bodyLarge?.copyWith(color: c.textPrimary),
      subtitleTextStyle: textTheme.bodyMedium?.copyWith(color: c.textSecondary),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xxs,
      ),
    ),
  );
}
