/// Domain-level exceptions thrown by data sources / repositories and caught in
/// the presentation (BLoC) layer, where they are mapped to UI states.
///
/// We deliberately use thrown exceptions (not `Either<Failure, T>`) so the
/// call sites stay lightweight — see the architecture decision in the PR.
class AppException implements Exception {
  const AppException([this.message]);

  final String? message;

  @override
  String toString() => message ?? runtimeType.toString();
}

/// Thrown when the user dismisses the Google account picker. Callers treat this
/// as a benign no-op, not an error.
class CancelledAuthException extends AppException {
  const CancelledAuthException() : super('Sign-in cancelled');
}

/// Thrown when authentication fails for a real reason (missing token, API error).
class AuthException extends AppException {
  const AuthException([super.message]);
}
