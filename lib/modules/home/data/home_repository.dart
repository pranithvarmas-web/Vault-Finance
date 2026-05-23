import '../../../core/utils/vault_score_calculator.dart';
import '../../../models/financial_profile.dart';
import '../../../models/vault_score.dart';
import '../../../services/financial_session.dart';
import '../../../services/local_storage_service.dart';

class DashboardData {
  const DashboardData({
    required this.profile,
    required this.score,
    required this.gaps,
  });

  final FinancialProfile profile;
  final VaultScore score;
  final List<FinancialGap> gaps;
}

class HomeRepository {
  HomeRepository({
    required this.session,
    required this.localStorage,
  });

  final FinancialSession session;
  final LocalStorageService localStorage;

  DashboardData? getDashboardData() {
    if (!session.hasData) return null;
    return DashboardData(
      profile: session.profile!,
      score: session.score!,
      gaps: session.gaps,
    );
  }

  Future<void> saveScoreSnapshot(VaultScore score) async {
    // Score history is local-only (no vault_scores table in Supabase schema).
    // The current vault_score int is synced as part of the profile upsert.
    await localStorage.saveScoreSnapshot(score);
  }

  List<VaultScore> loadScoreHistory() => localStorage.loadScoreHistory();
}
