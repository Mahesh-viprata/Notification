import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:finroute_collect/core/error/app_failure.dart';
import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:finroute_collect/core/telemetry/visit_tracker.dart';
import 'package:finroute_collect/features/auth/domain/repositories/auth_repository.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_event.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Coordinates operator authentication, session restoration, forced password
/// changes, and remote session revocation.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required AuthRepository authRepository,
    required AppPreferences preferences,
    required VisitTracker visitTracker,
  }) : _authRepository = authRepository,
       _preferences = preferences,
       _visitTracker = visitTracker,
       super(const AuthState()) {
    on<AuthStarted>(_onStarted, transformer: droppable());
    on<AuthLoginRequested>(_onLoginRequested, transformer: droppable());
    on<AuthPasswordChanged>(_onPasswordChanged);
    on<AuthSessionRevoked>(_onSessionRevoked, transformer: droppable());
    on<AuthLogoutRequested>(_onLogoutRequested, transformer: droppable());
    on<AuthErrorCleared>(_onErrorCleared);
  }

  final AuthRepository _authRepository;
  final AppPreferences _preferences;
  final VisitTracker _visitTracker;

  Future<void> _onStarted(
    AuthStarted event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final restored = await _authRepository.restoreSession();
      if (restored == null) {
        emit(
          const AuthState(status: AuthStatus.unauthenticated),
        );
        return;
      }
      emit(
        AuthState(
          status: restored.mustChangePassword
              ? AuthStatus.passwordChangeRequired
              : AuthStatus.authenticated,
          session: restored,
        ),
      );
    } on Object {
      emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearNotice: true,
      ),
    );
    try {
      final session = await _authRepository.signIn(
        email: event.email,
        password: event.password,
        rememberMe: event.rememberMe,
      );
      await _preferences.setTermsAccepted(accepted: true);
      unawaited(
        _visitTracker.track(
          event: 'signin_ok',
          page: 'app',
          languageCode: event.languageCode,
        ),
      );
      emit(
        AuthState(
          status: session.mustChangePassword
              ? AuthStatus.passwordChangeRequired
              : AuthStatus.authenticated,
          session: session,
        ),
      );
    } on AppFailure catch (failure) {
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          isSubmitting: false,
          errorMessage: failure.message,
        ),
      );
    } on Object {
      final isTe = _preferences.languageCode == 'te';
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          isSubmitting: false,
          errorMessage: isTe
              ? 'లాగిన్ సేవకు కనెక్ట్ కాలేదు. ఇంటర్నెట్ కనెక్షన్ తనిఖీ చేయండి.'
              : 'Unable to connect to sign-in service. Check internet access.',
        ),
      );
    }
  }

  void _onPasswordChanged(
    AuthPasswordChanged event,
    Emitter<AuthState> emit,
  ) {
    emit(
      AuthState(
        status: AuthStatus.authenticated,
        session: event.updatedSession,
      ),
    );
  }

  Future<void> _onSessionRevoked(
    AuthSessionRevoked event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.signOut(session: state.session);
    emit(
      AuthState(
        status: AuthStatus.unauthenticated,
        noticeMessage: event.noticeMessage,
      ),
    );
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.signOut(session: state.session);
    emit(
      const AuthState(status: AuthStatus.unauthenticated),
    );
  }

  void _onErrorCleared(
    AuthErrorCleared event,
    Emitter<AuthState> emit,
  ) {
    emit(state.copyWith(clearError: true, clearNotice: true));
  }
}
