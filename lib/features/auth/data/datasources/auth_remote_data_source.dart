import 'package:google_sign_in/google_sign_in.dart';
// Supabase ships its own `AuthUser` / `AuthException`; hide them so our domain
// types (below) win unambiguously in this file.
import 'package:supabase_flutter/supabase_flutter.dart'
    hide AuthUser, AuthException;

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/auth_user.dart';

/// Talks to Google Sign-In + Supabase Auth. Returns pure [AuthUser]s so the
/// repository/domain never sees provider SDK types.
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._client, this._googleSignIn);

  final SupabaseClient _client;
  final GoogleSignIn _googleSignIn;

  GoTrueClient get _auth => _client.auth;

  AuthUser? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : AuthUser(id: user.id, email: user.email);
  }

  Future<AuthUser> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) throw const CancelledAuthException();

    final googleAuth = await googleUser.authentication;
    final idToken = googleAuth.idToken;
    if (idToken == null) {
      throw const AuthException('Google sign-in failed: no ID token');
    }

    final response = await _auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: googleAuth.accessToken,
    );

    final user = response.user!;
    return AuthUser(id: user.id, email: user.email);
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
