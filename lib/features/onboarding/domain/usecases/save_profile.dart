import '../../../../core/usecase/usecase.dart';
import '../repositories/onboarding_repository.dart';

/// Persists the onboarding profile (local first, best-effort Supabase sync).
class SaveProfile implements UseCase<void, SaveProfileParams> {
  const SaveProfile(this._repository);

  final OnboardingRepository _repository;

  @override
  Future<void> call(SaveProfileParams params) => _repository.saveProfile(params);
}
