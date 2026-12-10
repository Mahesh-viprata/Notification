import 'dart:async';

import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Holds and persists the operator's active UI language (`en` or `te`).
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._prefs) : super(_initialLocale(_prefs));

  final AppPreferences _prefs;

  static const Locale english = Locale('en');
  static const Locale telugu = Locale('te');

  static Locale _initialLocale(AppPreferences prefs) {
    return prefs.languageCode == 'te' ? telugu : english;
  }

  Future<void> setLocale(Locale locale) async {
    final normalized = locale.languageCode == 'te' ? telugu : english;
    if (normalized == state) return;
    emit(normalized);
    await _prefs.setLanguageCode(normalized.languageCode);
  }

  Future<void> toggleLanguage() {
    return setLocale(state.languageCode == 'te' ? english : telugu);
  }
}
