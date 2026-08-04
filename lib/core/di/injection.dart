import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/restore_session.dart';
import '../../features/auth/domain/usecases/sign_in_with_google.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/chat/data/datasources/claude_remote_data_source.dart';
import '../../features/chat/data/repositories/chat_repository_impl.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/presentation/bloc/chat_bloc.dart';
import '../../features/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../features/dashboard/domain/repositories/dashboard_repository.dart';
import '../../features/dashboard/domain/usecases/load_dashboard.dart';
import '../../features/dashboard/presentation/bloc/home_bloc.dart';
import '../../features/missions/data/repositories/missions_repository_impl.dart';
import '../../features/missions/domain/repositories/missions_repository.dart';
import '../../features/missions/domain/usecases/complete_mission.dart';
import '../../features/missions/domain/usecases/get_current_mission.dart';
import '../../features/missions/domain/usecases/load_past_missions.dart';
import '../../features/missions/presentation/bloc/missions_bloc.dart';
import '../../features/onboarding/data/repositories/onboarding_repository_impl.dart';
import '../../features/onboarding/domain/repositories/onboarding_repository.dart';
import '../../features/onboarding/domain/usecases/save_profile.dart';
import '../../features/onboarding/presentation/bloc/onboarding_bloc.dart';
import '../../shared/data/datasources/local_storage_service.dart';
import '../services/analytics_service.dart';
import '../services/financial_session.dart';

/// Global service locator. Prefer constructor injection; resolve from [getIt]
/// only at composition roots (routes, splash, the sign-out button).
final GetIt getIt = GetIt.instance;

/// Full app startup: env, analytics, Supabase, local storage, session restore,
/// then dependency-injection registration. Call once from `main()`.
///
/// Wired by hand (not injectable codegen): `build_runner` can't run under this
/// project's Dart SDK (3.10) because a transitive dependency (`objective_c`)
/// ships a native build hook. Swapping to generated `@injectable` wiring later
/// changes none of the layers.
Future<void> bootstrap() async {
  await dotenv.load();

  await AnalyticsService.instance.init(
    apiKey: dotenv.env['POSTHOG_KEY'] ?? '',
    host: dotenv.env['POSTHOG_HOST'] ?? 'https://us.i.posthog.com',
  );

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  final prefs = await SharedPreferences.getInstance();
  final localStorage = LocalStorageService(prefs);
  final session = FinancialSession.instance;

  // Restore local profile on cold start
  final saved = localStorage.loadProfile();
  if (saved != null) {
    session.setProfile(saved);
    session.currentMission = localStorage.loadCurrentMission();
  }

  _registerDependencies(localStorage, session);
}

void _registerDependencies(
  LocalStorageService localStorage,
  FinancialSession session,
) {
  getIt
    // ── External clients & app-wide singletons ────────────────────────────────
    ..registerLazySingleton<SupabaseClient>(() => Supabase.instance.client)
    ..registerLazySingleton<GoogleSignIn>(
      () => GoogleSignIn(serverClientId: dotenv.env['GOOGLE_WEB_CLIENT_ID']),
    )
    ..registerLazySingleton<FinancialSession>(() => session)
    ..registerLazySingleton<AnalyticsService>(() => AnalyticsService.instance)
    ..registerLazySingleton<LocalStorageService>(() => localStorage)
    // ── Auth feature ──────────────────────────────────────────────────────────
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSource(getIt(), getIt()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(getIt(), getIt(), getIt(), getIt()),
    )
    ..registerFactory<SignInWithGoogle>(() => SignInWithGoogle(getIt()))
    ..registerFactory<RestoreSession>(() => RestoreSession(getIt()))
    ..registerFactory<SignOut>(() => SignOut(getIt()))
    ..registerFactory<AuthBloc>(() => AuthBloc(getIt()))
    // ── Onboarding feature ──────────────────────────────────────────────────
    ..registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepositoryImpl(getIt(), getIt(), getIt()),
    )
    ..registerFactory<SaveProfile>(() => SaveProfile(getIt()))
    ..registerFactory<OnboardingBloc>(() => OnboardingBloc(getIt(), getIt()))
    // ── Dashboard feature ─────────────────────────────────────────────────────
    ..registerLazySingleton<DashboardRepository>(
      () => DashboardRepositoryImpl(getIt(), getIt()),
    )
    ..registerFactory<LoadDashboard>(() => LoadDashboard(getIt()))
    ..registerFactory<HomeBloc>(() => HomeBloc(getIt()))
    // ── Missions feature ──────────────────────────────────────────────────────
    ..registerLazySingleton<MissionsRepository>(
      () => MissionsRepositoryImpl(getIt(), getIt(), getIt()),
    )
    ..registerFactory<GetCurrentMission>(() => GetCurrentMission(getIt()))
    ..registerFactory<CompleteMission>(() => CompleteMission(getIt()))
    ..registerFactory<LoadPastMissions>(() => LoadPastMissions(getIt()))
    ..registerFactory<MissionsBloc>(
      () => MissionsBloc(getIt(), getIt(), getIt()),
    )
    // ── Chat feature ──────────────────────────────────────────────────────────
    ..registerLazySingleton<ClaudeRemoteDataSource>(
      () => ClaudeRemoteDataSource(getIt()),
    )
    ..registerLazySingleton<ChatRepository>(
      () => ChatRepositoryImpl(getIt(), getIt(), getIt(), getIt()),
    )
    ..registerFactory<ChatBloc>(() => ChatBloc(getIt()));
}
