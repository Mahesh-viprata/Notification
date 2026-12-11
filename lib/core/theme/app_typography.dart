import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Refined mobile fintech typography scale built on offline-bundled Inter (EN)
/// and Noto Sans Telugu (TE), adapting automatically across Light and Dark modes.
abstract final class AppTypography {
  static const String englishFont = 'Inter';
  static const String teluguFont = 'NotoSansTelugu';

  static String primaryFamily(Locale locale) =>
      locale.languageCode == 'te' ? teluguFont : englishFont;

  static List<String> fallbackFamilies(Locale locale) =>
      locale.languageCode == 'te' ? const [englishFont] : const [teluguFont];

  static TextTheme textTheme(Locale locale, {bool dark = false}) {
    final isTelugu = locale.languageCode == 'te';
    final family = primaryFamily(locale);
    final fallback = fallbackFamilies(locale);
    final bodyHeight = isTelugu ? 1.42 : 1.38;
    final headingHeight = isTelugu ? 1.28 : 1.20;
    final palette = dark ? AppPalette.dark : AppPalette.light;

    TextStyle base({
      required double size,
      required FontWeight weight,
      required double height,
      Color? color,
      double? letterSpacing,
      bool tabular = false,
    }) {
      return TextStyle(
        fontFamily: family,
        fontFamilyFallback: fallback,
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: color ?? palette.ink,
        letterSpacing: isTelugu ? 0 : letterSpacing,
        fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
      );
    }

    return TextTheme(
      displaySmall: base(
        size: 26,
        weight: FontWeight.w700,
        height: headingHeight,
        letterSpacing: -0.5,
        tabular: true,
      ),
      headlineMedium: base(
        size: isTelugu ? 20 : 21,
        weight: FontWeight.w700,
        height: headingHeight,
        letterSpacing: -0.35,
      ),
      headlineSmall: base(
        size: isTelugu ? 17 : 18,
        weight: FontWeight.w700,
        height: headingHeight,
        letterSpacing: -0.2,
      ),
      titleLarge: base(
        size: isTelugu ? 16 : 17,
        weight: FontWeight.w700,
        height: headingHeight,
        letterSpacing: -0.15,
      ),
      titleMedium: base(
        size: 15,
        weight: FontWeight.w600,
        height: bodyHeight,
      ),
      titleSmall: base(
        size: 13.5,
        weight: FontWeight.w600,
        height: bodyHeight,
      ),
      bodyLarge: base(
        size: 15,
        weight: FontWeight.w400,
        height: bodyHeight,
      ),
      bodyMedium: base(
        size: 13.5,
        weight: FontWeight.w400,
        height: bodyHeight,
      ),
      bodySmall: base(
        size: 12,
        weight: FontWeight.w400,
        height: bodyHeight,
        color: palette.slate,
      ),
      labelLarge: base(
        size: 14,
        weight: FontWeight.w600,
        height: 1.2,
      ),
      labelMedium: base(
        size: 12,
        weight: FontWeight.w600,
        height: 1.3,
        color: palette.slate,
      ),
      labelSmall: base(
        size: 11,
        weight: FontWeight.w600,
        height: 1.25,
        color: palette.slate,
      ),
    );
  }

  /// Tabular numeral style for rupee figures and balances.
  static TextStyle amount(
    BuildContext context, {
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
  }) {
    final locale = Localizations.maybeLocaleOf(context) ?? const Locale('en');
    return TextStyle(
      fontFamily: englishFont,
      fontFamilyFallback: fallbackFamilies(locale),
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: 1.15,
      color: color ?? context.palette.ink,
      letterSpacing: -0.3,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
