import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

/// Encrypted key-value store backed by Android Keystore / iOS Keychain.
///
/// Only sensitive session metadata, tenant credentials/JWTs, and the stable
/// single-device session UUID live here.
class SecureStorageService {
  SecureStorageService({
    FlutterSecureStorage? storage,
    Uuid? uuid,
  }) : _storage =
           storage ??
           const FlutterSecureStorage(
             iOptions: IOSOptions(
               accessibility: KeychainAccessibility.first_unlock_this_device,
             ),
           ),
       _uuid = uuid ?? const Uuid();

  final FlutterSecureStorage _storage;
  final Uuid _uuid;

  static const String _keyDeviceSessionId = 'finroute_device_session_id';
  static const String _keyOperatorSession = 'finroute_operator_session_v1';
  static const String _keyTenantAuthSession = 'finroute_tenant_auth_session_v1';

  /// Returns a stable per-install UUID used for single-device enforcement.
  Future<String> getOrCreateDeviceSessionId() async {
    final existing = await _storage.read(key: _keyDeviceSessionId);
    if (existing != null &&
        RegExp(r'^[A-Za-z0-9-]{16,64}$').hasMatch(existing)) {
      return existing;
    }
    final generated = _uuid.v4();
    await _storage.write(key: _keyDeviceSessionId, value: generated);
    return generated;
  }

  Future<String?> readOperatorSessionJson() =>
      _storage.read(key: _keyOperatorSession);

  Future<void> writeOperatorSessionJson(String json) =>
      _storage.write(key: _keyOperatorSession, value: json);

  Future<void> clearOperatorSession() =>
      _storage.delete(key: _keyOperatorSession);

  Future<String?> readTenantAuthSessionJson() =>
      _storage.read(key: _keyTenantAuthSession);

  Future<void> writeTenantAuthSessionJson(String json) =>
      _storage.write(key: _keyTenantAuthSession, value: json);

  Future<void> clearTenantAuthSession() =>
      _storage.delete(key: _keyTenantAuthSession);

  /// Clears all auth/session secrets while preserving the per-install device ID.
  Future<void> clearAllAuthSecrets() async {
    await Future.wait([
      clearOperatorSession(),
      clearTenantAuthSession(),
    ]);
  }
}
