import 'dart:async';
import 'dart:convert';

import 'package:finroute_collect/core/error/app_failure.dart';
import 'package:finroute_collect/core/storage/secure_storage_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Holds the active per-tenant [SupabaseClient] created dynamically from the
/// credentials returned by `tenant-login`.
///
/// Persists refreshed tenant JWT sessions exclusively in [SecureStorageService]
/// and emits auth revocation events when GoTrue emits [AuthChangeEvent.signedOut].
class TenantSupabaseManager {
  TenantSupabaseManager(this._secureStorage);

  final SecureStorageService _secureStorage;

  SupabaseClient? _client;
  StreamSubscription<AuthState>? _authSub;
  final StreamController<void> _signedOutController =
      StreamController<void>.broadcast();
  bool _manualSignOutInProgress = false;

  SupabaseClient? get client => _client;
  bool get isInitialized => _client != null;

  /// Emits whenever the tenant Supabase JWT session transitions to `SIGNED_OUT`
  /// unexpectedly (not triggered by [disconnect]).
  Stream<void> get onUnexpectedSignedOut => _signedOutController.stream;

  /// Initializes (or replaces) the dynamic tenant [SupabaseClient].
  ///
  /// When [refreshToken] and [accessToken] are provided (from `tenant-login`),
  /// establishes the live JWT session via `auth.setSession` and persists the
  /// refreshed tokens securely.
  Future<SupabaseClient> connect({
    required String tenantDbUrl,
    required String tenantAnonKey,
    String? accessToken,
    String? refreshToken,
    bool tenantAuthRequired = false,
  }) async {
    await disconnect(clearStoredAuth: false);

    final client = SupabaseClient(
      tenantDbUrl.trim().replaceAll(RegExp(r'/+$'), ''),
      tenantAnonKey.trim(),
    );
    _client = client;

    _authSub = client.auth.onAuthStateChange.listen((authState) {
      final session = authState.session;
      if (session != null) {
        unawaited(
          _secureStorage.writeTenantAuthSessionJson(
            jsonEncode(session.toJson()),
          ),
        );
      } else if (authState.event == AuthChangeEvent.signedOut &&
          !_manualSignOutInProgress) {
        _signedOutController.add(null);
      }
    });

    if (refreshToken != null && refreshToken.isNotEmpty) {
      try {
        final response = await client.auth.setSession(
          refreshToken,
          accessToken: accessToken,
        );
        if (response.session != null) {
          await _secureStorage.writeTenantAuthSessionJson(
            jsonEncode(response.session!.toJson()),
          );
        }
      } catch (error) {
        if (tenantAuthRequired) {
          await disconnect(clearStoredAuth: false);
          throw FailureMapper.fromError(error);
        }
      }
    } else {
      final stored = await _secureStorage.readTenantAuthSessionJson();
      if (stored != null && stored.isNotEmpty) {
        try {
          await client.auth.recoverSession(stored);
        } on Object catch (_) {
          // Offline launch rule: keep the client alive so local ledger loads;
          // sync engine handles 401/403 gracefully once connectivity returns.
        }
      }
    }

    return client;
  }

  /// Signs out locally, disposes the tenant client, and optionally wipes stored
  /// tenant JWT tokens.
  Future<void> disconnect({bool clearStoredAuth = true}) async {
    _manualSignOutInProgress = true;
    try {
      await _authSub?.cancel();
      _authSub = null;
      final existing = _client;
      _client = null;
      if (existing != null) {
        try {
          await existing.auth.signOut();
        } on Object catch (_) {
          // Ignore local sign-out errors during teardown.
        }
        await existing.dispose();
      }
      if (clearStoredAuth) {
        await _secureStorage.clearTenantAuthSession();
      }
    } finally {
      _manualSignOutInProgress = false;
    }
  }

  Future<void> dispose() async {
    await disconnect(clearStoredAuth: false);
    await _signedOutController.close();
  }
}
