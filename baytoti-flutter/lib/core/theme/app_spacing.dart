import 'package:flutter/material.dart';

/// Spacing + radius + shadow tokens. One source of truth for all layouts.
///
/// Why const + static: they must be usable in `const` widget trees so cards,
/// padding and radii compile to flat values, which keeps rebuild cost low
/// across the 60fps-sensitive list screens.
class AppSpacing {
  const AppSpacing._();

  // 4-point grid.
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 40;
  static const double xxxl = 56;

  // Minimum tap target per the design tokens / WCAG.
  static const double minTap = 48;

  // Standard screen edge padding (directional so it flips for RTL).
  static const EdgeInsetsDirectional screenPadding =
      EdgeInsetsDirectional.symmetric(horizontal: md, vertical: md);

  static const EdgeInsetsDirectional screenPaddingLoose =
      EdgeInsetsDirectional.symmetric(horizontal: lg, vertical: lg);
}

class AppRadius {
  const AppRadius._();

  static const double input = 14;
  static const double chip = 999;
  static const double card = 20;
  static const double sheet = 28;
  static const double hero = 36;

  static const BorderRadius inputR = BorderRadius.all(Radius.circular(input));
  static const BorderRadius cardR = BorderRadius.all(Radius.circular(card));
  static const BorderRadius sheetTopR = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
}

/// Soft clay shadows. Stacked layers avoid a single harsh offset and give
/// the premium "elevated-but-warm" feel that defines the design language.
class AppShadows {
  const AppShadows._();

  static const List<BoxShadow> xs = [
    BoxShadow(
      color: Color(0x0F000000),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> sm = [
    BoxShadow(
      color: Color(0x12000000),
      blurRadius: 14,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x08000000),
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
  ];

  static const List<BoxShadow> md = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 28,
      offset: Offset(0, 12),
    ),
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> lg = [
    BoxShadow(
      color: Color(0x1F000000),
      blurRadius: 40,
      offset: Offset(0, 18),
    ),
    BoxShadow(
      color: Color(0x0F000000),
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
  ];

  /// Tinted primary shadow for prominent buttons / FABs.
  static List<BoxShadow> glow(Color color, {double opacity = 0.32}) => [
        BoxShadow(
          color: color.withValues(alpha: opacity),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];
}
