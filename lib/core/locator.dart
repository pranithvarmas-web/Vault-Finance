import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../modules/auth/data/auth_repository.dart';
import '../modules/chat/data/chat_repository.dart';
import '../modules/home/data/home_repository.dart';
import '../modules/missions/data/missions_repository.dart';
import '../modules/onboarding/data/onboarding_repository.dart';
import '../services/analytics_service.dart';
import '../services/auth_service.dart';
import '../services/financial_session.dart';
import '../services/local_storage_service.dart';

class Locator {
  Locator._();

  static late LocalStorageService localStorage;
  static late FinancialSession session;
  static late AuthRepository auth;
  static late OnboardingRepository onboarding;
  static late HomeRepository home;
  static late MissionsRepository missions;
  static late ChatRepository chat;

  static Future<void> init() async {
    // 1. Load environment variables
    await dotenv.load();

    // 2. Initialize analytics (gracefully skipped if key not set)
    await AnalyticsService.instance.init(
      apiKey: dotenv.env['POSTHOG_KEY'] ?? '',
      host: dotenv.env['POSTHOG_HOST'] ?? 'https://us.i.posthog.com',
    );

    // 3. Initialize Supabase
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
    );

    // 4. Local storage
    final prefs = await SharedPreferences.getInstance();
    localStorage = LocalStorageService(prefs);
    session = FinancialSession.instance;

    // 5. Restore local profile on cold start
    final saved = localStorage.loadProfile();
    if (saved != null) {
      session.setProfile(saved);
      session.currentMission = localStorage.loadCurrentMission();
    }

    // 6. Repositories
    auth = AuthRepository(session: session, localStorage: localStorage);
    onboarding = OnboardingRepository(session: session, localStorage: localStorage);
    home = HomeRepository(session: session, localStorage: localStorage);
    missions = MissionsRepository(session: session, localStorage: localStorage);
    chat = ChatRepository(session: session, localStorage: localStorage);
  }

  static Future<void> signOut() async {
    await AnalyticsService.instance.signOut(); // fires sign_out + resets identity
    await AuthService.instance.signOut();
    session.clear();
    await localStorage.clearAll();
  }
}
