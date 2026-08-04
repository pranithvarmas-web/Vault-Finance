import '../../../../core/services/financial_session.dart';
import '../../../../shared/data/datasources/local_storage_service.dart';
import '../../../../shared/domain/entities/vault_score.dart';
import '../../domain/entities/dashboard_data.dart';
import '../../domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._session, this._localStorage);

  final FinancialSession _session;
  final LocalStorageService _localStorage;

  @override
  DashboardData? currentData() {
    if (!_session.hasData) return null;
    return DashboardData(
      profile: _session.profile!,
      score: _session.score!,
      gaps: _session.gaps,
    );
  }

  @override
  Future<void> saveScoreSnapshot(VaultScore score) async {
    // Score history is local-only (no vault_scores table wired in Supabase).
    await _localStorage.saveScoreSnapshot(score);
  }

  @override
  List<VaultScore> loadScoreHistory() => _localStorage.loadScoreHistory();
}
