part of 'onboarding_bloc.dart';

abstract class OnboardingEvent {
  const OnboardingEvent();
}

class OnboardingNextPage extends OnboardingEvent {
  const OnboardingNextPage();
}

class OnboardingPrevPage extends OnboardingEvent {
  const OnboardingPrevPage();
}

class OnboardingIncomeChanged extends OnboardingEvent {
  const OnboardingIncomeChanged(this.value);
  final double value;
}

class OnboardingExpensesChanged extends OnboardingEvent {
  const OnboardingExpensesChanged(this.value);
  final double value;
}

class OnboardingSavingsChanged extends OnboardingEvent {
  const OnboardingSavingsChanged(this.value);
  final double value;
}

class OnboardingDebtChanged extends OnboardingEvent {
  const OnboardingDebtChanged(this.value);
  final double value;
}

class OnboardingEmiChanged extends OnboardingEvent {
  const OnboardingEmiChanged(this.value);
  final double value;
}

class OnboardingCityChanged extends OnboardingEvent {
  const OnboardingCityChanged(this.value);
  final String value;
}

class OnboardingJobChanged extends OnboardingEvent {
  const OnboardingJobChanged(this.value);
  final String value;
}

class OnboardingTaxRegimeChanged extends OnboardingEvent {
  const OnboardingTaxRegimeChanged(this.value);
  final String value;
}

class OnboardingSubmitted extends OnboardingEvent {
  const OnboardingSubmitted();
}
