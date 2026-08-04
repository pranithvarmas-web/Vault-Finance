import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/financial_session.dart';
import '../../../../shared/domain/entities/financial_profile.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../../domain/usecases/save_profile.dart';

part 'onboarding_event.dart';
part 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc(this._saveProfile, FinancialSession session)
      : super(
          session.profile != null
              ? OnboardingState.fromProfile(session.profile!)
              : const OnboardingState(),
        ) {
    on<OnboardingNextPage>(_onNextPage);
    on<OnboardingPrevPage>(_onPrevPage);
    on<OnboardingIncomeChanged>(_onIncomeChanged);
    on<OnboardingExpensesChanged>(_onExpensesChanged);
    on<OnboardingSavingsChanged>(_onSavingsChanged);
    on<OnboardingDebtChanged>(_onDebtChanged);
    on<OnboardingEmiChanged>(_onEmiChanged);
    on<OnboardingCityChanged>(_onCityChanged);
    on<OnboardingJobChanged>(_onJobChanged);
    on<OnboardingTaxRegimeChanged>(_onTaxRegimeChanged);
    on<OnboardingSubmitted>(_onSubmitted);
  }

  final SaveProfile _saveProfile;

  void _onNextPage(OnboardingNextPage event, Emitter<OnboardingState> emit) {
    if (state.currentStep < OnboardingState.totalSteps - 1) {
      emit(state.copyWith(currentStep: state.currentStep + 1));
    }
  }

  void _onPrevPage(OnboardingPrevPage event, Emitter<OnboardingState> emit) {
    if (state.currentStep > 0) {
      emit(state.copyWith(currentStep: state.currentStep - 1));
    }
  }

  void _onIncomeChanged(
      OnboardingIncomeChanged event, Emitter<OnboardingState> emit) {
    emit(state.copyWith(income: event.value));
  }

  void _onExpensesChanged(
      OnboardingExpensesChanged event, Emitter<OnboardingState> emit) {
    emit(state.copyWith(expenses: event.value));
  }

  void _onSavingsChanged(
      OnboardingSavingsChanged event, Emitter<OnboardingState> emit) {
    emit(state.copyWith(savings: event.value));
  }

  void _onDebtChanged(
      OnboardingDebtChanged event, Emitter<OnboardingState> emit) {
    emit(state.copyWith(debt: event.value));
  }

  void _onEmiChanged(OnboardingEmiChanged event, Emitter<OnboardingState> emit) {
    emit(state.copyWith(emi: event.value));
  }

  void _onCityChanged(
      OnboardingCityChanged event, Emitter<OnboardingState> emit) {
    emit(state.copyWith(city: event.value));
  }

  void _onJobChanged(OnboardingJobChanged event, Emitter<OnboardingState> emit) {
    emit(state.copyWith(jobTitle: event.value));
  }

  void _onTaxRegimeChanged(
      OnboardingTaxRegimeChanged event, Emitter<OnboardingState> emit) {
    emit(state.copyWith(taxRegime: event.value));
  }

  Future<void> _onSubmitted(
    OnboardingSubmitted event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    await _saveProfile(SaveProfileParams(
      income: state.income,
      expenses: state.expenses,
      savings: state.savings,
      debt: state.debt,
      emi: state.emi,
      city: state.city,
      jobTitle: state.jobTitle,
      taxRegime: state.taxRegime,
    ));
    emit(state.copyWith(isSubmitting: false, isSubmitted: true));
  }
}
