import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/sign_in_with_google.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._signInWithGoogle) : super(const AuthInitial()) {
    on<AuthGoogleSignInRequested>(_onGoogleSignIn);
  }

  final SignInWithGoogle _signInWithGoogle;

  Future<void> _onGoogleSignIn(
    AuthGoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _signInWithGoogle(const NoParams());
      emit(AuthSuccess(user.id));
    } on CancelledAuthException {
      emit(const AuthInitial()); // user dismissed the picker — no error shown
    } catch (e) {
      emit(AuthError(_friendlyError(e.toString())));
    }
  }

  String _friendlyError(String raw) {
    if (raw.contains('network') || raw.contains('SocketException')) {
      return 'No internet connection.';
    }
    if (raw.contains('sign_in_failed') || raw.contains('ApiException')) {
      return 'Google sign-in failed. Please try again.';
    }
    return 'Something went wrong. Please try again.';
  }
}
