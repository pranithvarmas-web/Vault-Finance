import 'package:flutter/material.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../widgets/onboarding/slider_step.dart';

class IncomeStep extends StatelessWidget {
  const IncomeStep({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onNext,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return SliderStep(
      emoji: '💰',
      question: 'What\'s your monthly take-home pay?',
      subtitle: 'After tax and deductions — the amount that hits your bank account.',
      value: value,
      min: 10000,
      max: 500000,
      step: 5000,
      formatter: Formatters.inrCompact,
      onChanged: onChanged,
      onNext: onNext,
      contextLabel: 'This is your in-hand salary, not your CTC.',
    );
  }
}
