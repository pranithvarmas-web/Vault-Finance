import '../entities/auth_user.dart';

/// Contract the presentation/domain layers depend on. Implemented in `data/`.
abstract class AuthRepository {
  /// Interactive Google sign-in. Throws `CancelledAuthException` if the user
  /// dismisses the picker, or `AuthException` on failure.
  Future<AuthUser> signInWithGoogle();

  /// Restores a previously authenticated session on cold start, or null if
  /// there is none.
  Future<AuthUser?> restoreSession();

  /// Signs out of Google + Supabase and clears local session state.
  Future<void> signOut();
}
