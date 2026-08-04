import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/financial_session.dart';
import '../../../../shared/data/datasources/local_storage_service.dart';
import '../../../../shared/data/datasources/supabase_service.dart';
import '../../../../shared/domain/entities/mission.dart';
import '../../../../shared/domain/services/vault_score_calculator.dart';
import '../../domain/repositories/missions_repository.dart';

class MissionsRepositoryImpl implements MissionsRepository {
  MissionsRepositoryImpl(this._session, this._localStorage, this._analytics);

  final FinancialSession _session;
  final LocalStorageService _localStorage;
  final AnalyticsService _analytics;

  @override
  Future<Mission> getCurrentMission() async {
    // Return saved mission if it belongs to the current week
    final saved = _localStorage.loadCurrentMission();
    if (saved != null) {
      final savedWeek = saved.weekStart.toIso8601String().substring(0, 10);
      final currentWeek =
          _startOfWeek(DateTime.now()).toIso8601String().substring(0, 10);
      if (savedWeek == currentWeek) {
        _session.currentMission = saved;
        return saved;
      }
    }

    // Generate a new mission locally based on top gap
    var mission = VaultScoreCalculator.generateMission(
      _session.userId ?? 'local',
      _session.gaps,
    );
    _session.currentMission = mission;
    await _localStorage.saveCurrentMission(mission);
    await _localStorage.upsertMissionHistory(mission);

    // Best-effort Supabase assignment
    if (_session.userId != null && _session.gaps.isNotEmpty) {
      try {
        final gapCategory = _session.gaps.first.category;
        final userMissionId =
            await SupabaseService.assignMission(_session.userId!, gapCategory);
        if (userMissionId != null) {
          mission = mission.copyWith(id: userMissionId);
          _session.currentMission = mission;
          await _localStorage.saveCurrentMission(mission);
          await _localStorage.upsertMissionHistory(mission);
        }
      } catch (_) {}
    }

    return mission;
  }

  @override
  Future<Mission> completeMission(Mission mission) async {
    final completed = mission.copyWith(completedAt: DateTime.now());
    _session.currentMission = completed;
    await _localStorage.saveCurrentMission(completed);
    await _localStorage.upsertMissionHistory(completed);
    _analytics.missionCompleted(missionTitle: mission.title);

    // id == user_missions.id (set when the mission was synced on creation)
    if (mission.id != null) {
      try {
        await SupabaseService.completeMission(mission.id!);
      } catch (_) {}
    }

    return completed;
  }

  @override
  List<Mission> loadPastMissions() {
    final currentWeek =
        _startOfWeek(DateTime.now()).toIso8601String().substring(0, 10);
    return _localStorage
        .loadMissionHistory()
        .where((m) =>
            m.weekStart.toIso8601String().substring(0, 10) != currentWeek)
        .toList();
  }

  static DateTime _startOfWeek(DateTime date) =>
      date.subtract(Duration(days: date.weekday - 1));
}
