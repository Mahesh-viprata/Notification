import 'dart:async';

import 'package:finroute_collect/core/error/app_failure.dart';
import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:finroute_collect/core/telemetry/visit_tracker.dart';
import 'package:finroute_collect/features/auth/domain/entities/operator_session.dart';
import 'package:finroute_collect/features/auth/domain/repositories/auth_repository.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_event.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockVisitTracker extends Mock implements VisitTracker {}

OperatorSession _sampleSession({bool mustChangePassword = false}) {
  return OperatorSession(
    email: 'operator@finroute.site',
    clientName: 'Mani',
    businessName: 'Mani Sunday',
    tenantDbUrl: 'https://tenant.supabase.co',
    tenantAnonKey: 'sb_publishable_test',
    tenantAuthRequired: true,
    deviceSessionManaged: true,
    mustChangePassword: mustChangePassword,
    rememberMe: true,
    loginTimestampMs: 1000,
    expiresAtMs: DateTime.now()
        .add(const Duration(days: 7))
        .millisecondsSinceEpoch,
  );
}

void main() {
  late _MockAuthRepository authRepo;
  late _MockVisitTracker visitTracker;
  late AppPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = AppPreferences(await SharedPreferences.getInstance());
    authRepo = _MockAuthRepository();
    visitTracker = _MockVisitTracker();

    when(
      () => authRepo.onUnexpectedTenantSignOut,
    ).thenAnswer((_) => const Stream<void>.empty());
    when(
      () => visitTracker.track(
        event: any(named: 'event'),
        page: any(named: 'page'),
        languageCode: any(named: 'languageCode'),
        device: any(named: 'device'),
        oncePerSession: any(named: 'oncePerSession'),
      ),
    ).thenAnswer((_) async {});
  });

  group('AuthBloc', () {
    test('emits unauthenticated when no stored session exists', () async {
      when(() => authRepo.restoreSession()).thenAnswer((_) async => null);

      final bloc = AuthBloc(
        authRepository: authRepo,
        preferences: prefs,
        visitTracker: visitTracker,
      );

      final future = expectLater(
        bloc.stream,
        emits(const AuthState(status: AuthStatus.unauthenticated)),
      );
      bloc.add(const AuthStarted());
      await future;
      await bloc.close();
    });

    test(
      'emits passwordChangeRequired when restored session forces change',
      () async {
        final session = _sampleSession(mustChangePassword: true);
        when(() => authRepo.restoreSession()).thenAnswer((_) async => session);

        final bloc = AuthBloc(
          authRepository: authRepo,
          preferences: prefs,
          visitTracker: visitTracker,
        );

        final future = expectLater(
          bloc.stream,
          emits(
            AuthState(
              status: AuthStatus.passwordChangeRequired,
              session: session,
            ),
          ),
        );
        bloc.add(const AuthStarted());
        await future;
        await bloc.close();
      },
    );

    test(
      'signs in, stores terms acceptance, and transitions to authenticated',
      () async {
        final session = _sampleSession();
        when(
          () => authRepo.signIn(
            email: 'operator@finroute.site',
            password: 'ValidPassword123',
            rememberMe: true,
          ),
        ).thenAnswer((_) async => session);

        final bloc = AuthBloc(
          authRepository: authRepo,
          preferences: prefs,
          visitTracker: visitTracker,
        );

        final future = expectLater(
          bloc.stream,
          emitsInOrder([
            const AuthState(isSubmitting: true),
            AuthState(status: AuthStatus.authenticated, session: session),
          ]),
        );

        bloc.add(
          const AuthLoginRequested(
            email: 'operator@finroute.site',
            password: 'ValidPassword123',
            rememberMe: true,
            languageCode: 'en',
          ),
        );
        await future;
        expect(prefs.termsAccepted, isTrue);
        await bloc.close();
      },
    );

    test('maps AppFailure cleanly to errorMessage on failed login', () async {
      when(
        () => authRepo.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
          rememberMe: any(named: 'rememberMe'),
        ),
      ).thenThrow(const ValidationFailure('Invalid email or password.'));

      final bloc = AuthBloc(
        authRepository: authRepo,
        preferences: prefs,
        visitTracker: visitTracker,
      );

      final future = expectLater(
        bloc.stream,
        emitsInOrder([
          const AuthState(isSubmitting: true),
          const AuthState(
            status: AuthStatus.unauthenticated,
            errorMessage: 'Invalid email or password.',
          ),
        ]),
      );

      bloc.add(
        const AuthLoginRequested(
          email: 'bad@finroute.site',
          password: 'wrong',
          rememberMe: false,
          languageCode: 'en',
        ),
      );
      await future;
      await bloc.close();
    });

    test('revokes session and attaches noticeMessage', () async {
      final session = _sampleSession();
      when(() => authRepo.restoreSession()).thenAnswer((_) async => session);
      when(() => authRepo.signOut(session: session)).thenAnswer((_) async {});

      final bloc = AuthBloc(
        authRepository: authRepo,
        preferences: prefs,
        visitTracker: visitTracker,
      )..add(const AuthStarted());
      await bloc.stream.firstWhere((s) => s.status == AuthStatus.authenticated);

      final revokedFuture = expectLater(
        bloc.stream,
        emits(
          const AuthState(
            status: AuthStatus.unauthenticated,
            noticeMessage: 'Opened on another device.',
          ),
        ),
      );
      bloc.add(const AuthSessionRevoked('Opened on another device.'));
      await revokedFuture;
      verify(() => authRepo.signOut(session: session)).called(1);
      await bloc.close();
    });
  });
}
