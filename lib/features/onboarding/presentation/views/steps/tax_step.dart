import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/utils/formatters.dart';

class TaxStep extends StatelessWidget {
  const TaxStep({
    super.key,
    required this.value,
    required this.income,
    required this.onChanged,
    required this.onNext,
    required this.onBack,
    this.isSubmitting = false,
  });

  final String value;
  final double income;
  final ValueChanged<String> onChanged;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final bool isSubmitting;

  double _estimateTax(String regime, double annualIncome) {
    if (regime == 'new') {
      if (annualIncome <= 700000) return 0;
      if (annualIncome <= 1000000) return (annualIncome - 700000) * 0.10;
      if (annualIncome <= 1200000) return 30000 + (annualIncome - 1000000) * 0.15;
      if (annualIncome <= 1500000) return 60000 + (annualIncome - 1200000) * 0.20;
      return 120000 + (annualIncome - 1500000) * 0.30;
    } else {
      final taxable = (annualIncome - 200000).clamp(0, double.infinity);
      if (taxable <= 250000) return 0;
      if (taxable <= 500000) return (taxable - 250000) * 0.05;
      if (taxable <= 1000000) return 12500 + (taxable - 500000) * 0.20;
      return 112500 + (taxable - 1000000) * 0.30;
    }
  }

  @override
  Widget build(BuildContext context) {
    final annual = income * 12;
    final newTax = _estimateTax('new', annual);
    final oldTax = _estimateTax('old', annual);
    final betterRegime = newTax <= oldTax ? 'new' : 'old';
    final saving = (oldTax - newTax).abs();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const Spacer(flex: 1),
          const Text('🧾', style: TextStyle(fontSize: 52)),
          const SizedBox(height: 24),
          const Text(
            'Which tax regime are you on?',
            style: AppTextStyles.h2,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          const Text(
            'This helps Vault calculate your tax savings opportunities.',
            style: AppTextStyles.bodyM,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _RegimeCard(
                label: 'New Regime',
                sublabel: 'Simple, lower rates',
                tax: newTax,
                isSelected: value == 'new',
                isBetter: betterRegime == 'new',
                onTap: () => onChanged('new'),
              ),
              const SizedBox(width: 12),
              _RegimeCard(
                label: 'Old Regime',
                sublabel: 'More deductions',
                tax: oldTax,
                isSelected: value == 'old',
                isBetter: betterRegime == 'old',
                onTap: () => onChanged('old'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (saving > 0)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.successDim,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.success),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_rounded, color: AppColors.success, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'The ${betterRegime == 'new' ? 'New' : 'Old'} Regime saves you ~${Formatters.inr(saving)}/year based on your income.',
                      style: AppTextStyles.bodyS.copyWith(color: AppColors.success),
                    ),
                  ),
                ],
              ),
            ),
          const Spacer(flex: 2),
          _NavButtons(onBack: onBack, onNext: onNext, isSubmitting: isSubmitting),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _RegimeCard extends StatelessWidget {
  const _RegimeCard({
    required this.label,
    required this.sublabel,
    required this.tax,
    required this.isSelected,
    required this.isBetter,
    required this.onTap,
  });

  final String label;
  final String sublabel;
  final double tax;
  final bool isSelected;
  final bool isBetter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.gold.withAlpha(25) : AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppColors.gold : AppColors.cardBorder,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isBetter)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: AppColors.successDim,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Better for you',
                    style: AppTextStyles.bodyS.copyWith(
                      color: AppColors.success,
                      fontSize: 10,
                    ),
                  ),
                ),
              Text(label, style: AppTextStyles.h4),
              const SizedBox(height: 4),
              Text(sublabel, style: AppTextStyles.bodyS),
              const SizedBox(height: 12),
              const Text('Est. tax', style: AppTextStyles.label),
              const SizedBox(height: 4),
              Text(
                Formatters.inr(tax),
                style: AppTextStyles.monoL.copyWith(
                  fontSize: 18,
                  color: AppColors.gold,
                ),
              ),
              const Text('/year', style: AppTextStyles.bodyS),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButtons extends StatelessWidget {
  const _NavButtons({
    required this.onBack,
    required this.onNext,
    required this.isSubmitting,
  });

  final VoidCallback onBack;
  final VoidCallback onNext;
  final bool isSubmitting;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          height: 56,
          width: 56,
          child: OutlinedButton(
            onPressed: isSubmitting ? null : onBack,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.cardBorder),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              padding: EdgeInsets.zero,
            ),
            child: const Icon(Icons.arrow_back_rounded, color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: isSubmitting ? null : onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.textOnGold,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: AppColors.textOnGold,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Calculate my Vault Score →', style: AppTextStyles.button),
            ),
          ),
        ),
      ],
    );
  }
}
