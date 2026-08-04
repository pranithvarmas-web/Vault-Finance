import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

class SliderStep extends StatelessWidget {
  final String emoji;
  final String question;
  final String subtitle;
  final double value;
  final double min;
  final double max;
  final double step;
  final String Function(double) formatter;
  final ValueChanged<double> onChanged;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final String? contextLabel; // optional extra info below slider

  const SliderStep({
    super.key,
    required this.emoji,
    required this.question,
    required this.subtitle,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.formatter,
    required this.onChanged,
    required this.onNext,
    this.onBack,
    this.contextLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Spacer(flex: 2),
          Text(emoji, style: const TextStyle(fontSize: 52)),
          const SizedBox(height: 24),
          Text(question, style: AppTextStyles.h2, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Text(subtitle, style: AppTextStyles.bodyM, textAlign: TextAlign.center),
          const Spacer(flex: 2),
          // Big value display
          Text(
            formatter(value),
            style: AppTextStyles.monoL.copyWith(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(height: 24),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: ((max - min) / step).round(),
            onChanged: (v) => onChanged((v / step).round() * step),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(formatter(min), style: AppTextStyles.bodyS),
              Text(formatter(max), style: AppTextStyles.bodyS),
            ],
          ),
          if (contextLabel != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Text(contextLabel!, style: AppTextStyles.bodyS, textAlign: TextAlign.center),
            ),
          ],
          const Spacer(flex: 3),
          _NavButtons(onBack: onBack, onNext: onNext),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _NavButtons extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback onNext;
  const _NavButtons({this.onBack, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (onBack != null) ...[
          SizedBox(
            height: 56,
            width: 56,
            child: OutlinedButton(
              onPressed: onBack,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.cardBorder),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                padding: EdgeInsets.zero,
              ),
              child: const Icon(Icons.arrow_back_rounded, color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.textOnGold,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text('Continue', style: AppTextStyles.button),
            ),
          ),
        ),
      ],
    );
  }
}
