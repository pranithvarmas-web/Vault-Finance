/// Contract for persisting the onboarding profile. Implemented in `data/`.
abstract class OnboardingRepository {
  Future<void> saveProfile(SaveProfileParams params);
}

/// The eight financial inputs captured across the onboarding steps.
class SaveProfileParams {
  const SaveProfileParams({
    required this.income,
    required this.expenses,
    required this.savings,
    required this.debt,
    required this.emi,
    required this.city,
    required this.jobTitle,
    required this.taxRegime,
  });

  final double income;
  final double expenses;
  final double savings;
  final double debt;
  final double emi;
  final String city;
  final String jobTitle;
  final String taxRegime;
}
