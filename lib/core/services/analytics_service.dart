import 'package:posthog_flutter/posthog_flutter.dart';

class AnalyticsService {
  AnalyticsService._();
  static final AnalyticsService instance = AnalyticsService._();

  bool _ready = false;

  Future<void> init({required String apiKey, required String host}) async {
    if (apiKey.isEmpty) return; // gracefully skip if not configured
    try {
      final config = PostHogConfig(apiKey)
        ..host = host
        ..debug = false
        ..captureApplicationLifecycleEvents = false;
      await Posthog().setup(config);
      _ready = true;
    } catch (_) {}
  }

  // ── Identity ──────────────────────────────────────────────────────────────

  Future<void> identify(String userId, {String? email}) async {
    if (!_ready) return;
    try {
      final props = <String, Object>{};
      if (email != null) props['email'] = email;
      await Posthog().identify(
        userId: userId,
        userProperties: props.isEmpty ? null : props,
      );
    } catch (_) {}
  }

  // ── Core events ───────────────────────────────────────────────────────────

  Future<void> appOpen() => _capture('app_open');

  Future<void> onboardingComplete({required int vaultScore}) =>
      _capture('onboarding_complete', {'vault_score': vaultScore});

  Future<void> scoreViewed({required int vaultScore}) =>
      _capture('score_viewed', {'vault_score': vaultScore});

  Future<void> chatMessageSent({required int questionsLeft}) =>
      _capture('chat_message_sent', {'questions_left': questionsLeft});

  Future<void> missionCompleted({required String missionTitle}) =>
      _capture('mission_completed', {'mission_title': missionTitle});

  // Stubs — called when RevenueCat is wired up
  Future<void> paywallViewed({required String trigger}) =>
      _capture('paywall_viewed', {'trigger': trigger});

  Future<void> subscriptionStarted({required String tier}) =>
      _capture('subscription_started', {'tier': tier});

  Future<void> subscriptionCancelled({required String tier}) =>
      _capture('subscription_cancelled', {'tier': tier});

  Future<void> signIn({required String userId}) =>
      _capture('sign_in', {'user_id': userId});

  Future<void> signOut() async {
    await _capture('sign_out');
    if (_ready) {
      try {
        await Posthog().reset();
      } catch (_) {}
    }
  }

  // ── Internal ──────────────────────────────────────────────────────────────

  Future<void> _capture(String event, [Map<String, Object>? props]) async {
    if (!_ready) return;
    try {
      await Posthog().capture(eventName: event, properties: props);
    } catch (_) {}
  }
}
