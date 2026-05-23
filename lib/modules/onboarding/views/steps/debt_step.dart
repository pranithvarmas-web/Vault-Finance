import 'package:flutter/material.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../widgets/onboarding/slider_step.dart';

class DebtStep extends StatelessWidget {
  const DebtStep({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onNext,
    required this.onBack,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SliderStep(
      emoji: '💳',
      question: 'What\'s your total outstanding debt?',
      subtitle: 'Home loan + car loan + personal loan + credit card dues. Total principal remaining.',
      value: value,
      min: 0,
      max: 10000000,
      step: 25000,
      formatter: Formatters.inrCompact,
      onChanged: onChanged,
      onNext: onNext,
      onBack: onBack,
      contextLabel: 'This is the total amount you still owe — not the EMI.',
    );
  }
}
