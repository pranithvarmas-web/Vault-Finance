import 'package:flutter/material.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../widgets/onboarding/slider_step.dart';

class EmiStep extends StatelessWidget {
  const EmiStep({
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
      emoji: '📅',
      question: 'How much do you pay in EMIs each month?',
      subtitle: 'Combined monthly EMI across all loans — home, car, personal.',
      value: value,
      min: 0,
      max: 200000,
      step: 1000,
      formatter: Formatters.inrCompact,
      onChanged: onChanged,
      onNext: onNext,
      onBack: onBack,
      contextLabel: 'If no EMIs, leave this at ₹0.',
    );
  }
}
