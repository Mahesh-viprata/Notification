import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:finroute_collect/core/error/app_failure.dart';
import 'package:finroute_collect/core/network/master_supabase_service.dart';
import 'package:finroute_collect/core/network/tenant_supabase_manager.dart';
import 'package:finroute_collect/core/storage/secure_storage_service.dart';
import 'package:finroute_collect/core/telemetry/device_info_service.dart';
import 'package:finroute_collect/core/utils/week_date_utils.dart';
import 'package:finroute_collect/features/auth/domain/entities/operator_session.dart';
import 'package:finroute_collect/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Production implementation of [AuthRepository] mirroring FinRoute's
/// `masterAuthService.js` Edge Function contracts 1:1.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository({
    required MasterSupabaseService masterService,
    required TenantSupabaseManager tenantManager,
    required SecureStorageService secureStorage,
    required DeviceInfoService deviceInfo,
    DateTime Function()? clock,
  }) : _masterService = masterService,
       _tenantManager = tenantManager,
       _secureStorage = secureStorage,
       _deviceInfo = deviceInfo,
       _clock = clock ?? DateTime.now;

  final MasterSupabaseService _masterService;
  final TenantSupabaseManager _tenantManager;
  final SecureStorageService _secureStorage;
  final DeviceInfoService _deviceInfo;
  final DateTime Function() _clock;

  static const int _sevenDaysMs = 7 * 24 * 60 * 60 * 1000;
  static const int _oneDayMs = 24 * 60 * 60 * 1000;

  @override
  Stream<void> get onUnexpectedTenantSignOut =>
      _tenantManager.onUnexpectedSignedOut;

  @override
  Future<OperatorSession?> restoreSession() async {
    final raw = await _secureStorage.readOperatorSessionJson();
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        await _secureStorage.clearAllAuthSecrets();
        return null;
      }

      final session = OperatorSession.fromJson(decoded);
      if (!session.hasValidTenantConfig || session.isLocallyExpired(_clock())) {
        await _secureStorage.clearAllAuthSecrets();
        return null;
      }

      await _tenantManager.connect(
        tenantDbUrl: session.tenantDbUrl,
        tenantAnonKey: session.tenantAnonKey,
        tenantAuthRequired: session.tenantAuthRequired,
      );
      return session;
    } on FormatException {
      await _secureStorage.clearAllAuthSecrets();
      return null;
    }
  }

  @override
  Future<OperatorSession> signIn({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedPassword = password.trim();
    final deviceSessionId = await _secureStorage.getOrCreateDeviceSessionId();
    final deviceLabel = _deviceInfo.deviceLabel;

    Map<String, dynamic>? authData;
    var deviceSessionManaged = true;

    try {
      authData = await _masterService.invokeFunction(
        'tenant-login',
        body: {
          'email': normalizedEmail,
          'password': trimmedPassword,
          'deviceSessionId': deviceSessionId,
          'deviceLabel': deviceLabel,
        },
      );
    } on ServerFailure catch (failure) {
      if (failure.code == '404') {
        authData = await _legacyRpcLogin(
          email: normalizedEmail,
          password: trimmedPassword,
        );
        deviceSessionManaged = false;
      } else {
        rethrow;
      }
    }

    if (authData['success'] != true) {
      final message =
          (authData['message'] ?? authData['error'])?.toString() ??
          'Invalid email or password.';
      throw ValidationFailure(message);
    }

    final tenantDbUrl =
        (authData['tenantDbUrl'] ?? authData['tenant_supabase_url'] ?? '')
            .toString();
    final tenantAnonKey =
        (authData['tenantAnonKey'] ?? authData['tenant_anon_key'] ?? '')
            .toString();
    final tenantAuthRequired =
        authData['tenantAuthRequired'] == true ||
        authData['tenant_auth_required'] == true;
    final mustChangePassword = authData['mustChangePassword'] == true;
    final clientName =
        (authData['clientName'] ?? authData['client_name'] ?? 'Valued Partner')
            .toString();
    final businessName =
        (authData['businessName'] ?? authData['business_name'] ?? clientName)
            .toString();

    if (tenantDbUrl.isEmpty || tenantAnonKey.isEmpty) {
      throw const ServerFailure(
        'Tenant database configuration is missing. Contact your FinRoute administrator.',
      );
    }

    final rawSession = authData['session'];
    String? accessToken;
    String? refreshToken;
    if (rawSession is Map) {
      accessToken = rawSession['access_token']?.toString();
      refreshToken = rawSession['refresh_token']?.toString();
    }

    final tenantClient = await _tenantManager.connect(
      tenantDbUrl: tenantDbUrl,
      tenantAnonKey: tenantAnonKey,
      accessToken: accessToken,
      refreshToken: refreshToken,
      tenantAuthRequired: tenantAuthRequired,
    );

    final nowMs = _clock().millisecondsSinceEpoch;
    final subscriptionExpiresAtMs = parseSubscriptionExpiryMs(authData);

    final session = OperatorSession(
      email: (authData['email'] ?? normalizedEmail).toString().toLowerCase(),
      clientName: clientName,
      businessName: businessName,
      tenantDbUrl: tenantDbUrl,
      tenantAnonKey: tenantAnonKey,
      tenantAuthRequired: tenantAuthRequired,
      deviceSessionManaged: deviceSessionManaged,
      mustChangePassword: mustChangePassword,
      rememberMe: rememberMe,
      loginTimestampMs: nowMs,
      expiresAtMs: nowMs + (rememberMe ? _sevenDaysMs : _oneDayMs),
      subscriptionExpiresAtMs: subscriptionExpiresAtMs,
    );

    await _secureStorage.writeOperatorSessionJson(jsonEncode(session.toJson()));

    // Best-effort login audit on tenant DB (never blocks login).
    unawaited(_recordLoginAudit(tenantClient, session));

    return session;
  }

  /// Extracts the tenant subscription expiry epoch milliseconds from
  /// `tenant-login` response payloads (supports epoch ms/s, ISO-8601,
  /// `DD/MM/YYYY`, and nested `client` maps).
  @visibleForTesting
  static int? parseSubscriptionExpiryMs(Map<String, dynamic> authData) {
    final clientMap = authData['client'];
    final rawExpires =
        authData['expiresAt'] ??
        authData['expires_at'] ??
        authData['subscriptionExpiresAt'] ??
        authData['subscription_expires_at'] ??
        authData['planExpiresAt'] ??
        authData['plan_expires_at'] ??
        (clientMap is Map
            ? (clientMap['expires_at'] ?? clientMap['expiresAt'])
            : null);
    return switch (rawExpires) {
      final num n when n > 1000000000000 => n.toInt(),
      final num n when n > 0 => (n * 1000).toInt(),
      final String s when s.trim().isNotEmpty =>
        (WeekDateUtils.parseFlexibleDate(s.trim()) ??
                DateTime.tryParse(s.trim()))
            ?.millisecondsSinceEpoch,
      _ => null,
    };
  }

  Future<Map<String, dynamic>> _legacyRpcLogin({
    required String email,
    required String password,
  }) async {
    final result = await _masterService.rpc(
      'verify_tenant_login',
      params: {'p_email': email, 'p_password': password},
    );
    if (result is! Map) {
      throw const ValidationFailure('Invalid email or password.');
    }
    final map = Map<String, dynamic>.from(result);
    if (map['tenant_auth_required'] == true) {
      throw const ServerFailure(
        'Secure sign-in service is unavailable. Please try again shortly.',
      );
    }
    return map;
  }

  Future<void> _recordLoginAudit(
    SupabaseClient client,
    OperatorSession session,
  ) async {
    try {
      final platform = Platform.isAndroid
          ? 'Android'
          : Platform.isIOS
          ? 'iOS'
          : 'Mobile';
      await client.from('audit_logs').insert([
        {
          'action': 'USER_LOGIN',
          'entity_type': 'Auth Session',
          'entity_id': session.email,
          'details': {
            'clientName': session.clientName,
            'businessName': session.businessName,
            'device': 'Mobile Device',
            'browser': 'FinRoute Flutter ($platform)',
            'status': 'Session Authenticated',
            'authMethod': 'Master Password Gateway',
            'sessionToken': 'active',
          },
        },
      ]);
    } on Object catch (_) {
      // Audit logging is best-effort and must not fail sign-in.
    }
  }

  @override
  Future<void> signOut({OperatorSession? session}) async {
    final email = session?.email;
    if (email != null && email.isNotEmpty) {
      final deviceSessionId = await _secureStorage.getOrCreateDeviceSessionId();
      unawaited(
        _masterService
            .invokeFunction(
              'tenant-session',
              body: {
                'action': 'logout',
                'email': email,
                'deviceSessionId': deviceSessionId,
              },
              timeout: const Duration(seconds: 6),
            )
            .catchError((Object _) => <String, dynamic>{}),
      );
    }

    await _tenantManager.disconnect();
    await _secureStorage.clearAllAuthSecrets();
  }

  @override
  Future<OperatorSession> changePassword({
    required OperatorSession session,
    required String currentPassword,
    required String newPassword,
  }) async {
    final deviceSessionId = await _secureStorage.getOrCreateDeviceSessionId();
    final response = await _masterService.invokeFunction(
      'tenant-session',
      body: {
        'action': 'change_password',
        'email': session.email,
        'deviceSessionId': deviceSessionId,
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );

    if (response['success'] != true) {
      final msg =
          response['message']?.toString() ??
          'Could not change the password. Check your current password.';
      throw ValidationFailure(msg);
    }

    final updated = session.copyWith(mustChangePassword: false);
    await _secureStorage.writeOperatorSessionJson(jsonEncode(updated.toJson()));
    return updated;
  }

  @override
  Future<HeartbeatResult> pingHeartbeat({required String email}) async {
    try {
      final deviceSessionId = await _secureStorage.getOrCreateDeviceSessionId();
      final response = await _masterService.invokeFunction(
        'tenant-session',
        body: {
          'action': 'heartbeat',
          'email': email,
          'deviceSessionId': deviceSessionId,
        },
        timeout: const Duration(seconds: 10),
      );
      final rawActive = response['active'];
      return (
        active: rawActive is bool ? rawActive : null,
        reason: response['reason']?.toString(),
      );
    } on Object catch (_) {
      // Offline / transient network errors MUST return active: null so we
      // never sign out an operator mid-route without signal.
      return (active: null, reason: null);
    }
  }
}
