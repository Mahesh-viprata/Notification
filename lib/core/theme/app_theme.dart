import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Centralized Material 3 Light/Dark × Normal/Liquid Glass themes for FinRoute.
abstract final class AppTheme {
  static final Map<(String, bool, bool), ThemeData> _cache = {};

  static ThemeData light(Locale locale, {bool glass = false}) =>
      _cache.putIfAbsent(
        (locale.languageCode, false, glass),
        () => _build(locale: locale, dark: false, glass: glass),
      );

  static ThemeData dark(Locale locale, {bool glass = false}) =>
      _cache.putIfAbsent(
        (locale.languageCode, true, glass),
        () => _build(locale: locale, dark: true, glass: glass),
      );

  static ThemeData _build({
    required Locale locale,
    required bool dark,
    required bool glass,
  }) {
    final palette = switch ((dark, glass)) {
      (false, false) => AppPalette.light,
      (true, false) => AppPalette.dark,
      (false, true) => AppPalette.glassLight,
      (true, true) => AppPalette.glassDark,
    };
    final textTheme = AppTypography.textTheme(locale, dark: dark);
    final brightness = dark ? Brightness.dark : Brightness.light;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: brightness,
      primary: palette.accent,
      onPrimary: Colors.white,
      primaryContainer: palette.accentSoft,
      onPrimaryContainer: palette.accentDark,
      secondary: palette.violet,
      onSecondary: Colors.white,
      secondaryContainer: palette.villageTint,
      onSecondaryContainer: palette.villageText,
      error: palette.danger,
      onError: Colors.white,
      errorContainer: palette.dangerSoft,
      onErrorContainer: palette.dangerDark,
      surface: palette.surface,
      onSurface: palette.ink,
      onSurfaceVariant: palette.slate,
      outline: palette.ruleStrong,
      outlineVariant: palette.rule,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      extensions: [palette],
      scaffoldBackgroundColor: palette.canvas,
      canvasColor: palette.surface,
      fontFamily: AppTypography.primaryFamily(locale),
      fontFamilyFallback: AppTypography.fallbackFamilies(locale),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: glass ? palette.glassAppBar : palette.surface,
        foregroundColor: palette.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 56,
        titleSpacing: AppSpacing.lg,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
          systemNavigationBarColor: palette.canvas,
          systemNavigationBarIconBrightness: dark
              ? Brightness.light
              : Brightness.dark,
        ),
        shape: Border(
          bottom: BorderSide(color: glass ? palette.glassBorder : palette.rule),
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.card,
          side: BorderSide(color: palette.rule),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.card,
          side: BorderSide(color: palette.rule),
        ),
        textStyle: textTheme.bodyMedium,
      ),
      dividerTheme: DividerThemeData(
        color: palette.rule,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surfaceInput,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: palette.slateMuted),
        labelStyle: textTheme.labelMedium?.copyWith(
          color: palette.inkSecondary,
        ),
        errorStyle: textTheme.bodySmall?.copyWith(
          color: palette.danger,
          fontSize: 11.5,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: palette.ruleStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: palette.ruleStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: palette.accent, width: 1.7),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: palette.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: palette.danger, width: 1.7),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        side: BorderSide(color: palette.ruleStrong, width: 1.4),
        fillColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? palette.accent
              : Colors.transparent;
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, AppSpacing.minTouchTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.button),
          textStyle: textTheme.labelLarge,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.ink,
          backgroundColor: palette.surface,
          minimumSize: const Size(64, AppSpacing.minTouchTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 12,
          ),
          side: BorderSide(color: palette.ruleStrong),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.button),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.accent,
          minimumSize: const Size(44, 40),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm + 2,
            vertical: AppSpacing.xs + 2,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.button),
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.surfaceInput,
        selectedColor: palette.accentSoft,
        side: BorderSide(color: palette.rule),
        labelStyle: textTheme.labelSmall?.copyWith(color: palette.inkSecondary),
        secondaryLabelStyle: textTheme.labelSmall?.copyWith(
          color: palette.accent,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.badge),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.sheetSurface,
        modalBarrierColor: dark
            ? const Color(0xAD02040A)
            : const Color(0x660B1120),
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.bottomSheet),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.sheetSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.dialog,
          side: BorderSide(color: glass ? palette.glassBorder : palette.rule),
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: palette.inkSecondary,
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: palette.sheetSurface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: AppColors.vaultDark,
        headerForegroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.dialog,
          side: BorderSide(color: glass ? palette.glassBorder : palette.rule),
        ),
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          if (states.contains(WidgetState.disabled)) return palette.slateMuted;
          return palette.ink;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return palette.accent;
          return Colors.transparent;
        }),
        todayBorder: BorderSide(color: palette.accent, width: 1.4),
        todayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return palette.accent;
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: dark ? const Color(0xFF17233B) : AppColors.vaultDark,
        elevation: 8,
        contentTextStyle: textTheme.bodySmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: AppColors.vaultEmerald,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.button),
      ),
    );
  }
}
