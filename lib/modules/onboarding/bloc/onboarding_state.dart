part of 'onboarding_bloc.dart';

class OnboardingState {
  const OnboardingState({
    this.currentStep = 0,
    this.income = 50000,
    this.expenses = 30000,
    this.savings = 100000,
    this.debt = 0,
    this.emi = 0,
    this.city = 'Bangalore',
    this.jobTitle = 'Software Engineer',
    this.taxRegime = 'new',
    this.isSubmitting = false,
    this.isSubmitted = false,
  });

  /// Pre-fills all fields from an existing profile (edit mode).
  factory OnboardingState.fromProfile(FinancialProfile p) => OnboardingState(
        income: p.monthlyIncome,
        expenses: p.monthlyExpenses,
        savings: p.totalSavings,
        debt: p.totalDebt,
        emi: p.monthlyEmi,
        city: p.city,
        jobTitle: p.jobTitle,
        taxRegime: p.taxRegime,
      );

  final int currentStep;
  final double income;
  final double expenses;
  final double savings;
  final double debt;
  final double emi;
  final String city;
  final String jobTitle;
  final String taxRegime;
  final bool isSubmitting;
  final bool isSubmitted;

  static const int totalSteps = 8;

  OnboardingState copyWith({
    int? currentStep,
    double? income,
    double? expenses,
    double? savings,
    double? debt,
    double? emi,
    String? city,
    String? jobTitle,
    String? taxRegime,
    bool? isSubmitting,
    bool? isSubmitted,
  }) {
    return OnboardingState(
      currentStep: currentStep ?? this.currentStep,
      income: income ?? this.income,
      expenses: expenses ?? this.expenses,
      savings: savings ?? this.savings,
      debt: debt ?? this.debt,
      emi: emi ?? this.emi,
      city: city ?? this.city,
      jobTitle: jobTitle ?? this.jobTitle,
      taxRegime: taxRegime ?? this.taxRegime,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isSubmitted: isSubmitted ?? this.isSubmitted,
    );
  }
}
