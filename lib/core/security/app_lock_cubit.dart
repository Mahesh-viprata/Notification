import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:local_auth/local_auth.dart';

/// Outcome of a local biometric / device-credential authentication check.
enum AppLockAuthOutcome {
  authenticated,
  cancelled,
  unavailable,
  failed,
}

/// Thin abstraction over `local_auth` so [AppLockCubit] can be unit-tested
/// deterministically without native platform channels.
abstract interface class LocalAuthAdapter {
  Future<bool> isSupported();

  Future<AppLockAuthOutcome> authenticate({required String localizedReason});
}

/// Production adapter backed by `local_auth` (Fingerprint, Face ID, or device
/// PIN / pattern fallback via `biometricOnly: false`).
class DeviceLocalAuthAdapter implements LocalAuthAdapter {
  DeviceLocalAuthAdapter([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isSupported() async {
    try {
      final supported = await _auth.isDeviceSupported();
      if (supported) return true;
      return await _auth.canCheckBiometrics;
    } on PlatformException {
      return false;
    } on LocalAuthException {
      return false;
    }
  }

  @override
  Future<AppLockAuthOutcome> authenticate({
    required String localizedReason,
  }) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: localizedReason,
        persistAcrossBackgrounding: true,
      );
      return ok
          ? AppLockAuthOutcome.authenticated
          : AppLockAuthOutcome.cancelled;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout => AppLockAuthOutcome.cancelled,
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable =>
          AppLockAuthOutcome.unavailable,
        _ => AppLockAuthOutcome.failed,
      };
    } on PlatformException {
      return AppLockAuthOutcome.unavailable;
    }
  }
}

/// Immutable state for the Biometric / Device PIN App Lock gate.
class AppLockState extends Equatable {
  const AppLockState({
    required this.enabled,
    required this.isLocked,
    this.isAuthenticating = false,
    this.lastOutcome,
  });

  final bool enabled;
  final bool isLocked;
  final bool isAuthenticating;
  final AppLockAuthOutcome? lastOutcome;

  AppLockState copyWith({
    bool? enabled,
    bool? isLocked,
    bool? isAuthenticating,
    AppLockAuthOutcome? lastOutcome,
    bool clearOutcome = false,
  }) {
    return AppLockState(
      enabled: enabled ?? this.enabled,
      isLocked: isLocked ?? this.isLocked,
      isAuthenticating: isAuthenticating ?? this.isAuthenticating,
      lastOutcome: clearOutcome ? null : (lastOutcome ?? this.lastOutcome),
    );
  }

  @override
  List<Object?> get props => [enabled, isLocked, isAuthenticating, lastOutcome];
}

/// Manages optional Biometric / Device PIN lock on cold start and resume from
/// background with a short grace period so quick app switches (e.g. Dialer or
/// WhatsApp) do not interrupt field collection.
class AppLockCubit extends Cubit<AppLockState> {
  AppLockCubit(
    this._prefs, {
    LocalAuthAdapter? authAdapter,
    Duration lockGracePeriod = const Duration(seconds: 5),
    DateTime Function()? clock,
  }) : _auth = authAdapter ?? DeviceLocalAuthAdapter(),
       _lockGracePeriod = lockGracePeriod,
       _clock = clock ?? DateTime.now,
       super(
         AppLockState(
           enabled: _prefs.appLockEnabled,
           isLocked: _prefs.appLockEnabled,
         ),
       );

  final AppPreferences _prefs;
  final LocalAuthAdapter _auth;
  final Duration _lockGracePeriod;
  final DateTime Function() _clock;

  DateTime? _backgroundedAt;

  /// Records when the app entered the background (ignored while a biometric
  /// dialog is active so the OS prompt itself never re-triggers a lock).
  void noteAppBackgrounded() {
    if (!state.enabled || state.isAuthenticating) return;
    _backgroundedAt ??= _clock();
  }

  /// Checks whether the app was backgrounded longer than [_lockGracePeriod]
  /// and locks if so.
  void noteAppResumed() {
    final bgAt = _backgroundedAt;
    _backgroundedAt = null;
    if (!state.enabled || state.isLocked || state.isAuthenticating) return;
    if (bgAt == null) return;
    if (_clock().difference(bgAt) >= _lockGracePeriod) {
      emit(state.copyWith(isLocked: true, clearOutcome: true));
    }
  }

  /// Clears any active lock when the user signs out so the next fresh sign-in
  /// is not immediately double-prompted.
  void unlockForSignOut() {
    _backgroundedAt = null;
    if (state.isLocked) {
      emit(state.copyWith(isLocked: false, clearOutcome: true));
    }
  }

  /// Prompts the user to authenticate to unlock the app.
  Future<AppLockAuthOutcome> unlock({required String localizedReason}) async {
    if (!state.isLocked) return AppLockAuthOutcome.authenticated;
    if (state.isAuthenticating) return AppLockAuthOutcome.cancelled;

    emit(state.copyWith(isAuthenticating: true, clearOutcome: true));
    final supported = await _auth.isSupported();
    if (!supported) {
      // Never lock a user out if their device screen lock was removed in OS settings.
      await _prefs.setAppLockEnabled(enabled: false);
      emit(
        const AppLockState(
          enabled: false,
          isLocked: false,
          lastOutcome: AppLockAuthOutcome.unavailable,
        ),
      );
      return AppLockAuthOutcome.unavailable;
    }

    final outcome = await _auth.authenticate(localizedReason: localizedReason);
    if (outcome == AppLockAuthOutcome.authenticated) {
      _backgroundedAt = null;
      emit(
        state.copyWith(
          isLocked: false,
          isAuthenticating: false,
          lastOutcome: outcome,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isAuthenticating: false,
          lastOutcome: outcome,
        ),
      );
    }
    return outcome;
  }

  /// Toggles App Lock on or off after verifying device support and confirming
  /// identity via fingerprint / phone PIN.
  Future<AppLockAuthOutcome> setEnabled({
    required bool enabled,
    required String localizedReason,
  }) async {
    if (enabled == state.enabled) return AppLockAuthOutcome.authenticated;
    if (state.isAuthenticating) return AppLockAuthOutcome.cancelled;

    emit(state.copyWith(isAuthenticating: true, clearOutcome: true));
    if (enabled) {
      final supported = await _auth.isSupported();
      if (!supported) {
        emit(
          state.copyWith(
            isAuthenticating: false,
            lastOutcome: AppLockAuthOutcome.unavailable,
          ),
        );
        return AppLockAuthOutcome.unavailable;
      }
    }

    final outcome = await _auth.authenticate(localizedReason: localizedReason);
    if (outcome == AppLockAuthOutcome.authenticated) {
      await _prefs.setAppLockEnabled(enabled: enabled);
      _backgroundedAt = null;
      emit(
        AppLockState(
          enabled: enabled,
          isLocked: false,
          lastOutcome: outcome,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isAuthenticating: false,
          lastOutcome: outcome,
        ),
      );
    }
    return outcome;
  }
}
