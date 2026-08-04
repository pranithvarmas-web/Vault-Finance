import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/financial_session.dart';
import '../../../../shared/data/datasources/local_storage_service.dart';
import '../../../../shared/data/datasources/supabase_service.dart';
import '../../../../shared/domain/entities/financial_profile.dart';
import '../../domain/repositories/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl(this._session, this._localStorage, this._analytics);

  final FinancialSession _session;
  final LocalStorageService _localStorage;
  final AnalyticsService _analytics;

  @override
  Future<void> saveProfile(SaveProfileParams params) async {
    final profile = FinancialProfile(
      id: _session.profile?.id, // preserve existing DB id on edit
      userId: _session.userId ?? 'local',
      monthlyIncome: params.income,
      monthlyExpenses: params.expenses,
      totalSavings: params.savings,
      totalDebt: params.debt,
      monthlyEmi: params.emi,
      city: params.city,
      jobTitle: params.jobTitle,
      taxRegime: params.taxRegime,
    );

    // Compute score + gaps in memory, then write locally first (source of truth)
    _session.setProfile(profile);
    await _localStorage.saveProfile(profile);

    if (_session.userId != null) {
      await _localStorage.setOnboardingComplete(_session.userId!);
    }

    _analytics.onboardingComplete(
      vaultScore: _session.score?.score.round() ?? 0,
    );

    // Best-effort Supabase sync (user_id unique constraint handles upsert)
    if (_session.userId != null) {
      try {
        final saved = await SupabaseService.saveProfile(
          profile,
          vaultScore: _session.score?.score.round(),
        );
        final withId = profile.copyWith(id: saved.id);
        _session.setProfile(withId);
        await _localStorage.saveProfile(withId);
      } catch (_) {
        // Supabase unavailable — local write already succeeded
      }
    }
  }
}
