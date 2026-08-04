import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../shared/domain/entities/financial_gap.dart';
import '../../../../../shared/domain/entities/financial_profile.dart';
import '../../../../../shared/domain/entities/vault_score.dart';
import '../../bloc/home_bloc.dart';
import '../../components/score_ring.dart';

class ScoreTab extends StatelessWidget {
  const ScoreTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is HomeLoading || state is HomeInitial) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.gold),
          );
        }
        if (state is HomeError) {
          return Center(child: Text(state.message, style: AppTextStyles.bodyM));
        }
        if (state is HomeLoaded) {
          return _ScoreContent(state: state);
        }
        return const SizedBox.shrink();
      },
    );
  }
}

// ─── Main content ────────────────────────────────────────────────────────────

class _ScoreContent extends StatelessWidget {
  const _ScoreContent({required this.state});
  final HomeLoaded state;

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning 👋';
    if (h < 17) return 'Good afternoon 👋';
    return 'Good evening 👋';
  }

  String _profileSubtitle(FinancialProfile profile) {
    final parts = [profile.jobTitle, profile.city]
        .where((s) => s.isNotEmpty)
        .toList();
    return parts.isEmpty ? 'Your Vault Score' : parts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Text(_greeting(), style: AppTextStyles.bodyM),
                  const SizedBox(height: 4),
                  Text(
                    _profileSubtitle(state.profile),
                    style: AppTextStyles.h3,
                  ),
                  const SizedBox(height: 32),

                  // Score ring
                  Center(child: ScoreRing(score: state.score.score)),
                  const SizedBox(height: 16),

                  // Task 3 — Score explanation card
                  _ScoreExplanationCard(score: state.score, gaps: state.gaps),
                  const SizedBox(height: 28),

                  // Task 5 — Score history chart
                  if (state.scoreHistory.length > 1) ...[
                    const Text('SCORE HISTORY', style: AppTextStyles.label),
                    const SizedBox(height: 12),
                    _ScoreHistoryChart(history: state.scoreHistory),
                    const SizedBox(height: 28),
                  ],

                  // 4 component bars
                  _ComponentBars(score: state.score),
                  const SizedBox(height: 24),

                  // Net worth card
                  _NetWorthCard(
                    netWorth: state.score.netWorth,
                    savings: state.profile.totalSavings,
                    debt: state.profile.totalDebt,
                  ),
                  const SizedBox(height: 24),

                  // Task 4 — Tappable gap cards
                  if (state.gaps.isNotEmpty) ...[
                    const Text('WHERE TO IMPROVE', style: AppTextStyles.label),
                    const SizedBox(height: 12),
                    ...state.gaps.map(
                      (g) => _GapCard(
                        gap: g,
                        onTap: () => _showGapDetail(context, g),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showGapDetail(BuildContext context, FinancialGap gap) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _GapDetailSheet(gap: gap),
    );
  }
}

// ─── Task 3: Score explanation card ──────────────────────────────────────────

class _ScoreExplanationCard extends StatelessWidget {
  const _ScoreExplanationCard({required this.score, required this.gaps});
  final VaultScore score;
  final List<FinancialGap> gaps;

  String get _explanation {
    if (gaps.isEmpty) {
      return '${score.label} — Your finances are in great shape. Keep it up!';
    }
    final top = gaps.first;
    return '${score.label} — ${top.detail}';
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.scoreColor(score.score);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _explanation,
              style: AppTextStyles.bodyS.copyWith(color: color, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Task 5: Score history chart ──────────────────────────────────────────────

class _ScoreHistoryChart extends StatelessWidget {
  const _ScoreHistoryChart({required this.history});
  final List<VaultScore> history;

  @override
  Widget build(BuildContext context) {
    // History is stored newest-first; chart shows oldest on left
    final ordered = history.reversed.toList();
    final spots = ordered
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.score))
        .toList();

    return Container(
      height: 120,
      padding: const EdgeInsets.fromLTRB(0, 8, 8, 0),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                getTitlesWidget: (value, _) => Text(
                  value.round().toString(),
                  style: AppTextStyles.bodyS.copyWith(fontSize: 10),
                ),
              ),
            ),
            bottomTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppColors.gold,
              barWidth: 2.5,
              dotData: FlDotData(
                show: true,
                getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                  radius: 3,
                  color: AppColors.gold,
                  strokeWidth: 0,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.gold.withAlpha(30),
              ),
            ),
          ],
          minY: 0,
          maxY: 100,
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => AppColors.surface,
              getTooltipItems: (spots) => spots
                  .map((s) => LineTooltipItem(
                        s.y.round().toString(),
                        AppTextStyles.bodyS.copyWith(
                          color: AppColors.gold,
                          fontWeight: FontWeight.w700,
                        ),
                      ))
                  .toList(),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Component bars ───────────────────────────────────────────────────────────

class _ComponentBars extends StatelessWidget {
  const _ComponentBars({required this.score});
  final VaultScore score;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Bar('Savings Rate', score.savingsRate, Icons.savings_rounded),
        const SizedBox(height: 10),
        _Bar('Debt Health', score.debtHealth, Icons.credit_card_off_rounded),
        const SizedBox(height: 10),
        _Bar('Emergency Fund', score.emergencyFund, Icons.shield_rounded),
        const SizedBox(height: 10),
        _Bar('Expense Health', score.expenseHealth, Icons.receipt_long_rounded),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar(this.label, this.value, this.icon);
  final String label;
  final double value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.scoreColor(value * 100);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(label, style: AppTextStyles.bodyS),
                    Text(
                      '${(value * 100).round()}%',
                      style: AppTextStyles.bodyS.copyWith(color: color),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: value,
                    backgroundColor: AppColors.cardBorder,
                    valueColor: AlwaysStoppedAnimation(color),
                    minHeight: 4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Net worth card ───────────────────────────────────────────────────────────

class _NetWorthCard extends StatelessWidget {
  const _NetWorthCard({
    required this.netWorth,
    required this.savings,
    required this.debt,
  });
  final double netWorth;
  final double savings;
  final double debt;

  @override
  Widget build(BuildContext context) {
    final isPositive = netWorth >= 0;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('NET WORTH', style: AppTextStyles.label),
          const SizedBox(height: 8),
          Text(
            Formatters.inr(netWorth.abs()),
            style: AppTextStyles.monoL.copyWith(
              color: isPositive ? AppColors.success : AppColors.danger,
              fontSize: 28,
            ),
          ),
          if (!isPositive)
            Text(
              'You owe more than you own',
              style: AppTextStyles.bodyS.copyWith(color: AppColors.danger),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _NetWorthItem('Savings', savings, AppColors.success)),
              const SizedBox(width: 12),
              Expanded(child: _NetWorthItem('Debt', debt, AppColors.danger)),
            ],
          ),
        ],
      ),
    );
  }
}

