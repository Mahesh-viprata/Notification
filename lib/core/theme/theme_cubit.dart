import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Independent visual surface style axis alongside Light / Dark mode.
enum UiSurfaceStyle { normal, glass }

/// Immutable 2-axis appearance state persisted across sessions.
@immutable
class AppAppearance {
  const AppAppearance({
    required this.themeMode,
    required this.surfaceStyle,
  });

  final ThemeMode themeMode;
  final UiSurfaceStyle surfaceStyle;

  bool get isDark => themeMode == ThemeMode.dark;
  bool get isGlass => surfaceStyle == UiSurfaceStyle.glass;

  AppAppearance copyWith({
    ThemeMode? themeMode,
    UiSurfaceStyle? surfaceStyle,
  }) {
    return AppAppearance(
      themeMode: themeMode ?? this.themeMode,
      surfaceStyle: surfaceStyle ?? this.surfaceStyle,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppAppearance &&
        other.themeMode == themeMode &&
        other.surfaceStyle == surfaceStyle;
  }

  @override
  int get hashCode => Object.hash(themeMode, surfaceStyle);
}

/// Persisted 2-axis appearance state controlling Light/Dark brightness and
/// Normal vs. iPhone Liquid Glass surface styling.
class ThemeCubit extends Cubit<AppAppearance> {
  ThemeCubit(this._preferences)
    : super(
        AppAppearance(
          themeMode: _preferences.themeModeCode == 'dark'
              ? ThemeMode.dark
              : ThemeMode.light,
          surfaceStyle: _preferences.uiStyleCode == 'glass'
              ? UiSurfaceStyle.glass
              : UiSurfaceStyle.normal,
        ),
      );

  final AppPreferences _preferences;

  ThemeMode get themeMode => state.themeMode;
  UiSurfaceStyle get surfaceStyle => state.surfaceStyle;
  bool get isDark => state.isDark;
  bool get isGlass => state.isGlass;

  Future<void> toggle() async {
    final next = isDark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final normalized = mode == ThemeMode.dark
        ? ThemeMode.dark
        : ThemeMode.light;
    if (state.themeMode == normalized) return;
    emit(state.copyWith(themeMode: normalized));
    await _preferences.setThemeModeCode(
      normalized == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  Future<void> toggleSurfaceStyle() async {
    final next = isGlass ? UiSurfaceStyle.normal : UiSurfaceStyle.glass;
    await setSurfaceStyle(next);
  }

  Future<void> setSurfaceStyle(UiSurfaceStyle style) async {
    if (state.surfaceStyle == style) return;
    emit(state.copyWith(surfaceStyle: style));
    await _preferences.setUiStyleCode(
      style == UiSurfaceStyle.glass ? 'glass' : 'normal',
    );
  }
}
