import 'dart:convert';

import 'package:finroute_collect/core/config/app_env.dart';
import 'package:http/http.dart' as http;

/// Sends anonymous, non-PII session analytics events (`visit`, `signin_open`,
/// `signin_ok`) to Master `POST /functions/v1/track`.
class VisitTracker {
  VisitTracker({http.Client? httpClient})
    : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;
  final Set<String> _countedOnceKeys = {};

  Future<void> track({
    required String event,
    required String page,
    required String languageCode,
    String device = 'phone',
    bool oncePerSession = false,
  }) async {
    if (!AppEnv.isMasterConfigured) return;

    final dedupeKey = '$page::$event';
    if (oncePerSession && !_countedOnceKeys.add(dedupeKey)) {
      return;
    }

    final uri = Uri.parse('${AppEnv.normalizedMasterUrl}/functions/v1/track');
    try {
      await _httpClient
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'apikey': AppEnv.masterSupabaseAnonKey,
            },
            body: jsonEncode({
              'event': event,
              'page': page,
              'source': 'mobile_app',
              'device': device,
              'lang': languageCode == 'te' ? 'te' : 'en',
            }),
          )
          .timeout(const Duration(seconds: 6));
    } on Object catch (_) {
      // Analytics is best-effort and never blocks UX.
    }
  }
}
