import 'package:equatable/equatable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Unified domain failure hierarchy mapped at the data boundary.
///
/// Presentation layers should inspect the subtype or display a localized
/// message rather than parsing raw HTTP/PostgREST exceptions.
sealed class AppFailure extends Equatable implements Exception {
  const AppFailure(this.message, {this.code, this.cause});

  final String message;
  final String? code;
  final Object? cause;

  @override
  List<Object?> get props => [message, code];
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure([
    super.message =
        'No internet connection. Changes stay saved on this device.',
  ]);
}

final class TimeoutFailure extends AppFailure {
  const TimeoutFailure([
    super.message = 'The request timed out. Please try again.',
  ]);
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure([
    super.message = 'Please sign in again to continue.',
  ]);
}

final class SessionRevokedFailure extends AppFailure {
  const SessionRevokedFailure({
    required this.isSuspended,
    String? message,
  }) : super(
         message ??
             (isSuspended
                 ? 'Your account has been suspended. Please contact your administrator.'
                 : 'You were signed out because this account was opened on another device or ended by your administrator.'),
       );

  final bool isSuspended;

  @override
  List<Object?> get props => [message, code, isSuspended];
}

final class RateLimitedFailure extends AppFailure {
  const RateLimitedFailure([
    super.message =
        'Too many attempts. Please wait a few minutes and try again.',
  ]);
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message, {super.code});
}

final class ServerFailure extends AppFailure {
  const ServerFailure(super.message, {super.code, super.cause});
}

final class StorageFailure extends AppFailure {
  const StorageFailure(super.message, {super.cause});
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure([
    super.message = 'Something went wrong. Your saved data is safe.',
    Object? cause,
  ]) : super(cause: cause);
}

/// Maps low-level Supabase, HTTP, and Dart exceptions into an [AppFailure].
abstract final class FailureMapper {
  static AppFailure fromError(Object error) {
    if (error is AppFailure) return error;

    if (error is PostgrestException) {
      final code = error.code ?? '';
      final msg = error.message;
      if (code == '42501' ||
          RegExp('permission denied', caseSensitive: false).hasMatch(msg)) {
        return UnauthorizedFailure(msg);
      }
      if (code == 'PGRST301' ||
          code == 'PGRST303' ||
          RegExp(
            'jwt expired|invalid jwt',
            caseSensitive: false,
          ).hasMatch(msg)) {
        return const UnauthorizedFailure(
          'Your secure session expired. Please sign in again.',
        );
      }
      return ServerFailure(msg, code: code, cause: error);
    }

    if (error is AuthException) {
      final status = int.tryParse(error.statusCode ?? '');
      if (status == 429) {
        return RateLimitedFailure(error.message);
      }
      if (status == 401 || status == 403) {
        return UnauthorizedFailure(error.message);
      }
      return ServerFailure(error.message, code: error.statusCode, cause: error);
    }

    if (error is FunctionException) {
      final status = error.status;
      final details = error.details;
      final detailMsg = details is Map<String, dynamic>
          ? (details['message'] ?? details['error'])?.toString()
          : null;
      final msg = detailMsg ?? error.reasonPhrase ?? 'Service request failed.';
      if (status == 429) return RateLimitedFailure(msg);
      if (status == 401 || status == 403) return UnauthorizedFailure(msg);
      if (status == 408 || status == 504) return TimeoutFailure(msg);
      return ServerFailure(msg, code: status.toString(), cause: error);
    }

    final text = error.toString();
    if (RegExp(
      'SocketException|Failed host lookup|NetworkError|Failed to fetch|ClientException',
      caseSensitive: false,
    ).hasMatch(text)) {
      return const NetworkFailure();
    }
    if (RegExp(
      'TimeoutException|timed out',
      caseSensitive: false,
    ).hasMatch(text)) {
      return const TimeoutFailure();
    }

    return UnknownFailure(
      'Something went wrong. Your saved data is safe.',
      error,
    );
  }
}
