import '../../../models/financial_profile.dart';
import '../../../services/analytics_service.dart';
import '../../../services/financial_session.dart';
import '../../../services/local_storage_service.dart';
import '../../../services/supabase_service.dart';

class OnboardingRepository {
  OnboardingRepository({
    required this.session,
    required this.localStorage,
  });

  final FinancialSession session;
  final LocalStorageService localStorage;

  Future<void> saveProfile({
    required double income,
    required double expenses,
    required double savings,
    required double debt,
    required double emi,
    required String city,
    required String jobTitle,
    required String taxRegime,
  }) async {
    final profile = FinancialProfile(
      id: session.profile?.id, // preserve existing DB id on edit
      userId: session.userId ?? 'local',
      monthlyIncome: income,
      monthlyExpenses: expenses,
      totalSavings: savings,
      totalDebt: debt,
      monthlyEmi: emi,
      city: city,
      jobTitle: jobTitle,
      taxRegime: taxRegime,
    );

    // Compute score + gaps in memory
    session.setProfile(profile);
    // Write locally first — source of truth
    await localStorage.saveProfile(profile);

    if (session.userId != null) {
      await localStorage.setOnboardingComplete(session.userId!);
    }

    AnalyticsService.instance.onboardingComplete(
      vaultScore: session.score?.score.round() ?? 0,
    );

    // Best-effort Supabase sync (user_id unique constraint handles upsert)
    if (session.userId != null) {
      try {
        final saved = await SupabaseService.saveProfile(
          profile,
          vaultScore: session.score?.score.round(),
        );
        // Update session + local with the DB-generated id
        final withId = profile.copyWith(id: saved.id);
        session.setProfile(withId);
        await localStorage.saveProfile(withId);
      } catch (_) {
        // Supabase unavailable — local write already succeeded
      }
    }
  }
}
