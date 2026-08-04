import '../entities/financial_gap.dart';
import '../entities/financial_profile.dart';
import '../entities/mission.dart';
import '../entities/vault_score.dart';

/// Pure domain logic — computes the Vault Score, gaps, and a weekly mission
/// from a [FinancialProfile]. No I/O, no framework, no serialization.
class VaultScoreCalculator {
  static VaultScore compute(FinancialProfile p) {
    // Component 1: Savings rate — what % of income is saved each month
    final savingsRate = p.monthlyIncome > 0
        ? _clamp(p.monthlySavings / p.monthlyIncome)
        : 0.0;

    // Component 2: Debt health — how much annual income is owed as debt
    final debtHealth = p.annualIncome > 0
        ? _clamp(1.0 - (p.totalDebt / p.annualIncome))
        : 0.0;

    // Component 3: Emergency fund — do you have 6 months of expenses saved?
    final monthlyBurn = p.monthlyExpenses + p.monthlyEmi;
    final emergencyFund = monthlyBurn > 0
        ? _clamp(p.totalSavings / (monthlyBurn * 6))
        : 0.0;

    // Component 4: Expense health — what % of income goes to living expenses
    final expenseHealth = p.monthlyIncome > 0
        ? _clamp(1.0 - (p.monthlyExpenses / p.monthlyIncome))
        : 0.0;

    final score = (savingsRate * 30) +
        (debtHealth * 25) +
        (emergencyFund * 25) +
        (expenseHealth * 20);

    return VaultScore(
      score: score,
      savingsRate: savingsRate,
      debtHealth: debtHealth,
      emergencyFund: emergencyFund,
      expenseHealth: expenseHealth,
      netWorth: p.totalSavings - p.totalDebt,
      computedAt: DateTime.now(),
    );
  }

  // Returns list of financial gaps sorted by ₹ impact, highest first
  static List<FinancialGap> computeGaps(FinancialProfile p, VaultScore score) {
    final gaps = <FinancialGap>[];
    final monthlyBurn = p.monthlyExpenses + p.monthlyEmi;

    if (score.savingsRate < 0.2) {
      gaps.add(FinancialGap(
        type: GapType.lowSavings,
        title: 'Savings rate is too low',
        detail:
            'You\'re saving ${(score.savingsRate * 100).toStringAsFixed(0)}% of income. Aim for 20%+.',
        impactInr: (0.20 - score.savingsRate) * p.monthlyIncome * 12,
        category: 'leaking',
      ));
    }

    if (score.emergencyFund < 0.5) {
      gaps.add(FinancialGap(
        type: GapType.noEmergencyFund,
        title: 'No emergency fund',
        detail:
            'You have ${(score.emergencyFund * 6).toStringAsFixed(1)} months of expenses saved. Target: 6 months.',
        impactInr: (monthlyBurn * 6) - p.totalSavings,
        category: 'missing',
      ));
    }

    if (score.debtHealth < 0.5) {
      gaps.add(FinancialGap(
        type: GapType.highDebt,
        title: 'Debt-to-income ratio is high',
        detail:
            'Your total debt is ${(p.annualIncome > 0 ? p.totalDebt / p.annualIncome * 100 : 0.0).toStringAsFixed(0)}% of annual income.',
        impactInr: p.totalDebt * 0.12, // estimated annual interest cost
        category: 'leaking',
      ));
    }

    if (score.expenseHealth < 0.4) {
      gaps.add(FinancialGap(
        type: GapType.highExpenses,
        title: 'Expenses consuming most of income',
        detail:
            '${(p.monthlyIncome > 0 ? p.monthlyExpenses / p.monthlyIncome * 100 : 0.0).toStringAsFixed(0)}% of your income goes to expenses.',
        impactInr: (p.monthlyExpenses - p.monthlyIncome * 0.50) * 12,
        category: 'leaking',
      ));
    }

    // Sort by impact descending
    gaps.sort((a, b) => b.impactInr.compareTo(a.impactInr));
    return gaps;
  }

  // Generate a mission based on the top gap
  static Mission generateMission(String userId, List<FinancialGap> gaps) {
    final weekStart = _startOfWeek(DateTime.now());

    if (gaps.isEmpty) {
      return Mission(
        userId: userId,
        title: 'Review your financial profile',
        description:
            'Your finances look healthy! Take 5 minutes to review if anything has changed.',
        actionSteps: [
          'Open Vault',
          'Check your net worth',
          'Update any changed numbers'
        ],
        estimatedImpactInr: 0,
        category: MissionCategory.savings,
        difficulty: MissionDifficulty.easy,
        weekStart: weekStart,
      );
    }

    final topGap = gaps.first;
    return _missionForGap(userId, topGap, weekStart);
  }

  static Mission _missionForGap(
      String userId, FinancialGap gap, DateTime weekStart) {
    switch (gap.type) {
      case GapType.lowSavings:
        return Mission(
          userId: userId,
          title: 'Set up an auto-transfer to savings',
          description:
              'Automate your savings so you never forget. Pay yourself first — before spending.',
          actionSteps: [
            'Open your bank app',
            'Go to "Standing Instructions" or "Auto-transfer"',
            'Set ₹2,000–₹5,000 to transfer to savings on salary day',
            'Done — it runs automatically every month',
          ],
          estimatedImpactInr: gap.impactInr,
          category: MissionCategory.savings,
          difficulty: MissionDifficulty.easy,
          weekStart: weekStart,
        );
      case GapType.noEmergencyFund:
        return Mission(
          userId: userId,
          title: 'Open a liquid fund for emergencies',
          description:
              'A liquid mutual fund earns 6–7% and can be withdrawn in 1 day. Better than a savings account.',
          actionSteps: [
            'Download Zerodha Coin or Groww app',
            'Search for "liquid fund" or "overnight fund"',
            'Invest ₹5,000 as your first contribution',
            'Set a monthly SIP of ₹1,000+ going forward',
          ],
          estimatedImpactInr: gap.impactInr * 0.05, // 5% interest gain
          category: MissionCategory.savings,
          difficulty: MissionDifficulty.medium,
          weekStart: weekStart,
        );
      case GapType.highDebt:
        return Mission(
          userId: userId,
          title: 'Call your bank about loan prepayment',
          description:
              'Even a partial prepayment can save you lakhs in interest over the loan tenure.',
          actionSteps: [
            'Find your loan account number',
            'Call your bank\'s customer care',
            'Ask: "What is my prepayment penalty and how much can I save by prepaying ₹10,000 now?"',
            'If the saving is more than ₹500, make the payment',
          ],
          estimatedImpactInr: gap.impactInr,
          category: MissionCategory.debt,
          difficulty: MissionDifficulty.medium,
          weekStart: weekStart,
        );
      case GapType.highExpenses:
        return Mission(
          userId: userId,
          title: 'Cancel one unused subscription this week',
          description:
              'Most people pay for 3–5 subscriptions they barely use. One cancellation = instant savings.',
          actionSteps: [
            'Check your bank statement for recurring charges',
            'List every subscription (OTT, gym, apps, etc.)',
            'Pick the one you use least',
            'Cancel it today — it takes 5 minutes',
          ],
          estimatedImpactInr: 1800, // avg subscription ₹150/month
          category: MissionCategory.savings,
          difficulty: MissionDifficulty.easy,
          weekStart: weekStart,
        );
    }
  }

  static double _clamp(double value) => value.clamp(0.0, 1.0);

  static DateTime _startOfWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }
}
