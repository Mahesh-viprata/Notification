import 'dart:async';

import 'package:finroute_collect/features/auth/domain/entities/operator_session.dart';
import 'package:finroute_collect/features/auth/domain/repositories/auth_repository.dart';
import 'package:finroute_collect/features/session/presentation/bloc/session_monitor_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository authRepo;
  late StreamController<void> signOutController;

  OperatorSession makeSession({required DateTime expiresAt}) {
    return OperatorSession(
      email: 'operator@finroute.site',
      clientName: 'Mani',
      businessName: 'Mani Sunday',
      tenantDbUrl: 'https://tenant.supabase.co',
      tenantAnonKey: 'sb_publishable_test',
      tenantAuthRequired: true,
      deviceSessionManaged: true,
      mustChangePassword: false,
      rememberMe: true,
      loginTimestampMs: 1000,
      expiresAtMs: expiresAt.millisecondsSinceEpoch,
    );
  }

  setUp(() {
    authRepo = _MockAuthRepository();
    signOutController = StreamController<void>.broadcast();
    when(
      () => authRepo.onUnexpectedTenantSignOut,
    ).thenAnswer((_) => signOutController.stream);
  });

  tearDown(() async {
    await signOutController.close();
  });

  group('SessionMonitorCubit', () {
    test(
      'does NOT revoke session when offline heartbeat returns active=null',
      () async {
        final now = DateTime(2026, 12, 8, 12);
        when(
          () => authRepo.pingHeartbeat(email: 'operator@finroute.site'),
        ).thenAnswer((_) async => (active: null, reason: null));

        final cubit = SessionMonitorCubit(
          authRepository: authRepo,
          clock: () => now,
        )..start(makeSession(expiresAt: now.add(const Duration(days: 7))));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(cubit.state.isMonitoring, isTrue);
        expect(cubit.state.revocationNotice, isNull);
        await cubit.close();
      },
    );

    test(
      'revokes session when heartbeat returns active=false (suspended)',
      () async {
        final now = DateTime(2026, 12, 8, 12);
        when(
          () => authRepo.pingHeartbeat(email: 'operator@finroute.site'),
        ).thenAnswer((_) async => (active: false, reason: 'suspended'));

        final cubit = SessionMonitorCubit(
          authRepository: authRepo,
          clock: () => now,
        )..start(makeSession(expiresAt: now.add(const Duration(days: 7))));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(cubit.state.isMonitoring, isFalse);
        expect(cubit.state.revocationNotice, contains('suspended'));
        await cubit.close();
      },
    );

    test(
      'revokes session immediately when local expiresAt has passed',
      () async {
        final now = DateTime(2026, 12, 8, 12);
        when(
          () => authRepo.pingHeartbeat(email: 'operator@finroute.site'),
        ).thenAnswer((_) async => (active: true, reason: null));

        final cubit =
            SessionMonitorCubit(
              authRepository: authRepo,
              clock: () => now,
            )..start(
              makeSession(expiresAt: now.subtract(const Duration(minutes: 1))),
            );
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(cubit.state.isMonitoring, isFalse);
        expect(cubit.state.revocationNotice, contains('expired'));
        await cubit.close();
      },
    );
  });
}
