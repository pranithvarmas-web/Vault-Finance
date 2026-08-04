import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../navigation/navigation_service.dart';
import '../../../../navigation/routes.dart';
import '../bloc/onboarding_bloc.dart';
import 'steps/city_step.dart';
import 'steps/debt_step.dart';
import 'steps/emi_step.dart';
import 'steps/expenses_step.dart';
import 'steps/income_step.dart';
import 'steps/job_step.dart';
import 'steps/savings_step.dart';
import 'steps/tax_step.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _syncPageController(int step) {
    if (_pageController.hasClients &&
        _pageController.page?.round() != step) {
      _pageController.animateToPage(
        step,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OnboardingBloc, OnboardingState>(
      listener: (context, state) {
        _syncPageController(state.currentStep);
        if (state.isSubmitted) {
          NavigationService().pushAndClearStack(Routes.home);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                _ProgressBar(
                  current: state.currentStep,
                  total: OnboardingState.totalSteps,
                ),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: _buildSteps(context, state),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildSteps(BuildContext context, OnboardingState state) {
    final bloc = context.read<OnboardingBloc>();
    return [
      IncomeStep(
        value: state.income,
        onChanged: (v) => bloc.add(OnboardingIncomeChanged(v)),
        onNext: () => bloc.add(const OnboardingNextPage()),
      ),
      ExpensesStep(
        value: state.expenses,
        income: state.income,
        onChanged: (v) => bloc.add(OnboardingExpensesChanged(v)),
        onNext: () => bloc.add(const OnboardingNextPage()),
        onBack: () => bloc.add(const OnboardingPrevPage()),
      ),
      SavingsStep(
        value: state.savings,
        onChanged: (v) => bloc.add(OnboardingSavingsChanged(v)),
        onNext: () => bloc.add(const OnboardingNextPage()),
        onBack: () => bloc.add(const OnboardingPrevPage()),
      ),
      DebtStep(
        value: state.debt,
        onChanged: (v) => bloc.add(OnboardingDebtChanged(v)),
        onNext: () => bloc.add(const OnboardingNextPage()),
        onBack: () => bloc.add(const OnboardingPrevPage()),
      ),
      EmiStep(
        value: state.emi,
        onChanged: (v) => bloc.add(OnboardingEmiChanged(v)),
        onNext: () => bloc.add(const OnboardingNextPage()),
        onBack: () => bloc.add(const OnboardingPrevPage()),
      ),
      CityStep(
        value: state.city,
        onChanged: (v) => bloc.add(OnboardingCityChanged(v)),
        onNext: () => bloc.add(const OnboardingNextPage()),
        onBack: () => bloc.add(const OnboardingPrevPage()),
      ),
      JobStep(
        value: state.jobTitle,
        onChanged: (v) => bloc.add(OnboardingJobChanged(v)),
        onNext: () => bloc.add(const OnboardingNextPage()),
        onBack: () => bloc.add(const OnboardingPrevPage()),
      ),
      TaxStep(
        value: state.taxRegime,
        income: state.income,
        onChanged: (v) => bloc.add(OnboardingTaxRegimeChanged(v)),
        onNext: () => bloc.add(const OnboardingSubmitted()),
        onBack: () => bloc.add(const OnboardingPrevPage()),
        isSubmitting: state.isSubmitting,
      ),
    ];
  }
}

class _ProgressBar extends StatelessWidget {
  final int current;
  final int total;
  const _ProgressBar({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Step ${current + 1} of $total', style: AppTextStyles.label),
              Text(
                '${((current + 1) / total * 100).round()}%',
                style: AppTextStyles.label.copyWith(color: AppColors.gold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (current + 1) / total,
              backgroundColor: AppColors.cardBorder,
              valueColor: const AlwaysStoppedAnimation(AppColors.gold),
              minHeight: 4,
            ),
          ),
        ],
      ),
    );
  }
}
