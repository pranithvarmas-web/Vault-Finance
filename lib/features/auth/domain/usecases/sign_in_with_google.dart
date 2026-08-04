import '../../../../core/usecase/usecase.dart';
import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

/// Signs the user in with Google and returns the authenticated [AuthUser].
class SignInWithGoogle implements UseCase<AuthUser, NoParams> {
  const SignInWithGoogle(this._repository);

  final AuthRepository _repository;

  @override
  Future<AuthUser> call(NoParams params) => _repository.signInWithGoogle();
}
