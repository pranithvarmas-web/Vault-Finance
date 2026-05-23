# Vault — AI Personal CFO App

## What this project is
Vault is a Flutter mobile app that acts as an AI-powered personal financial advisor for India's middle class. The core insight: rich people have wealth managers — everyone else has generic budgeting apps. Vault bridges that gap.

## Tech Stack
| Tool | Role |
|---|---|
| Flutter (Dart) | Cross-platform mobile (Android-first, then iOS) |
| Supabase | Auth + Postgres DB + Realtime + Storage |
| Claude API | AI CFO chat, salary negotiation scripts, tax explanations |
| RevenueCat | Subscription paywall (Free / Pro / Elite) |
| PostHog | Analytics + funnel tracking |

## Project Structure
```
lib/
  main.dart              # Entry point — initializes Supabase, runs App
  app.dart               # MaterialApp + GoRouter setup
  core/
    constants/
      app_colors.dart    # All colors — dark navy theme with gold accent
      app_text_styles.dart
    theme/
      app_theme.dart     # ThemeData
    utils/
      vault_score_calculator.dart  # Pure math, NO AI
      formatters.dart    # Currency, % formatters
  models/
    financial_profile.dart  # 8 onboarding inputs
    vault_score.dart        # Computed score + breakdown
    mission.dart            # Weekly mission
  services/
    supabase_service.dart   # DB reads/writes
    auth_service.dart       # Supabase Auth
    claude_service.dart     # Claude API calls (chat + scripts)
    revenue_cat_service.dart
  screens/
    splash/
    onboarding/            # 8-step slider flow
    auth/
    home/                  # Main dashboard
    chat/                  # AI CFO chat
    missions/
    profile/
    paywall/
  widgets/
    common/               # VaultButton, VaultCard, ScoreRing
    onboarding/           # SliderStep, ProgressBar
```

## Key Architecture Decisions

### Vault Score = Pure Math (not AI)
The score is calculated locally using 4 formulas on the 8 user inputs. No API call, instant, offline-capable.
```
Score = (savingsRate × 0.30) + (debtHealth × 0.25) + (emergencyFund × 0.25) + (expenseHealth × 0.20)
```
See `lib/core/utils/vault_score_calculator.dart` for full implementation.

### Claude API = Last Mile Only
Claude is called only for:
1. Free-form CFO chat (user asks a question)
2. Salary negotiation script generation
3. Tax action explanation in plain language
This keeps AI cost ~₹7/user/month at 100 users.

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

RevenueCat handles all billing. See `lib/services/revenue_cat_service.dart`.

## Design System
Dark navy theme. See `docs/DESIGN_SYSTEM.md` and `lib/core/constants/app_colors.dart`.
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
Set up Supabase env vars in `.env` before running (see `docs/ARCHITECTURE.md`).

## Current Build Phase
**Phase 1 — MVP Foundation**
- [x] Project structure
- [x] Design systemm
- [x] Data models
- [ ] Supabase auth
- [ ] Onboarding flow (8-step)
- [ ] Vault Score screen
- [ ] Weekly missions
- [ ] RevenueCat paywall

## Docs
- `docs/PRD.md` — Full product requirements
- `docs/ARCHITECTURE.md` — Technical architecture
- `docs/SUPABASE_SCHEMA.md` — Database schema
- `docs/DESIGN_SYSTEM.md` — UI/UX design system
- `docs/BUILD_PLAN.md` — Phase-by-phase build plan
