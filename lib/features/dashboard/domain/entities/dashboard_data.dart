import '../../../../shared/domain/entities/financial_gap.dart';
import '../../../../shared/domain/entities/financial_profile.dart';
import '../../../../shared/domain/entities/vault_score.dart';

/// Everything the dashboard needs to render: the profile, the computed score,
/// the ranked gaps, and the local score history.
class DashboardData {
  const DashboardData({
    required this.profile,
    required this.score,
    required this.gaps,
    this.scoreHistory = const [],
  });

  final FinancialProfile profile;
  final VaultScore score;
  final List<FinancialGap> gaps;
  final List<VaultScore> scoreHistory;
}
