# Vault — AI Personal CFO App

## What this project is
Vault is a Flutter mobile app that acts as an AI-powered personal financial advisor for India's middle class. The core insight: rich people have wealth managers — everyone else has generic budgeting apps. Vault bridges that gap.

## Tech Stack
| Tool | Role |
|---|---|
| Flutter (Dart) | Cross-platform mobile (Android-first, then iOS) |
| flutter_bloc | State management (one bloc per feature) |
| get_it | Dependency injection (manual composition root) |
| Supabase | Auth (Google) + Postgres DB + Edge Functions |
| Claude API | AI CFO chat — called server-side via a Supabase Edge Function |
| PostHog | Analytics + funnel tracking |
| RevenueCat | Subscription paywall (Free / Pro / Elite) — *planned, not yet wired* |

## Architecture — Clean Architecture (feature-first)

Every feature is split into three layers, with dependencies pointing **inward**:
`presentation → domain ← data`.

- **domain/** — pure Dart. Entities (`Equatable`, no serialization), abstract repository *interfaces*, and use cases (`UseCase<T, Params>`, one class per operation). No Flutter, no I/O.
- **data/** — models (extend the entities, add JSON/Supabase mapping), datasources (Supabase / SharedPreferences / the Claude edge function), and repository *implementations*.
- **presentation/** — `flutter_bloc` blocs (bloc + event + state), reusable `components/`, and `views/`.

**Shared kernel** (`lib/shared/`): entities, models, and the score calculator used by more than one feature (profile, score, mission, gaps) live here instead of being owned by a single feature.

**Dependency injection** — `get_it`, wired by hand in [`lib/core/di/injection.dart`](lib/core/di/injection.dart). `bootstrap()` loads env, initializes analytics/Supabase/local storage, restores the session, then registers the object graph. Resolve from `getIt` only at composition roots (routes, splash, the sign-out button); everything else uses constructor injection.
> **Why manual DI (not `injectable` codegen):** `build_runner` can't run under this project's Dart SDK (3.10) — a transitive dependency (`objective_c`) ships a native build hook that `dart compile` rejects. Switching to `@injectable` annotations later is mechanical; the layers don't change.

**Error handling** — the data layer throws (`AppException` and subtypes in `core/error/`); blocs catch and map to states. No `Either`/`fpdart`.

**Navigation** — `onGenerateRoute` in [`navigation/routes.dart`](lib/navigation/routes.dart) plus a global `NavigationService` (no GoRouter).

## Project Structure
```
lib/
  main.dart                    # Entry point → bootstrap() then runApp(VaultApp)
  app.dart                     # MaterialApp + onGenerateRoute
  core/                        # cross-cutting, feature-agnostic
    constants/                 # app_colors, app_text_styles, app_font
    theme/                     # app_theme (dark navy)
    di/injection.dart          # get_it composition root + bootstrap()
    error/exceptions.dart      # AppException, CancelledAuthException, AuthException
    usecase/usecase.dart       # UseCase<T, Params> base + NoParams
    services/                  # app-wide singletons
      analytics_service.dart   #   PostHog wrapper
      financial_session.dart   #   in-memory session cache (profile/score/gaps/mission)
    utils/formatters.dart      # ₹ / % formatting
  shared/                      # shared kernel (cross-feature)
    domain/
      entities/                # FinancialProfile, VaultScore, Mission, FinancialGap
      services/                #   vault_score_calculator.dart — pure math, NO AI
    data/
      models/                  # *Model — serialization, extend the entities
      datasources/             # local_storage_service, supabase_service
  features/                    # one folder per feature, each 3-layered
    <feature>/
      data/{datasources,models,repositories}
      domain/{entities,repositories,usecases}
      presentation/{bloc,components,views}
  #   features: auth · onboarding · dashboard · missions · chat · splash
  navigation/                  # routes.dart (onGenerateRoute) + navigation_service.dart
```

The dashboard "home" shell (`features/dashboard`) hosts the bottom-nav tabs and composes the `missions` and `chat` tabs from their own features.

## Key Architecture Decisions

### Vault Score = Pure Math (not AI)
The score is calculated locally using 4 formulas on the 8 user inputs. No API call, instant, offline-capable.
```
Score = (savingsRate × 0.30) + (debtHealth × 0.25) + (emergencyFund × 0.25) + (expenseHealth × 0.20)
```
See [`lib/shared/domain/services/vault_score_calculator.dart`](lib/shared/domain/services/vault_score_calculator.dart) for the full implementation (score, gaps, and weekly-mission generation).

### Claude API = Last Mile Only
The Claude API key lives **server-side** in the `claude-proxy` Supabase Edge Function ([`supabase/functions/claude-proxy/`](supabase/functions/claude-proxy/index.ts)); the client calls it through [`features/chat/data/datasources/claude_remote_data_source.dart`](lib/features/chat/data/datasources/claude_remote_data_source.dart). Currently only free-form CFO chat is wired. Planned (not yet built): salary-negotiation script generation and plain-language tax explanations. Keeping AI to the last mile targets ~₹7/user/month at 100 users.

### Country-aware from Day 1
Every DB record has a `country` column. Tax rules, salary benchmarks, and mission content are stored per-country. India launches first. Adding UK/AU/US = adding rows to lookup tables, not rewriting code.

## Supabase Setup
See `docs/SUPABASE_SCHEMA.md` for all table definitions and RLS policies.

## Pricing Tiers
| Tier | India | Global |
|---|---|---|
| Free | ₹0 | $0 |
| Pro | ₹149/month | $4.99/month |
| Elite | ₹499/month | $14.99/month |

RevenueCat will handle billing (paywall not yet implemented — `purchases_flutter` is a dependency but unused; `AnalyticsService` has the subscription event stubs).

## Design System
Dark navy theme. See `docs/DESIGN_SYSTEM.md` and [`lib/core/constants/app_colors.dart`](lib/core/constants/app_colors.dart).
- Background: `#0A0E1A`
- Card: `#1C2537`
- Gold accent: `#F5A623`
- Success green: `#00C48C`
- Danger red: `#FF6B6B`

## Running the project
```bash
flutter pub get
flutter run
```
`main()` calls `bootstrap()` (in `core/di/injection.dart`), which loads `.env`, initializes Supabase/PostHog/local storage, and registers the DI graph. Set up env vars in `.env` before running (see `docs/ARCHITECTURE.md`).

## Current Build Phase
**Phase 1 — MVP Foundation**
- [x] Clean-architecture project structure
- [x] Design system
- [x] Domain entities + data models
- [x] Google sign-in (Supabase auth)
- [x] Onboarding flow (8-step)
- [x] Vault Score screen
- [x] Weekly missions
- [x] AI CFO chat (Claude via edge function)
- [ ] RevenueCat paywall (not started)
- [ ] Salary-negotiation + tax-explainer AI features (not started)
- [ ] Unit tests (VaultScoreCalculator, mappers) — none yet

## Docs
- `docs/PRD.md` — Full product requirements
- `docs/ARCHITECTURE.md` — Technical architecture
- `docs/SUPABASE_SCHEMA.md` — Database schema
- `docs/DESIGN_SYSTEM.md` — UI/UX design system
- `docs/BUILD_PLAN.md` — Phase-by-phase build plan
