import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/financial_session.dart';
import '../../../../shared/data/datasources/local_storage_service.dart';
import '../../../../shared/data/datasources/supabase_service.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._remote,
    this._session,
    this._analytics,
    this._localStorage,
  );

  final AuthRemoteDataSource _remote;
  final FinancialSession _session;
  final AnalyticsService _analytics;
  final LocalStorageService _localStorage;

  @override
  Future<AuthUser> signInWithGoogle() async {
    final user = await _remote.signInWithGoogle();
    _session.userId = user.id;

    await _analytics.identify(user.id, email: user.email);
    await _analytics.signIn(userId: user.id);

    if (!_session.hasData) {
      await _pullFromSupabase(user.id);
    }
    return user;
  }

  @override
  Future<AuthUser?> restoreSession() async {
    final user = _remote.currentUser;
    if (user == null) return null;

    _session.userId = user.id;
    await _analytics.identify(user.id, email: user.email);

    if (!_session.hasData) {
      await _pullFromSupabase(user.id);
    }
    return user;
  }

  @override
  Future<void> signOut() async {
    await _analytics.signOut();
    await _remote.signOut();
    _session.clear();
    await _localStorage.clearAll();
  }

  /// TRANSITIONAL: pulls the profile + current mission via the legacy static
  /// [SupabaseService]. Moves to profile/mission datasources when those
  /// features are migrated.
  Future<void> _pullFromSupabase(String userId) async {
    try {
      final profile = await SupabaseService.loadProfile(userId);
      if (profile == null) return;

      _session.setProfile(profile);
      await _localStorage.saveProfile(profile);
      if (!_localStorage.isOnboardingComplete(userId)) {
        await _localStorage.setOnboardingComplete(userId);
      }

      final mission = await SupabaseService.loadCurrentMission(userId);
      if (mission != null) {
        _session.currentMission = mission;
        await _localStorage.saveCurrentMission(mission);
        await _localStorage.upsertMissionHistory(mission);
      }
    } catch (_) {
      // Best-effort — offline sign-in still succeeds with local data.
    }
  }
}
