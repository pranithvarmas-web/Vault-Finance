# Vault — Technical Architecture

## System Overview

```
┌─────────────────────────────────────────────┐
│              Flutter App (Android)           │
│  ┌──────────┐ ┌──────────┐ ┌─────────────┐  │
│  │Onboarding│ │Dashboard │ │  AI Chat    │  │
│  └────┬─────┘ └────┬─────┘ └──────┬──────┘  │
│       │            │              │          │
│  ┌────▼────────────▼──────────────▼──────┐  │
│  │           BLoC + Service Layer        │  │
│  │  AuthBloc | ChatBloc | OnboardingBloc │  │
│  │  SupabaseService | ClaudeService      │  │
│  │  AnalyticsService | LocalStorage      │  │
│  └──────┬──────────────────┬────────────┘  │
└─────────┼──────────────────┼───────────────┘
          │                  │
    ┌─────▼──────┐    ┌──────▼──────────────┐
    │  Supabase  │    │  Supabase Edge Fn   │
    │  Postgres  │    │  (claude-proxy)     │
    │  + Auth    │    └──────┬──────────────┘
    └────────────┘           │
                      ┌──────▼──────┐
                      │ Claude API  │
                      │   Haiku     │
                      └─────────────┘
```

## State Management

**Flutter BLoC** (feature-first module structure):
```
lib/modules/{feature}/
  bloc/        → {feature}_bloc.dart, _event.dart, _state.dart
  data/        → {feature}_repository.dart
  views/       → screens and widgets
```

Active BLoCs:
- `AuthBloc` — Google Sign-In flow
- `OnboardingBloc` — 8-step profile collection
- `HomeBloc` — tab + score state
- `ChatBloc` — AI chat messages, typing state, free tier gate
- `MissionsBloc` — current/past missions
- `ProfileBloc` — edit profile, score history

## Navigation

**Navigator 1.0** + `NavigationService` singleton + named routes:
```
Routes.splash       → SplashScreen
Routes.auth         → AuthScreen (Google Sign-In)
Routes.onboarding   → OnboardingScreen
Routes.home         → HomeScreen (4 tabs)
```
`NavigationService().pushAndClearStack(route)` — used after auth and onboarding.

## Dependency Injection

Static `Locator` class (`lib/core/locator.dart`):
```dart
Locator.session        // FinancialSession (in-memory user data)
Locator.localStorage   // SharedPreferences wrapper
Locator.auth           // AuthRepository
Locator.chat           // ChatRepository
// Supabase + Analytics initialized in Locator.init()
```

## Data Flow

### Cold Start / Session Restore
```
SplashScreen → AuthRepository.restoreSession()
  → if userId exists: pull from Supabase → FinancialSession
  → if session.hasData (city not empty): → Routes.home
  → if no data: → Routes.onboarding (complete profile)
  → if no userId: → Routes.auth
```

### Authentication
```
AuthScreen (Google Sign-In button)
  → GoogleSignIn.signIn() → ID token
  → supabase.auth.signInWithIdToken(provider: google, idToken)
  → AuthRepository.signInWithGoogle()
  → AnalyticsService.signIn()
  → if !session.hasData: pull from Supabase
  → Routes.home or Routes.onboarding
```

### Onboarding + Score
```
8 slider steps → FinancialProfile assembled
  → VaultScoreCalculator.calculate() (local, instant, no API)
  → save to Supabase (financial_profiles)
  → save to SharedPreferences
  → FinancialSession.setProfile()
  → Routes.home
```

Score formula:
```
Score = (savingsRate × 0.30) + (debtHealth × 0.25) + (emergencyFund × 0.25) + (expenseHealth × 0.20)
```
See `lib/core/utils/vault_score_calculator.dart`.

### AI Chat
```
User types message
  → ChatBloc checks free tier (≤3 msgs/month from SharedPreferences)
  → if limit: show LimitBanner
  → ClaudeService.sendMessage(allMessages, profile)
  → supabase.functions.invoke('claude-proxy', body: {messages, profile})
  → Edge Function → Claude Haiku → {content: string}
  → optimistic UI: user bubble shown immediately, typing indicator shown
  → response appended as assistant bubble
  → count incremented in SharedPreferences
```

## Services

### AuthService (`lib/services/auth_service.dart`)
- Google Sign-In via `google_sign_in` package
- `signInWithGoogle()` → calls `_googleSignIn.signIn()` → `signInWithIdToken` to Supabase
- `signOut()` → signs out of both Google and Supabase
- `currentUserId` → `supabase.auth.currentUser?.id`

