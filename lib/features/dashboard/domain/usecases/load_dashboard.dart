import '../../../../core/usecase/usecase.dart';
import '../entities/dashboard_data.dart';
import '../repositories/dashboard_repository.dart';

/// Assembles the dashboard: current data + today's snapshot + score history.
/// Returns null when there's no financial data in the session yet.
class LoadDashboard implements UseCase<DashboardData?, NoParams> {
  const LoadDashboard(this._repository);

  final DashboardRepository _repository;

  @override
  Future<DashboardData?> call(NoParams params) async {
    final data = _repository.currentData();
    if (data == null) return null;
    // Save today's snapshot (skipped if one already exists for today)
    await _repository.saveScoreSnapshot(data.score);
    final history = _repository.loadScoreHistory();
    return DashboardData(
      profile: data.profile,
      score: data.score,
      gaps: data.gaps,
      scoreHistory: history,
    );
  }
}
