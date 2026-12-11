import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Persisted Light / Midnight Dark mode state for Neo-Bank Royal Aurora.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._preferences)
    : super(
        _preferences.themeModeCode == 'dark' ? ThemeMode.dark : ThemeMode.light,
      );

  final AppPreferences _preferences;

  bool get isDark => state == ThemeMode.dark;

  Future<void> toggle() async {
    final next = isDark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final normalized = mode == ThemeMode.dark
        ? ThemeMode.dark
        : ThemeMode.light;
    if (state == normalized) return;
    await _preferences.setThemeModeCode(
      normalized == ThemeMode.dark ? 'dark' : 'light',
    );
    emit(normalized);
  }
}
