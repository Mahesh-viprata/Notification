import 'package:equatable/equatable.dart';
import 'package:finroute_collect/features/auth/domain/entities/operator_session.dart';

enum AuthStatus {
  unknown,
  unauthenticated,
  authenticated,
  passwordChangeRequired,
}

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.session,
    this.isSubmitting = false,
    this.errorMessage,
    this.noticeMessage,
  });

  final AuthStatus status;
  final OperatorSession? session;
  final bool isSubmitting;
  final String? errorMessage;
  final String? noticeMessage;

  bool get isSignedIn =>
      status == AuthStatus.authenticated ||
      status == AuthStatus.passwordChangeRequired;

  AuthState copyWith({
    AuthStatus? status,
    OperatorSession? session,
    bool clearSession = false,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    String? noticeMessage,
    bool clearNotice = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: clearSession ? null : (session ?? this.session),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      noticeMessage: clearNotice ? null : (noticeMessage ?? this.noticeMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    session,
    isSubmitting,
    errorMessage,
    noticeMessage,
  ];
}
