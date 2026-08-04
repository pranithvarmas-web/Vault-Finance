import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';

class CityStep extends StatelessWidget {
  const CityStep({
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

  static const _cities = [
    'Bangalore', 'Mumbai', 'Delhi', 'Hyderabad', 'Chennai',
    'Pune', 'Kolkata', 'Ahmedabad', 'Jaipur', 'Lucknow',
    'Surat', 'Kochi', 'Indore', 'Bhopal', 'Nagpur',
    'Visakhapatnam', 'Coimbatore', 'Chandigarh', 'Gurgaon', 'Noida',
    'Vadodara', 'Patna', 'Agra', 'Nashik', 'Thiruvananthapuram',
    'Mysore', 'Madurai', 'Ranchi', 'Bhubaneswar', 'Other',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const Spacer(flex: 1),
          const Text('🏙️', style: TextStyle(fontSize: 52)),
          const SizedBox(height: 24),
          const Text(
            'Which city do you live in?',
            style: AppTextStyles.h2,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          const Text(
            'We use this to benchmark your salary and expenses against local averages.',
            style: AppTextStyles.bodyM,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 2.4,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _cities.length,
              itemBuilder: (_, i) {
                final city = _cities[i];
                final selected = city == value;
                return GestureDetector(
                  onTap: () => onChanged(city),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.gold : AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? AppColors.gold : AppColors.cardBorder,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      city,
                      style: AppTextStyles.bodyS.copyWith(
                        color: selected ? AppColors.textOnGold : AppColors.textSecondary,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                      ),
                      textAlign: TextAlign.center,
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
