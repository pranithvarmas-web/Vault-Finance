import '../../../../core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

/// Signs the user out and clears local session state.
class SignOut implements UseCase<void, NoParams> {
  const SignOut(this._repository);

  final AuthRepository _repository;

  @override
  Future<void> call(NoParams params) => _repository.signOut();
}