class _NetWorthItem extends StatelessWidget {
  const _NetWorthItem(this.label, this.amount, this.color);
  final String label;
  final double amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.label.copyWith(color: color)),
          const SizedBox(height: 4),
          Text(
            Formatters.inrCompact(amount),
            style: AppTextStyles.mono.copyWith(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Task 4: Tappable gap card ────────────────────────────────────────────────

class _GapCard extends StatelessWidget {
  const _GapCard({required this.gap, required this.onTap});
  final FinancialGap gap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isLeaking = gap.category == 'leaking';
    final color = isLeaking ? AppColors.danger : AppColors.warning;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
          gradient: LinearGradient(
            colors: [color.withAlpha(40), AppColors.card],
            stops: const [0.0, 0.03],
          ),
        ),
        child: Row(
          children: [
            Icon(
              isLeaking
                  ? Icons.trending_down_rounded
                  : Icons.info_outline_rounded,
              color: color,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    gap.title,
                    style: AppTextStyles.bodyL.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(gap.detail, style: AppTextStyles.bodyS),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${Formatters.inrCompact(gap.impactInr)}/yr',
                  style: AppTextStyles.mono.copyWith(
                    color: color,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Icon(Icons.chevron_right_rounded, color: color, size: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Task 4: Gap detail bottom sheet ─────────────────────────────────────────

class _GapDetailSheet extends StatelessWidget {
  const _GapDetailSheet({required this.gap});
  final FinancialGap gap;

  @override
  Widget build(BuildContext context) {
    final isLeaking = gap.category == 'leaking';
    final color = isLeaking ? AppColors.danger : AppColors.warning;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Category chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isLeaking ? 'LEAKING MONEY' : 'MISSING COVERAGE',
              style: AppTextStyles.label.copyWith(color: color),
            ),
          ),
          const SizedBox(height: 12),
          Text(gap.title, style: AppTextStyles.h3),
          const SizedBox(height: 8),
          Text(gap.detail, style: AppTextStyles.bodyM),
          const SizedBox(height: 20),
          // Annual impact
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withAlpha(60)),
            ),
            child: Row(
              children: [
                Icon(Icons.currency_rupee_rounded, color: color, size: 20),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Estimated annual impact',
                      style: AppTextStyles.label.copyWith(color: color),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${Formatters.inr(gap.impactInr)} / year',
                      style: AppTextStyles.monoL.copyWith(
                        color: color,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.textOnGold,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Got it', style: AppTextStyles.button),
            ),
          ),
        ],
      ),
    );
  }
}
