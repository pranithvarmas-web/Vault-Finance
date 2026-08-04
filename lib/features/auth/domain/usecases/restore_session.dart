import '../../../../core/usecase/usecase.dart';
import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

/// Restores an existing session on cold start; returns null if not signed in.
class RestoreSession implements UseCase<AuthUser?, NoParams> {
  const RestoreSession(this._repository);

  final AuthRepository _repository;

  @override
  Future<AuthUser?> call(NoParams params) => _repository.restoreSession();
}
