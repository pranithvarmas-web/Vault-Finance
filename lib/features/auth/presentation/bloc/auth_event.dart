part of 'auth_bloc.dart';

abstract class AuthEvent {
  const AuthEvent();
}

class AuthGoogleSignInRequested extends AuthEvent {
  const AuthGoogleSignInRequested();
}
