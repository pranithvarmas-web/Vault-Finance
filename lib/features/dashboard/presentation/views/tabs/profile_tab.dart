import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../features/auth/domain/usecases/sign_out.dart';
import '../../../../../navigation/navigation_service.dart';
import '../../../../../navigation/routes.dart';
import '../../bloc/home_bloc.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is! HomeLoaded) {
          return const SizedBox.shrink();
        }
        final profile = state.profile;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text('Profile', style: AppTextStyles.h2),
                    ),
                    _EditButton(),
                  ],
                ),
                const SizedBox(height: 24),
                _Section(
                  label: 'PERSONAL',
                  rows: [
                    _RowData('City', profile.city),
                    _RowData('Job Title', profile.jobTitle),
                    _RowData(
                      'Tax Regime',
                      profile.taxRegime == 'new' ? 'New Regime' : 'Old Regime',
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _Section(
                  label: 'FINANCIALS',
                  rows: [
                    _RowData(
                      'Monthly Income',
                      '${Formatters.inrCompact(profile.monthlyIncome)}/mo',
                    ),
                    _RowData(
                      'Monthly Expenses',
                      '${Formatters.inrCompact(profile.monthlyExpenses)}/mo',
                    ),
                    _RowData('Total Savings', Formatters.inrCompact(profile.totalSavings)),
                    _RowData('Total Debt', Formatters.inrCompact(profile.totalDebt)),
                    _RowData(
                      'Monthly EMI',
                      '${Formatters.inrCompact(profile.monthlyEmi)}/mo',
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                _FullEditButton(),
                const SizedBox(height: 12),
                _SignOutButton(),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EditButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => NavigationService().navigateTo(Routes.onboarding),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.gold.withAlpha(25),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.gold.withAlpha(80)),
        ),
        child: Text(
          'Edit',
          style: AppTextStyles.bodyS.copyWith(
            color: AppColors.gold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.label, required this.rows});
  final String label;
  final List<_RowData> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.label),
          const SizedBox(height: 16),
          ...rows.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(r.label, style: AppTextStyles.bodyM),
                  Text(
                    r.value,
                    style: AppTextStyles.mono.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RowData {
  const _RowData(this.label, this.value);
  final String label;
  final String value;
}

class _FullEditButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: () => NavigationService().navigateTo(Routes.onboarding),
        icon: const Icon(Icons.edit_rounded, size: 18),
        label: const Text('Update Profile', style: AppTextStyles.button),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.textOnGold,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

class _SignOutButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: AppColors.card,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: const Text('Sign out?', style: AppTextStyles.h3),
              content: const Text(
                'Your data is saved and will sync back when you sign in again.',
                style: AppTextStyles.bodyM,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text('Cancel',
                      style: TextStyle(color: AppColors.textSecondary)),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: const Text('Sign out',
                      style: TextStyle(color: AppColors.danger)),
                ),
              ],
            ),
          );
          if (confirm == true) {
            await getIt<SignOut>()(const NoParams());
            NavigationService().pushAndClearStack(Routes.auth);
          }
        },
        icon: const Icon(Icons.logout_rounded, size: 18, color: AppColors.danger),
        label: const Text('Sign Out',
            style: TextStyle(
              color: AppColors.danger,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            )),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.danger),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
