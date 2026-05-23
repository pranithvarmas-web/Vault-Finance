import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/financial_profile.dart';
import '../models/mission.dart';

class SupabaseService {
  static SupabaseClient get _client => Supabase.instance.client;

  // ── financial_profiles ───────────────────────────────────────────────────
  // Columns in DB: id, user_id (unique), monthly_income, monthly_expenses,
  //   monthly_emi, total_savings, total_debt, city, job_title, tax_regime,
  //   vault_score, onboarding_complete, created_at, updated_at
  // ─────────────────────────────────────────────────────────────────────────

  /// Upserts profile to Supabase. Returns the profile with DB-assigned id.
  /// user_id has a UNIQUE constraint so successive upserts update the same row.
  static Future<FinancialProfile> saveProfile(
    FinancialProfile profile, {
    int? vaultScore,
  }) async {
    final map = {
      ...profile.toSupabaseMap(vaultScore: vaultScore),
      if (profile.id != null) 'id': profile.id,
    };
    final data = await _client
        .from('financial_profiles')
        .upsert(map, onConflict: 'user_id')
        .select()
        .single();
    return profile.copyWith(id: data['id'] as String);
  }

  static Future<FinancialProfile?> loadProfile(String userId) async {
    final data = await _client
        .from('financial_profiles')
        .select()
        .eq('user_id', userId)
        .maybeSingle();
    if (data == null) return null;
    return FinancialProfile.fromSupabaseMap(data);
  }

  // ── missions + user_missions ─────────────────────────────────────────────
  // missions      → template rows (admin-populated), keyed by applicable_gap
  // user_missions → per-user assignment: user_id, mission_id, status,
  //                 assigned_at, completed_at
  //
  // id stored in Mission.id = user_missions.id (for completing later).
  // ─────────────────────────────────────────────────────────────────────────

  /// Finds the template whose applicable_gap matches [gapType], creates a
  /// user_missions row, and returns the assignment id (user_missions.id).
  /// Returns null if no matching template exists.
  /// Finds a mission template matching [gapCategory] ('leaking' or 'missing'),
  /// avoids repeating a mission the user was assigned in the last 4 weeks,
  /// then creates a user_missions row. Returns user_missions.id or null.
  static Future<String?> assignMission(String userId, String gapCategory) async {
    // Get all matching templates
    final templates = await _client
        .from('missions')
        .select()
        .eq('applicable_gap', gapCategory);
    if (templates.isEmpty) return null;

    // Find mission ids the user was assigned in the last 4 weeks so we
    // don't repeat the same card too soon
    final fourWeeksAgo = DateTime.now()
        .subtract(const Duration(days: 28))
        .toIso8601String();
    final recent = await _client
        .from('user_missions')
        .select('mission_id')
        .eq('user_id', userId)
        .gte('assigned_at', fourWeeksAgo);
    final recentIds = {for (final r in recent) r['mission_id'] as String};

    // Prefer a template the user hasn't seen recently; fall back to any
    final candidates = templates
        .where((t) => !recentIds.contains(t['id'] as String))
        .toList();
    final template =
        (candidates.isNotEmpty ? candidates : templates).first;

    final data = await _client.from('user_missions').insert({
      'user_id': userId,
      'mission_id': template['id'],
      'status': 'assigned',
      'assigned_at': DateTime.now().toIso8601String(),
    }).select().single();

    return data['id'] as String;
  }

  /// Marks the user_missions row as completed.
  static Future<void> completeMission(String userMissionId) async {
    await _client.from('user_missions').update({
      'status': 'completed',
      'completed_at': DateTime.now().toIso8601String(),
    }).eq('id', userMissionId);
  }

  /// Loads current week's user_mission joined with its mission template.
  /// Returns null if no assignment exists this week.
  static Future<Mission?> loadCurrentMission(String userId) async {
    final weekStart =
        _startOfWeek(DateTime.now()).toIso8601String().substring(0, 10);
    final rows = await _client
        .from('user_missions')
        .select('*, missions(*)')
        .eq('user_id', userId)
        .gte('assigned_at', weekStart)
        .order('assigned_at', ascending: false)
        .limit(1);
    final data = rows.isEmpty ? null : rows.first;

    if (data == null) return null;
    return _missionFromRow(data, userId);
  }

  static Mission _missionFromRow(Map<String, dynamic> row, String userId) {
    final tmpl = row['missions'] as Map<String, dynamic>;
    final rawSteps = tmpl['steps'];
    final steps = rawSteps is List
        ? List<String>.from(rawSteps.map((s) => s.toString()))
        : <String>[];

    return Mission(
      id: row['id'] as String,          // user_missions.id — used to complete
      userId: userId,
      title: tmpl['title'] as String? ?? '',
      description: tmpl['description'] as String? ?? '',
      actionSteps: steps,
      estimatedImpactInr:
          (tmpl['estimated_saving'] as num?)?.toDouble() ?? 0,
      category: _parseCategory(tmpl['category'] as String?),
      difficulty: MissionDifficulty.easy, // difficulty not stored in DB
      weekStart: DateTime.parse(
          (row['assigned_at'] as String).substring(0, 10)),
      completedAt: row['completed_at'] != null
          ? DateTime.parse(row['completed_at'] as String)
          : null,
    );
  }

  static MissionCategory _parseCategory(String? raw) {
    if (raw == null) return MissionCategory.savings;
    try {
      return MissionCategory.values.byName(raw);
    } catch (_) {
      return MissionCategory.savings;
    }
  }

  static DateTime _startOfWeek(DateTime date) =>
      date.subtract(Duration(days: date.weekday - 1));
}
