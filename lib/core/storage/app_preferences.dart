import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Non-sensitive UI preferences stored in [SharedPreferences].
///
/// Auth tokens, JWTs, and tenant keys MUST NEVER be stored here.
class AppPreferences {
  AppPreferences(this._prefs);

  final SharedPreferences _prefs;

  static const String _keyLanguage = 'finroute_preferred_language';
  static const String _keyThemeMode = 'finroute_theme_mode';
  static const String _keyUiStyle = 'finroute_ui_style';
  static const String _keyPrivacyMode = 'finroute_privacy_mode';
  static const String _keyAppLockEnabled = 'finroute_app_lock_enabled';
  static const String _keyUpiIdPrefix = 'finroute_upi_id_';
  static const String _keyTermsAccepted = 'finroute_terms_accepted';
  static const String _keyLenderProfilePrefix = 'finroute_lender_profile_';
  static const String _keyPeriodSnoozePrefix = 'finroute_period_snooze_';
  static const String _keyPlanBannerDismissPrefix = 'finroute_plan_dismiss_';
  static const String _keyTourPrefix = 'finroute_tour_';

  String get languageCode {
    final saved = _prefs.getString(_keyLanguage);
    return saved == 'te' ? 'te' : 'en';
  }

  Future<void> setLanguageCode(String code) async {
    if (code != 'en' && code != 'te') return;
    await _prefs.setString(_keyLanguage, code);
  }

  String get themeModeCode {
    final saved = _prefs.getString(_keyThemeMode);
    return saved == 'dark' ? 'dark' : 'light';
  }

  Future<void> setThemeModeCode(String code) async {
    if (code != 'light' && code != 'dark') return;
    await _prefs.setString(_keyThemeMode, code);
  }

  String get uiStyleCode {
    final saved = _prefs.getString(_keyUiStyle);
    return saved == 'glass' ? 'glass' : 'normal';
  }

  Future<void> setUiStyleCode(String code) async {
    if (code != 'normal' && code != 'glass') return;
    await _prefs.setString(_keyUiStyle, code);
  }

  bool get privacyMode => _prefs.getBool(_keyPrivacyMode) ?? false;

  Future<void> setPrivacyMode({required bool enabled}) async {
    await _prefs.setBool(_keyPrivacyMode, enabled);
  }

  bool get appLockEnabled => _prefs.getBool(_keyAppLockEnabled) ?? false;

  Future<void> setAppLockEnabled({required bool enabled}) async {
    await _prefs.setBool(_keyAppLockEnabled, enabled);
  }

  String getOperatorUpiId(String email) {
    final key = '$_keyUpiIdPrefix${email.trim().toLowerCase()}';
    return _prefs.getString(key) ?? '';
  }

  Future<void> setOperatorUpiId(String email, String upiId) async {
    final key = '$_keyUpiIdPrefix${email.trim().toLowerCase()}';
    await _prefs.setString(key, upiId.trim());
  }

  bool get termsAccepted => _prefs.getBool(_keyTermsAccepted) ?? false;

  Future<void> setTermsAccepted({required bool accepted}) async {
    await _prefs.setBool(_keyTermsAccepted, accepted);
  }

  int getPeriodSnoozeUntilMs(String email) {
    final key = '$_keyPeriodSnoozePrefix${email.trim().toLowerCase()}';
    return _prefs.getInt(key) ?? 0;
  }

  Future<void> setPeriodSnoozeUntilMs(String email, int epochMs) async {
    final key = '$_keyPeriodSnoozePrefix${email.trim().toLowerCase()}';
    await _prefs.setInt(key, epochMs);
  }

  String getPlanBannerDismissedDate(String email) {
    final key = '$_keyPlanBannerDismissPrefix${email.trim().toLowerCase()}';
    return _prefs.getString(key) ?? '';
  }

  Future<void> setPlanBannerDismissedDate(String email, String isoDate) async {
    final key = '$_keyPlanBannerDismissPrefix${email.trim().toLowerCase()}';
    await _prefs.setString(key, isoDate);
  }

  Map<String, dynamic>? readLenderProfileCache(String email) {
    final key = '$_keyLenderProfilePrefix${email.trim().toLowerCase()}';
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> writeLenderProfileCache(
    String email,
    Map<String, dynamic> profile,
  ) async {
    final key = '$_keyLenderProfilePrefix${email.trim().toLowerCase()}';
    await _prefs.setString(key, jsonEncode(profile));
  }

  ({bool welcomed, List<String> doneChapters}) readTourProgress(String email) {
    final key = '$_keyTourPrefix${email.trim().toLowerCase()}';
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      return (welcomed: false, doneChapters: const []);
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return (welcomed: false, doneChapters: const []);
      }
      final welcomed = decoded['welcomed'] == true;
      final doneRaw = decoded['done'];
      final done = doneRaw is List
          ? doneRaw.whereType<String>().toList(growable: false)
          : const <String>[];
      return (welcomed: welcomed, doneChapters: done);
    } on FormatException {
      return (welcomed: false, doneChapters: const []);
    }
  }

  Future<void> writeTourProgress(
    String email, {
    required bool welcomed,
    required List<String> doneChapters,
  }) async {
    final key = '$_keyTourPrefix${email.trim().toLowerCase()}';
    await _prefs.setString(
      key,
      jsonEncode({
        'welcomed': welcomed,
        'done': doneChapters.toSet().toList(),
      }),
    );
  }
}
