import '../../../core/utils/vault_score_calculator.dart';
import '../../../models/mission.dart';
import '../../../services/analytics_service.dart';
import '../../../services/financial_session.dart';
import '../../../services/local_storage_service.dart';
import '../../../services/supabase_service.dart';

class MissionsRepository {
  MissionsRepository({
    required this.session,
    required this.localStorage,
  });

  final FinancialSession session;
  final LocalStorageService localStorage;

  Future<Mission> getCurrentMission() async {
    // Return saved mission if it belongs to the current week
    final saved = localStorage.loadCurrentMission();
    if (saved != null) {
      final savedWeek = saved.weekStart.toIso8601String().substring(0, 10);
      final currentWeek =
          _startOfWeek(DateTime.now()).toIso8601String().substring(0, 10);
      if (savedWeek == currentWeek) {
        session.currentMission = saved;
        return saved;
      }
    }

    // Generate a new mission locally based on top gap
    var mission = VaultScoreCalculator.generateMission(
      session.userId ?? 'local',
      session.gaps,
    );
    session.currentMission = mission;
    await localStorage.saveCurrentMission(mission);
    await localStorage.upsertMissionHistory(mission);

    // Best-effort Supabase assignment:
    // Find the matching missions template by applicable_gap, create
    // user_missions row, and store the returned id so completeMission works.
    if (session.userId != null && session.gaps.isNotEmpty) {
      try {
        // Use FinancialGap.category ('leaking' or 'missing') — this matches
        // the applicable_gap column values in the Supabase missions table.
        final gapCategory = session.gaps.first.category;
        final userMissionId =
            await SupabaseService.assignMission(session.userId!, gapCategory);
        if (userMissionId != null) {
          mission = mission.copyWith(id: userMissionId);
          session.currentMission = mission;
          await localStorage.saveCurrentMission(mission);
          await localStorage.upsertMissionHistory(mission);
        }
      } catch (_) {}
    }

    return mission;
  }

  Future<Mission> completeMission(Mission mission) async {
    final completed = mission.copyWith(completedAt: DateTime.now());
    session.currentMission = completed;
    await localStorage.saveCurrentMission(completed);
    await localStorage.upsertMissionHistory(completed);
    AnalyticsService.instance.missionCompleted(missionTitle: mission.title);

    // id == user_missions.id (set when the mission was synced on creation)
    if (mission.id != null) {
      try {
        await SupabaseService.completeMission(mission.id!);
      } catch (_) {}
    }

    return completed;
  }

  List<Mission> loadPastMissions() {
    final currentWeek =
        _startOfWeek(DateTime.now()).toIso8601String().substring(0, 10);
    return localStorage
        .loadMissionHistory()
        .where((m) =>
            m.weekStart.toIso8601String().substring(0, 10) != currentWeek)
        .toList();
  }

  static DateTime _startOfWeek(DateTime date) =>
      date.subtract(Duration(days: date.weekday - 1));
}
