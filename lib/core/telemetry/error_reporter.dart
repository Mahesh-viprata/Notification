import 'dart:async';
import 'dart:convert';

import 'package:finroute_collect/core/config/app_env.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Sanitizes and posts uncaught client errors to Master `POST /functions/v1/report-error`.
///
/// Mirrors the web app's privacy scrubber and rate limits:
/// - Strips Bearer tokens, `sb_*` keys, JWTs, unrelated emails, 6+ digit phone
///   numbers, and Telugu script runs (so borrower names/phones never leave the device).
/// - Rate-limits to max 5 reports per minute and deduplicates identical messages
///   for 10 minutes.
class ErrorReporter {
  ErrorReporter({
    http.Client? httpClient,
    DateTime Function()? clock,
    String Function()? currentEmailProvider,
    String Function()? deviceLabelProvider,
  }) : _httpClient = httpClient ?? http.Client(),
       _clock = clock ?? DateTime.now,
       _currentEmailProvider = currentEmailProvider ?? (() => ''),
       _deviceLabelProvider = deviceLabelProvider ?? (() => 'Flutter Mobile');

  final http.Client _httpClient;
  final DateTime Function() _clock;
  final String Function() _currentEmailProvider;
  final String Function() _deviceLabelProvider;

  final Map<String, DateTime> _recentByMessage = {};
  final List<DateTime> _sentTimestamps = [];

  static final RegExp _bearerRegex = RegExp(
    r'\b(Bearer\s+)[A-Za-z0-9._-]+',
    caseSensitive: false,
  );
  static final RegExp _supabaseKeyRegex = RegExp(
    r'\bsb_(?:secret|publishable)_[A-Za-z0-9_-]+',
  );
  static final RegExp _jwtRegex = RegExp(
    r'\beyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+',
  );
  static final RegExp _emailRegex = RegExp(
    r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}',
  );
  static final RegExp _longNumberRegex = RegExp(r'\+?\d[\d\s-]{4,}\d');
  static final RegExp _teluguRegex = RegExp(
    '[\u0C00-\u0C7F]+(?:\\s+[\u0C00-\u0C7F]+)*',
  );

  /// Strips secrets and borrower PII from error messages and stack traces.
  static String sanitize(
    String raw, {
    String operatorEmail = '',
    int maxLength = 2000,
  }) {
    var out = raw
        .replaceAllMapped(_bearerRegex, (m) => '${m.group(1)}[secret]')
        .replaceAll(_supabaseKeyRegex, '[secret]')
        .replaceAll(_jwtRegex, '[secret]');

    final lowerOperator = operatorEmail.trim().toLowerCase();
    out = out.replaceAllMapped(_emailRegex, (m) {
      final matched = m.group(0)!;
      return matched.toLowerCase() == lowerOperator ? matched : '[email]';
    });

    out = out.replaceAllMapped(_longNumberRegex, (m) {
      final matched = m.group(0)!;
      final digitCount = matched.replaceAll(RegExp(r'\D'), '').length;
      return digitCount >= 6 ? '[number]' : matched;
    });

    out = out.replaceAll(_teluguRegex, '[text]');

    if (out.length > maxLength) {
      return '${out.substring(0, maxLength)}…';
    }
    return out;
  }

  /// Checks whether [message] is permitted under the 5/min & 10-min dedupe cap.
  @visibleForTesting
  bool allowReport(String message) {
    final now = _clock();
    _sentTimestamps.removeWhere(
      (t) => now.difference(t) >= const Duration(minutes: 1),
    );
    if (_sentTimestamps.length >= 5) return false;

    final previous = _recentByMessage[message];
    if (previous != null &&
        now.difference(previous) < const Duration(minutes: 10)) {
      return false;
    }

    _recentByMessage[message] = now;
    _sentTimestamps.add(now);
    return true;
  }

  /// Reports an error asynchronously without ever throwing to the caller.
  Future<void> report({
    required String kind,
    required Object error,
    StackTrace? stackTrace,
    String page = '',
  }) async {
    if (!AppEnv.isMasterConfigured) return;

    final operatorEmail = _currentEmailProvider().trim().toLowerCase();
    final sanitizedMessage = sanitize(
      error.toString(),
      operatorEmail: operatorEmail,
      maxLength: 500,
    );
    if (!allowReport(sanitizedMessage)) return;

    final sanitizedDetail = sanitize(
      stackTrace?.toString() ?? '',
      operatorEmail: operatorEmail,
      maxLength: 4000,
    );

    final uri = Uri.parse(
      '${AppEnv.normalizedMasterUrl}/functions/v1/report-error',
    );
    final payload = jsonEncode({
      'kind': kind,
      'email': operatorEmail.isEmpty ? null : operatorEmail,
      'message': sanitizedMessage,
      'detail': sanitizedDetail,
      'page': page.length > 200 ? page.substring(0, 200) : page,
      'device': _deviceLabelProvider(),
      'appVersion': '${AppEnv.appBuild} (${AppEnv.appEnv})',
    });

    try {
      await _httpClient
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'apikey': AppEnv.masterSupabaseAnonKey,
            },
            body: payload,
          )
          .timeout(const Duration(seconds: 8));
    } on Object catch (_) {
      // Telemetry failures must never disrupt the operator.
    }
  }
}
