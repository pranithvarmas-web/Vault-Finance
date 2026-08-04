import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';

class JobStep extends StatelessWidget {
  const JobStep({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onNext,
    required this.onBack,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final VoidCallback onNext;
  final VoidCallback onBack;

  static const _jobs = [
    ('💻', 'Software Engineer'),
    ('📊', 'Data / Analytics'),
    ('🏦', 'Banking / Finance'),
    ('⚕️', 'Healthcare'),
    ('🎓', 'Education'),
    ('🏢', 'Management'),
    ('🛒', 'Sales / Marketing'),
    ('⚖️', 'Legal / Compliance'),
    ('🔧', 'Engineering (Core)'),
    ('🎨', 'Design / Creative'),
    ('🏗️', 'Operations / Logistics'),
    ('🧑‍💼', 'Other'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const Spacer(flex: 1),
          const Text('💼', style: TextStyle(fontSize: 52)),
          const SizedBox(height: 24),
          const Text(
            'What do you do for work?',
            style: AppTextStyles.h2,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          const Text(
            'Helps us give you salary benchmarks and relevant financial tips.',
            style: AppTextStyles.bodyM,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.separated(
              itemCount: _jobs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final (emoji, title) = _jobs[i];
                final selected = title == value;
                return GestureDetector(
                  onTap: () => onChanged(title),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.gold : AppColors.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected ? AppColors.gold : AppColors.cardBorder,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(emoji, style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 12),
                        Text(
                          title,
                          style: AppTextStyles.bodyL.copyWith(
                            color: selected ? AppColors.textOnGold : AppColors.textPrimary,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                        const Spacer(),
                        if (selected)
                          const Icon(Icons.check_circle_rounded,
                              color: AppColors.textOnGold, size: 20),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          _NavButtons(onBack: onBack, onNext: onNext, canProceed: value.isNotEmpty),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _NavButtons extends StatelessWidget {
  const _NavButtons({required this.onBack, required this.onNext, required this.canProceed});
  final VoidCallback onBack;
  final VoidCallback onNext;
  final bool canProceed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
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
        Expanded(
          child: SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: canProceed ? onNext : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.textOnGold,
                disabledBackgroundColor: AppColors.gold.withAlpha(60),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Continue', style: AppTextStyles.button),
            ),
          ),
        ),
      ],
    );
  }
}
