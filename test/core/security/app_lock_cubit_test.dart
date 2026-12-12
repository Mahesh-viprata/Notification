import 'package:finroute_collect/core/security/app_lock_cubit.dart';
import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLocalAuthAdapter implements LocalAuthAdapter {
  _FakeLocalAuthAdapter({this.supported = true});

  bool supported;
  AppLockAuthOutcome nextOutcome = AppLockAuthOutcome.authenticated;
  int authenticateCalls = 0;

  @override
  Future<bool> isSupported() async => supported;

  @override
  Future<AppLockAuthOutcome> authenticate({
    required String localizedReason,
  }) async {
    authenticateCalls++;
    return nextOutcome;
  }
}

void main() {
  group('AppLockCubit', () {
    test('defaults to disabled and unlocked', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = AppPreferences(await SharedPreferences.getInstance());
      final cubit = AppLockCubit(
        prefs,
        authAdapter: _FakeLocalAuthAdapter(),
      );

      expect(cubit.state.enabled, isFalse);
      expect(cubit.state.isLocked, isFalse);

      await cubit.close();
    });

    test('verifies biometric support and auth before enabling', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = AppPreferences(await SharedPreferences.getInstance());
      final auth = _FakeLocalAuthAdapter(supported: false);
      final cubit = AppLockCubit(prefs, authAdapter: auth);

      // Unsupported device cannot enable lock.
      final unavailable = await cubit.setEnabled(
        enabled: true,
        localizedReason: 'Enable lock',
      );
      expect(unavailable, AppLockAuthOutcome.unavailable);
      expect(cubit.state.enabled, isFalse);
      expect(prefs.appLockEnabled, isFalse);

      // Cancelled auth does not enable lock.
      auth
        ..supported = true
        ..nextOutcome = AppLockAuthOutcome.cancelled;
      final cancelled = await cubit.setEnabled(
        enabled: true,
        localizedReason: 'Enable lock',
      );
      expect(cancelled, AppLockAuthOutcome.cancelled);
      expect(cubit.state.enabled, isFalse);

      // Authenticated enables and persists lock without immediately locking.
      auth.nextOutcome = AppLockAuthOutcome.authenticated;
      final ok = await cubit.setEnabled(
        enabled: true,
        localizedReason: 'Enable lock',
      );
      expect(ok, AppLockAuthOutcome.authenticated);
      expect(cubit.state.enabled, isTrue);
      expect(cubit.state.isLocked, isFalse);
      expect(prefs.appLockEnabled, isTrue);

      await cubit.close();
    });

    test('locks only after grace period elapses in background', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = AppPreferences(await SharedPreferences.getInstance());
      await prefs.setAppLockEnabled(enabled: true);

      var now = DateTime(2026, 6, 14, 10);
      final auth = _FakeLocalAuthAdapter();
      final cubit = AppLockCubit(
        prefs,
        authAdapter: auth,
        clock: () => now,
      );

      // Cold start with enabled=true starts locked.
      expect(cubit.state.isLocked, isTrue);

      // Unlocking succeeds.
      final unlocked = await cubit.unlock(localizedReason: 'Unlock');
      expect(unlocked, AppLockAuthOutcome.authenticated);
      expect(cubit.state.isLocked, isFalse);

      // Brief 2-second switch (< 5s grace) does NOT re-lock.
      cubit.noteAppBackgrounded();
      now = now.add(const Duration(seconds: 2));
      cubit.noteAppResumed();
      expect(cubit.state.isLocked, isFalse);

      // 6-second background (>= 5s grace) DOES lock.
      cubit.noteAppBackgrounded();
      now = now.add(const Duration(seconds: 6));
      cubit.noteAppResumed();
      expect(cubit.state.isLocked, isTrue);

      // Sign-out clears lock overlay.
      cubit.unlockForSignOut();
      expect(cubit.state.isLocked, isFalse);

      await cubit.close();
    });

    test(
      'auto-disables cleanly instead of locking user out if OS security removed',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = AppPreferences(await SharedPreferences.getInstance());
        await prefs.setAppLockEnabled(enabled: true);

        final auth = _FakeLocalAuthAdapter(supported: false);
        final cubit = AppLockCubit(prefs, authAdapter: auth);
        expect(cubit.state.isLocked, isTrue);

        final res = await cubit.unlock(localizedReason: 'Unlock');
        expect(res, AppLockAuthOutcome.unavailable);
        expect(cubit.state.isLocked, isFalse);
        expect(cubit.state.enabled, isFalse);
        expect(prefs.appLockEnabled, isFalse);

        await cubit.close();
      },
    );
  });
}
