import 'package:finroute_collect/features/auth/domain/entities/operator_session.dart';

/// Result returned by a single-device heartbeat check (`tenant-session`).
///
/// `active` is `null` when offline or unreachable — callers MUST NOT log out
/// the operator when `active` is `null`.
typedef HeartbeatResult = ({bool? active, String? reason});

/// Contract for operator authentication, session restoration, password changes,
/// and single-device heartbeat enforcement.
abstract interface class AuthRepository {
  /// Restores a previously persisted session from secure storage, applying the
  /// offline-launch rule (valid non-expired local sessions stay signed in when
  /// offline). Returns `null` if no valid session exists.
  Future<OperatorSession?> restoreSession();

  /// Authenticates an operator against Master `tenant-login`, initializes the
  /// dynamic per-tenant Supabase client, records the login audit, and stores
  /// the session securely.
  Future<OperatorSession> signIn({
    required String email,
    required String password,
    required bool rememberMe,
  });

  /// Releases the active single-device lock on Master (`tenant-session` logout),
  /// disconnects the tenant client, and wipes stored auth secrets.
  Future<void> signOut({OperatorSession? session});

  /// Updates the operator password via Master `tenant-session`
  /// (`action: change_password`) and clears [OperatorSession.mustChangePassword].
  Future<OperatorSession> changePassword({
    required OperatorSession session,
    required String currentPassword,
    required String newPassword,
  });

  /// Checks whether this install's `deviceSessionId` is still the active
  /// session on Master (`tenant-session` `action: heartbeat`).
  Future<HeartbeatResult> pingHeartbeat({required String email});

  /// Stream that emits if the underlying tenant JWT session is signed out
  /// unexpectedly (e.g. token revoked).
  Stream<void> get onUnexpectedTenantSignOut;
}
