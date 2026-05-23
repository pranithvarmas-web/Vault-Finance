import 'package:flutter/material.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../widgets/onboarding/slider_step.dart';

class ExpensesStep extends StatelessWidget {
  const ExpensesStep({
    super.key,
    required this.value,
    required this.income,
    required this.onChanged,
    required this.onNext,
    required this.onBack,
  });

  final double value;
  final double income;
  final ValueChanged<double> onChanged;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final pct = income > 0 ? (value / income * 100).round() : 0;
    return SliderStep(
      emoji: '🛒',
      question: 'How much do you spend each month?',
      subtitle: 'Rent, food, transport, utilities — everything except EMIs.',
      value: value,
      min: 5000,
      max: 300000,
      step: 2500,
      formatter: Formatters.inrCompact,
      onChanged: onChanged,
      onNext: onNext,
      onBack: onBack,
      contextLabel: 'That\'s $pct% of your income going to expenses.',
    );
  }
}
