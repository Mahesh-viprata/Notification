import 'package:equatable/equatable.dart';
import 'package:finroute_collect/features/auth/domain/entities/operator_session.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched once at app launch to restore a secure session (offline-safe).
final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

final class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({
    required this.email,
    required this.password,
    required this.rememberMe,
    required this.languageCode,
  });

  final String email;
  final String password;
  final bool rememberMe;
  final String languageCode;

  @override
  List<Object?> get props => [email, password, rememberMe, languageCode];
}

final class AuthPasswordChanged extends AuthEvent {
  const AuthPasswordChanged(this.updatedSession);

  final OperatorSession updatedSession;

  @override
  List<Object?> get props => [updatedSession];
}

final class AuthSessionRevoked extends AuthEvent {
  const AuthSessionRevoked(this.noticeMessage);

  final String noticeMessage;

  @override
  List<Object?> get props => [noticeMessage];
}

final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

final class AuthErrorCleared extends AuthEvent {
  const AuthErrorCleared();
}
