import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// IBM Plex Sans Arabic as the primary face with Tajawal as a fallback.
///
/// Why both: IBM Plex Sans Arabic is the brand voice but has lighter latin
/// fallback coverage, so Tajawal fills Arabic-adjacent latin numerals and
/// English words with a close-weight match instead of a jarring system
/// serif. Avoid negative letterSpacing — it breaks Arabic cursive joining.
class AppTypography {
  const AppTypography._();

  static TextTheme build({required Color body, required Color display}) {
    final base = GoogleFonts.ibmPlexSansArabicTextTheme();
    final fallback = GoogleFonts.tajawal().fontFamily;

    TextStyle? w(TextStyle? s, {FontWeight? weight, double? size, double? h}) {
      return s?.copyWith(
        fontWeight: weight,
        fontSize: size,
        height: h,
        fontFamilyFallback: [?fallback],
      );
    }

    return base
        .copyWith(
          displayLarge: w(base.displayLarge,
              weight: FontWeight.w800, size: 32, h: 1.2),
          displayMedium: w(base.displayMedium,
              weight: FontWeight.w700, size: 28, h: 1.25),
          headlineLarge: w(base.headlineLarge,
              weight: FontWeight.w700, size: 24, h: 1.3),
          headlineMedium: w(base.headlineMedium,
              weight: FontWeight.w700, size: 20, h: 1.35),
          headlineSmall: w(base.headlineSmall,
              weight: FontWeight.w700, size: 18, h: 1.4),
          titleLarge: w(base.titleLarge,
              weight: FontWeight.w700, size: 18, h: 1.4),
          titleMedium: w(base.titleMedium,
              weight: FontWeight.w600, size: 16, h: 1.4),
          titleSmall: w(base.titleSmall,
              weight: FontWeight.w600, size: 14, h: 1.4),
          bodyLarge:
              w(base.bodyLarge, weight: FontWeight.w500, size: 16, h: 1.55),
          bodyMedium:
              w(base.bodyMedium, weight: FontWeight.w500, size: 14.5, h: 1.6),
          bodySmall:
              w(base.bodySmall, weight: FontWeight.w500, size: 13, h: 1.6),
          labelLarge:
              w(base.labelLarge, weight: FontWeight.w700, size: 15, h: 1.4),
          labelMedium:
              w(base.labelMedium, weight: FontWeight.w600, size: 13, h: 1.4),
          labelSmall:
              w(base.labelSmall, weight: FontWeight.w600, size: 12, h: 1.4),
        )
        .apply(bodyColor: body, displayColor: display);
  }
}
