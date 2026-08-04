import '../../../../shared/domain/entities/vault_score.dart';
import '../entities/dashboard_data.dart';

abstract class DashboardRepository {
  /// Current profile + score + gaps from the session, or null if none loaded.
  DashboardData? currentData();

  /// Persists a daily score snapshot (deduped per day by the local store).
  Future<void> saveScoreSnapshot(VaultScore score);

  List<VaultScore> loadScoreHistory();
}