### ClaudeService (`lib/services/claude_service.dart`)
- Singleton
- Calls `claude-proxy` Supabase Edge Function
- Never calls Anthropic API directly (key never in app binary)
- Passes full message history + financial profile

### AnalyticsService (`lib/services/analytics_service.dart`)
- Singleton wrapping PostHog
- 9 events: `app_open`, `sign_in`, `onboarding_complete`, `score_viewed`, `chat_message_sent`, `mission_completed`, `paywall_viewed`, `subscription_started`, `subscription_cancelled`
- Gracefully no-ops if `POSTHOG_API_KEY` is empty

### LocalStorageService (`lib/services/local_storage_service.dart`)
- SharedPreferences wrapper
- Stores: profile, current mission, mission history, chat history, chat count
- Chat count key: `vault_chat_count_v1` → `{'count': N, 'month': 'YYYY-MM'}`
- Resets automatically when month changes

### SupabaseService (`lib/services/supabase_service.dart`)
- Static methods for DB reads/writes
- `loadProfile(userId)` → `financial_profiles`
- `saveProfile(profile)` → upsert
- `loadCurrentMission(userId)` → `user_missions` JOIN `missions`
- `completeMission(missionId)` → update status

## Environment Variables (`.env`)

```
SUPABASE_URL=https://ederwlxghebafgmzappu.supabase.co
SUPABASE_ANON_KEY=eyJhb...
GOOGLE_WEB_CLIENT_ID=....apps.googleusercontent.com
POSTHOG_API_KEY=phc_...
POSTHOG_HOST=https://us.i.posthog.com
```

**Note:** `CLAUDE_API_KEY` is NOT in the Flutter app. It lives only in Supabase secrets (`supabase secrets set CLAUDE_API_KEY=...`).

## Supabase Edge Function: claude-proxy

File: `supabase/functions/claude-proxy/index.ts`

- Deployed with `--no-verify-jwt` (Supabase JWT validated by Flutter client before calling)
- Model: `claude-haiku-4-5-20251001`
- Secret: `CLAUDE_API_KEY` (set via Supabase CLI, NOT in code)
- Returns: `{ content: string }`
- After changing secret: must redeploy for changes to take effect

## Security

- Claude API key: only in Supabase secrets, never in app binary
- Supabase anon key: safe to expose (RLS enforced server-side)
- RLS: all tables locked to `auth.uid() = user_id`
- No bank account numbers or card details ever stored
- Financial data encrypted at rest by Supabase (AES-256)

## Folder Structure (actual)

```
vault/
  lib/
    main.dart
    app.dart
    core/
      constants/app_colors.dart, app_text_styles.dart
      theme/app_theme.dart
      utils/vault_score_calculator.dart, formatters.dart
      locator.dart
    models/
      financial_profile.dart
      vault_score.dart
      mission.dart
      chat_message.dart
    services/
      auth_service.dart
      supabase_service.dart
      claude_service.dart
      analytics_service.dart
      local_storage_service.dart
      financial_session.dart
      revenue_cat_service.dart   ← stub only, not wired up
    navigation/
      navigation_service.dart
      routes.dart
    modules/
      auth/
        bloc/auth_bloc.dart, auth_event.dart, auth_state.dart
        data/auth_repository.dart
        views/auth_screen.dart
      onboarding/
        bloc/ data/ views/
      home/
        bloc/ data/ views/
          tabs/score_tab.dart, missions_tab.dart, chat_tab.dart, profile_tab.dart
      chat/
        bloc/chat_bloc.dart, chat_event.dart, chat_state.dart
        data/chat_repository.dart
      missions/
        bloc/ data/ views/
      profile/
        bloc/ data/ views/
      splash/
        views/splash_screen.dart
  supabase/
    functions/
      claude-proxy/index.ts
  assets/
    icon/app_icon.png, app_icon_foreground.png
    fonts/Poppins-*.ttf
  docs/
  pubspec.yaml
  CLAUDE.md
  .env
```

## Android Build Requirements — CRITICAL

- **Kotlin version:** `2.1.0` in `android/settings.gradle.kts` — do NOT change
  - Reason: posthog_flutter 4.11.0 ships kotlin-stdlib 2.1.0. Kotlin 1.9.x can't read it. Kotlin 2.2.x removed kotlinOptions.
- **JVM target:** Java 17 in `android/app/build.gradle.kts`
  - `compileOptions { VERSION_17 }` + `kotlinOptions { jvmTarget = "17" }`
  - Do NOT add subprojects JVM override in `android/build.gradle.kts` (breaks posthog)
- **Min SDK:** 21
