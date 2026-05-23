# Vault — AI Personal CFO

Your personal financial advisor, built for India's middle class. Rich people have wealth managers. Everyone else has Vault.

---

## What it does

- **Vault Score** — instant financial health score (0–100) computed from 8 inputs. No AI call, no internet required.
- **Weekly Missions** — one actionable task per week based on your biggest financial gap (low savings, high debt, no emergency fund, high expenses).
- **CFO Chat** — ask anything about your money. Claude AI answers with full context of your actual financial profile.
- **Profile** — tracks income, expenses, savings, debt, EMI, city, job, and tax regime.

---

## Tech Stack

| Layer | Tool |
|---|---|
| Mobile | Flutter (Dart) — Android first |
| Backend | Supabase (Postgres + Auth + Realtime) |
| AI | Claude API via Supabase Edge Function |
| Analytics | PostHog |
| Payments | RevenueCat (coming soon) |

---

## Project Structure

```
lib/
  main.dart                  # Entry point
  app.dart                   # MaterialApp + Navigator setup
  core/
    constants/               # AppColors, AppTextStyles
    utils/                   # VaultScoreCalculator, Formatters
  models/                    # FinancialProfile, VaultScore, Mission, ChatMessage
  services/                  # AuthService, SupabaseService, ClaudeService, LocalStorageService
  navigation/                # NavigationService, Routes
  modules/
    splash/                  # Launch screen with session restore
    auth/                    # Google Sign-In (BLoC)
    onboarding/              # 8-step profile setup (BLoC)
    home/                    # Dashboard tabs: Score, Missions, Chat, Profile (BLoC)
```

---

## Architecture

- **BLoC** for all state management (flutter_bloc)
- **Navigator 1.0** with a singleton NavigationService
- **Local-first**: all data written to SharedPreferences first, Supabase synced best-effort
- **Vault Score = pure math**: computed instantly from 4 formulas, no API call
- **Claude API = last mile only**: called for chat and explanations only

### Vault Score formula
```
Score = (savingsRate × 30) + (debtHealth × 25) + (emergencyFund × 25) + (expenseHealth × 20)
```

---

## Running the project

### Prerequisites
- Flutter 3.x
- Android Studio or VS Code
- Supabase project
- Google Cloud OAuth credentials (Web + Android)
- Anthropic API key (for CFO chat)

### Setup

1. Clone the repo
```bash
git clone https://github.com/your-username/vault.git
cd vault
```

2. Install dependencies
```bash
flutter pub get
```

3. Create a `.env` file in the root (never commit this):
```
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_anon_key
GOOGLE_WEB_CLIENT_ID=your_web_oauth_client_id
POSTHOG_KEY=your_posthog_key
POSTHOG_HOST=https://us.i.posthog.com
```

4. Add `android/app/google-services.json` from your Firebase project

5. Run
```bash
flutter run
```

---

## Supabase Setup

### Tables
- `financial_profiles` — one row per user (upsert on user_id)
- `missions` — admin-populated mission templates
- `user_missions` — per-user mission assignments

### Edge Function
Deploy the Claude proxy:
```bash
supabase functions deploy claude-proxy --project-ref your_project_ref
supabase secrets set CLAUDE_API_KEY=your_anthropic_key --project-ref your_project_ref
```

---

## Design System

Dark navy theme with gold accent.

| Token | Value |
|---|---|
| Background | `#0A0E1A` |
| Card | `#1C2537` |
| Gold | `#F5A623` |
| Success | `#00C48C` |
| Danger | `#FF6B6B` |

---

## Build Status

| Phase | Status |
|---|---|
| Phase 1 — Foundation | Complete |
| Phase 2 — Core product | Complete |
| Phase 3 — Growth | In progress |

Phase 3 includes: RevenueCat paywall, push notifications, score sharing card, Play Store release.
