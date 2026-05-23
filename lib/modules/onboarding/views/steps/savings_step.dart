import 'package:flutter/material.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../widgets/onboarding/slider_step.dart';

class SavingsStep extends StatelessWidget {
  const SavingsStep({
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
      emoji: '🏦',
      question: 'How much do you have saved right now?',
      subtitle: 'Bank balance + FDs + liquid investments. Not including your PF.',
      value: value,
      min: 0,
      max: 5000000,
      step: 10000,
      formatter: Formatters.inrCompact,
      onChanged: onChanged,
      onNext: onNext,
      onBack: onBack,
      contextLabel: 'Include savings accounts, FDs, and liquid mutual funds.',
    );
  }
}
