import '../../../services/analytics_service.dart';
import '../../../services/auth_service.dart';
import '../../../services/financial_session.dart';
import '../../../services/local_storage_service.dart';
import '../../../services/supabase_service.dart';

class AuthRepository {
  AuthRepository({required this.session, required this.localStorage});

  final FinancialSession session;
  final LocalStorageService localStorage;

  Future<String> signInWithGoogle() async {
    try {
      final userId = await AuthService.instance.signInWithGoogle();
      session.userId = userId;

      await AnalyticsService.instance.identify(userId);
      await AnalyticsService.instance.signIn(userId: userId);

      if (!session.hasData) {
        await _pullFromSupabase(userId);
      }

      return userId;
    } on CancelledAuthException {
      rethrow;
    }
  }

  /// Called at cold start — restores existing session without re-authenticating.
  Future<String?> restoreSession() async {
    final userId = AuthService.instance.currentUserId;
    if (userId == null) return null;

    session.userId = userId;
    await AnalyticsService.instance.identify(userId);

    if (!session.hasData) {
      await _pullFromSupabase(userId);
    }

    return userId;
  }

  Future<void> signOut() async {
    await AuthService.instance.signOut();
    session.clear();
    await localStorage.clearAll();
  }

  Future<void> _pullFromSupabase(String userId) async {
    try {
      final profile = await SupabaseService.loadProfile(userId);
      if (profile == null) return;

      session.setProfile(profile);
      await localStorage.saveProfile(profile);
      // Backfill: Supabase profile found = onboarding was already completed
      if (!localStorage.isOnboardingComplete(userId)) {
        await localStorage.setOnboardingComplete(userId);
      }

      final mission = await SupabaseService.loadCurrentMission(userId);
      if (mission != null) {
        session.currentMission = mission;
        await localStorage.saveCurrentMission(mission);
        await localStorage.upsertMissionHistory(mission);
      }
    } catch (_) {}
  }
}

class CancelledAuthException implements Exception {
  const CancelledAuthException();
}
