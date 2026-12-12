import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:finroute_collect/core/theme/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ThemeCubit 2-axis appearance persistence', () {
    test('defaults to Normal Light when preferences are empty', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = AppPreferences(await SharedPreferences.getInstance());
      final cubit = ThemeCubit(prefs);

      expect(cubit.state.themeMode, ThemeMode.light);
      expect(cubit.state.surfaceStyle, UiSurfaceStyle.normal);
      expect(cubit.isDark, isFalse);
      expect(cubit.isGlass, isFalse);

      await cubit.close();
    });

    test('persists Light/Dark and Normal/Glass independently', () async {
      SharedPreferences.setMockInitialValues({});
      final raw = await SharedPreferences.getInstance();
      final prefs = AppPreferences(raw);
      final cubit = ThemeCubit(prefs);

      await cubit.setSurfaceStyle(UiSurfaceStyle.glass);
      expect(cubit.isGlass, isTrue);
      expect(cubit.isDark, isFalse);
      expect(prefs.uiStyleCode, 'glass');
      expect(prefs.themeModeCode, 'light');

      await cubit.toggle();
      expect(cubit.isGlass, isTrue);
      expect(cubit.isDark, isTrue);
      expect(prefs.uiStyleCode, 'glass');
      expect(prefs.themeModeCode, 'dark');

      await cubit.close();

      // Reload a fresh cubit backed by the same preferences.
      final reloaded = ThemeCubit(AppPreferences(raw));
      expect(reloaded.state.themeMode, ThemeMode.dark);
      expect(reloaded.state.surfaceStyle, UiSurfaceStyle.glass);
      expect(reloaded.isDark, isTrue);
      expect(reloaded.isGlass, isTrue);

      await reloaded.toggleSurfaceStyle();
      expect(reloaded.isGlass, isFalse);
      expect(reloaded.isDark, isTrue);
      expect(prefs.uiStyleCode, 'normal');

      await reloaded.close();
    });
  });
}
