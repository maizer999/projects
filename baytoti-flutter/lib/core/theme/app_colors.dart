import 'package:flutter/material.dart';

/// Reactive color palette exposed via `Theme.of(context).extension<AppColors>()`.
///
/// Why a ThemeExtension: widgets that read these colors rebuild automatically
/// on light/dark switch, with no global mutable state leaking into tests.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.surface,
    required this.surfaceSoft,
    required this.surfaceSunken,
    required this.primary,
    required this.primaryDark,
    required this.primarySoft,
    required this.accent,
    required this.accentSoft,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.border,
    required this.borderStrong,
    required this.success,
    required this.warning,
    required this.danger,
    required this.dangerSoft,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceSoft;
  final Color surfaceSunken;

  final Color primary;
  final Color primaryDark;
  final Color primarySoft;

  final Color accent;
  final Color accentSoft;

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  final Color border;
  final Color borderStrong;

  final Color success;
  final Color warning;
  final Color danger;
  final Color dangerSoft;

  /// Warm claymorphism light palette. Cream canvas, teal primary, coral accent.
  static const AppColors light = AppColors(
    canvas: Color(0xFFFFF5E9),
    surface: Color(0xFFFFFFFF),
    surfaceSoft: Color(0xFFFFFBF3),
    surfaceSunken: Color(0xFFF3E8DA),
    primary: Color(0xFF0EA5A4),
    primaryDark: Color(0xFF0B7F7E),
    primarySoft: Color(0xFFDCF2F1),
    accent: Color(0xFFFF7A59),
    accentSoft: Color(0xFFFFE2D8),
    textPrimary: Color(0xFF1F2A2E),
    textSecondary: Color(0xFF5A6B70),
    textMuted: Color(0xFF8C9A9D),
    border: Color(0xFFF0E4D2),
    borderStrong: Color(0xFFE3D3BC),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF59E0B),
    danger: Color(0xFFEF4444),
    dangerSoft: Color(0xFFFDE2E2),
  );

  /// Dark variant — keeps the warm teal brand but swaps canvas to a deep
  /// slate so cream illustrations still read with contrast.
  static const AppColors dark = AppColors(
    canvas: Color(0xFF0E1420),
    surface: Color(0xFF17202E),
    surfaceSoft: Color(0xFF1B2638),
    surfaceSunken: Color(0xFF111826),
    primary: Color(0xFF2DD4BF),
    primaryDark: Color(0xFF14B8A6),
    primarySoft: Color(0xFF123B3A),
    accent: Color(0xFFFF8A6B),
    accentSoft: Color(0xFF3A2219),
    textPrimary: Color(0xFFEFF3F5),
    textSecondary: Color(0xFFB5C0C6),
    textMuted: Color(0xFF7A8992),
    border: Color(0xFF263042),
    borderStrong: Color(0xFF344258),
    success: Color(0xFF34D399),
    warning: Color(0xFFFBBF24),
    danger: Color(0xFFF87171),
    dangerSoft: Color(0xFF3B1E1E),
  );

  @override
  AppColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceSoft,
    Color? surfaceSunken,
    Color? primary,
    Color? primaryDark,
    Color? primarySoft,
    Color? accent,
    Color? accentSoft,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? border,
    Color? borderStrong,
    Color? success,
    Color? warning,
    Color? danger,
    Color? dangerSoft,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceSoft: surfaceSoft ?? this.surfaceSoft,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      primary: primary ?? this.primary,
      primaryDark: primaryDark ?? this.primaryDark,
      primarySoft: primarySoft ?? this.primarySoft,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSoft: Color.lerp(surfaceSoft, other.surfaceSoft, t)!,
      surfaceSunken: Color.lerp(surfaceSunken, other.surfaceSunken, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
    );
  }
}

/// Short accessor so widgets can just write `context.c.primary` etc.
extension AppColorsContext on BuildContext {
  AppColors get c =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}
