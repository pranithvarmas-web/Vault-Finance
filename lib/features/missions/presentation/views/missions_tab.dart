import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/domain/entities/mission.dart';
import '../bloc/missions_bloc.dart';

class MissionsTab extends StatelessWidget {
  const MissionsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MissionsBloc, MissionsState>(
      builder: (context, state) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('THIS WEEK\'S MISSION', style: AppTextStyles.label),
                const SizedBox(height: 8),
                const Text('Your one financial task', style: AppTextStyles.h2),
                const SizedBox(height: 24),
                if (state is MissionsLoading || state is MissionsInitial)
                  const Center(
                    child: CircularProgressIndicator(color: AppColors.gold),
                  )
                else if (state is MissionsLoaded) ...[
                  _MissionCard(mission: state.mission),
                  if (state.pastMissions.isNotEmpty) ...[
                    const SizedBox(height: 32),
                    const Text('PAST MISSIONS', style: AppTextStyles.label),
                    const SizedBox(height: 12),
                    ...state.pastMissions.map(
                      (m) => _PastMissionRow(mission: m),
                    ),
                  ],
                ] else if (state is MissionsError)
                  Text(state.message, style: AppTextStyles.bodyM),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({required this.mission});
  final Mission mission;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withAlpha(80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _CategoryChip(label: mission.category.name.toUpperCase()),
              const Spacer(),
              if (mission.estimatedImpactInr > 0)
                Text(
                  '+${Formatters.inrCompact(mission.estimatedImpactInr)}/yr',
                  style: AppTextStyles.mono.copyWith(
                    color: AppColors.success,
                    fontSize: 13,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(mission.title, style: AppTextStyles.h3),
          const SizedBox(height: 8),
          Text(mission.description, style: AppTextStyles.bodyM),
          const SizedBox(height: 20),
          const Text('HOW TO DO IT', style: AppTextStyles.label),
          const SizedBox(height: 10),
          ...List.generate(
            mission.actionSteps.length,
            (i) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${i + 1}',
                      style: AppTextStyles.bodyS.copyWith(
                        color: AppColors.textOnGold,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(mission.actionSteps[i], style: AppTextStyles.bodyM),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (!mission.isCompleted)
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () =>
                    context.read<MissionsBloc>().add(const MissionCompleteRequested()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.textOnGold,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Mark as Complete ✓', style: AppTextStyles.button),
              ),
            )
          else
            Container(
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.successDim,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.success),
              ),
              alignment: Alignment.center,
              child: Text(
                'Mission Complete! 🎉',
                style: AppTextStyles.button.copyWith(color: AppColors.success),
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.gold.withAlpha(30),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: AppTextStyles.label.copyWith(color: AppColors.gold),
      ),
    );
  }
}

class _PastMissionRow extends StatelessWidget {
  const _PastMissionRow({required this.mission});
  final Mission mission;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: mission.isCompleted ? AppColors.successDim : AppColors.dangerDim,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              mission.isCompleted ? Icons.check_rounded : Icons.close_rounded,
              color: mission.isCompleted ? AppColors.success : AppColors.danger,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mission.title,
                  style: AppTextStyles.bodyM.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  mission.category.name.toUpperCase(),
                  style: AppTextStyles.bodyS.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (mission.estimatedImpactInr > 0)
            Text(
              '+${Formatters.inrCompact(mission.estimatedImpactInr)}/yr',
              style: AppTextStyles.mono.copyWith(
                color: AppColors.success,
                fontSize: 12,
              ),
            ),
        ],
      ),
    );
  }
}
