import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/financial_profile_model.dart';
import '../models/mission_model.dart';
import '../models/vault_score_model.dart';
import '../../domain/entities/financial_profile.dart';
import '../../domain/entities/mission.dart';
import '../../domain/entities/vault_score.dart';

/// Local persistence (SharedPreferences) shared across features.
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static const _kProfile        = 'vault_profile_v1';
  static const _kScoreHistory   = 'vault_score_history_v1';
  static const _kCurrentMission = 'vault_current_mission_v1';
  static const _kMissionHistory = 'vault_mission_history_v1';
  static const _kChatHistory    = 'vault_chat_history_v1';
  static const _kChatCount      = 'vault_chat_count_v1';
  static const _kOnboardingDone = 'vault_onboarding_done_v1'; // per-user, never cleared on sign-out

  // ── Profile ──────────────────────────────────────────────────────────────

  Future<void> saveProfile(FinancialProfile profile) async {
    await _prefs.setString(
      _kProfile,
      jsonEncode(FinancialProfileModel.fromEntity(profile).toMap()),
    );
  }

  FinancialProfile? loadProfile() {
    final raw = _prefs.getString(_kProfile);
    if (raw == null) return null;
    return FinancialProfileModel.fromMap(jsonDecode(raw) as Map<String, dynamic>);
  }

  bool get hasProfile => _prefs.containsKey(_kProfile);

  // ── Score history (one snapshot per day, last 12) ────────────────────────

  /// Returns true if the snapshot was saved (new entry), false if today's
  /// snapshot already existed (deduplication guard).
  Future<bool> saveScoreSnapshot(VaultScore score) async {
    final history = loadScoreHistory();
    final today = _dateKey(score.computedAt);
    if (history.any((s) => _dateKey(s.computedAt) == today)) return false;
    history.insert(0, score);
    await _prefs.setString(
      _kScoreHistory,
      jsonEncode(history
          .take(12)
          .map((s) => VaultScoreModel.fromEntity(s).toMap())
          .toList()),
    );
    return true;
  }

  List<VaultScore> loadScoreHistory() {
    final raw = _prefs.getString(_kScoreHistory);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => VaultScoreModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  // ── Current week's mission ────────────────────────────────────────────────

  Future<void> saveCurrentMission(Mission mission) async {
    await _prefs.setString(
      _kCurrentMission,
      jsonEncode(MissionModel.fromEntity(mission).toMap()),
    );
  }

  Mission? loadCurrentMission() {
    final raw = _prefs.getString(_kCurrentMission);
    if (raw == null) return null;
    try {
      return MissionModel.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  // ── Mission history (last 16 weeks) ──────────────────────────────────────

  Future<void> upsertMissionHistory(Mission mission) async {
    final history = loadMissionHistory();
    final idx = history.indexWhere(
      (m) => _dateKey(m.weekStart) == _dateKey(mission.weekStart),
    );
    if (idx >= 0) {
      history[idx] = mission;
    } else {
      history.insert(0, mission);
    }
    await _prefs.setString(
      _kMissionHistory,
      jsonEncode(history
          .take(16)
          .map((m) => MissionModel.fromEntity(m).toMap())
          .toList()),
    );
  }

  List<Mission> loadMissionHistory() {
    final raw = _prefs.getString(_kMissionHistory);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => MissionModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  // ── Chat history + free-tier counter ────────────────────────────────────

  // Chat history is stored/returned as raw JSON maps; the chat feature's data
  // layer maps them to/from ChatMessage (keeps this shared store feature-free).
  Future<void> saveChatHistory(List<Map<String, dynamic>> messages) async {
    await _prefs.setString(_kChatHistory, jsonEncode(messages));
  }

  List<Map<String, dynamic>> loadChatHistory() {
    final raw = _prefs.getString(_kChatHistory);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  /// Number of AI messages sent in the current calendar month.
  int get chatQuestionsUsedThisMonth {
    final raw = _prefs.getString(_kChatCount);
    if (raw == null) return 0;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    if ((map['month'] as String?) != _monthKey(DateTime.now())) return 0;
    return (map['count'] as int?) ?? 0;
  }

  Future<void> incrementChatCount() async {
    final count = chatQuestionsUsedThisMonth;
    await _prefs.setString(
      _kChatCount,
      jsonEncode({'count': count + 1, 'month': _monthKey(DateTime.now())}),
    );
  }

  Future<void> clearChatHistory() async {
    await _prefs.remove(_kChatHistory);
  }

  // ── Onboarding completion flag (per user, survives sign-out) ─────────────

  bool isOnboardingComplete(String userId) =>
      _prefs.getBool('${_kOnboardingDone}_$userId') ?? false;

  Future<void> setOnboardingComplete(String userId) =>
      _prefs.setBool('${_kOnboardingDone}_$userId', true);

  // ── Clear all (does NOT clear onboarding flag) ────────────────────────────

  Future<void> clearAll() async {
    await _prefs.remove(_kProfile);
    await _prefs.remove(_kScoreHistory);
    await _prefs.remove(_kCurrentMission);
    await _prefs.remove(_kMissionHistory);
    await _prefs.remove(_kChatHistory);
    await _prefs.remove(_kChatCount);
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  String _dateKey(DateTime dt) => dt.toIso8601String().substring(0, 10);
  String _monthKey(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}';
}
