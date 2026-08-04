import '../../../../shared/domain/entities/mission.dart';

abstract class MissionsRepository {
  /// Returns this week's mission (cached, or freshly generated from the top gap).
  Future<Mission> getCurrentMission();

  /// Marks [mission] complete (local + best-effort Supabase).
  Future<Mission> completeMission(Mission mission);

  /// Past weeks' missions (excludes the current week).
  List<Mission> loadPastMissions();
}
