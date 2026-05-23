# Vault — Build Plan

## Phase Status

| Phase | Status | Description |
|---|---|---|
| Phase 1 | ✅ COMPLETE | Flutter MVP — onboarding, score, missions, local persistence, Supabase sync |
| Phase 2 | ✅ COMPLETE + WORKING | Google Sign-In, Claude AI chat, PostHog analytics, app icon |
| Phase 3 | ⬜ NOT STARTED | RevenueCat paywall, missions content, Play Store |

---

## Phase 1 — Flutter MVP ✅ COMPLETE

- [x] Project setup, design system, Poppins fonts
- [x] Data models: `FinancialProfile`, `VaultScore`, `Mission`, `ChatMessage`
- [x] `VaultScoreCalculator` — pure math, 4 components, local + instant
- [x] Onboarding — 8 steps (income, expenses, savings, debt, EMI, city, job, tax regime)
- [x] Home screen — 4 tabs (Score, Missions, Chat, Profile)
- [x] Vault Score screen — animated ring, 4 component bars, net worth
- [x] Gap detail sheet — ₹ impact, leaking/missing categories
- [x] Score explanation modal
- [x] Missions screen — current mission, steps checklist, mark complete, past missions list
- [x] Profile screen — view/edit inputs, score history chart (local)
- [x] Local persistence (`LocalStorageService` via SharedPreferences)
- [x] Supabase data sync (`SupabaseService`) — financial_profiles, user_missions
- [x] BLoC state management (feature-first modules)

---

## Phase 2 — Auth + AI + Analytics ✅ COMPLETE + WORKING

- [x] Google Sign-In (replaced email OTP)
  - `google_sign_in: ^6.2.1`
  - `google-services.json` from Firebase (required for Android SDK)
  - Web OAuth client ID in `.env` as `GOOGLE_WEB_CLIENT_ID`
  - Supabase `signInWithIdToken` flow
  - See `docs/GOOGLE_SIGNIN_SETUP.md` for full setup
- [x] Splash screen — session restore on cold start
- [x] Claude AI chat — working end-to-end
  - Supabase Edge Function `claude-proxy` (model: `claude-haiku-4-5-20251001`)
  - System prompt injects financial profile
  - Free gate: 3 messages/month (SharedPreferences)
  - Animated typing indicator, suggested questions, limit banner
- [x] PostHog analytics — 9 core events
- [x] App icon — navy + gold shield with V (Android all densities + adaptive)
- [x] Package name: `com.finance.vault`

---

## Phase 3 — Monetisation + Launch ⬜ NOT STARTED

### Priority order:

**1. Populate missions content**
- [ ] Add 15-20 mission templates to `missions` table in Supabase
- [ ] Categories: savings, debt, emergency_fund, expenses, tax
- [ ] Each: title, description, steps (jsonb array), estimated_saving (₹)

**2. RevenueCat paywall**
- [ ] Create Google Play Developer account (₹2,100 one-time)
- [ ] Set up subscriptions: `vault_pro_monthly` (₹149) + `vault_elite_monthly` (₹499)
- [ ] Create RevenueCat account → connect Play Console
- [ ] Wire up `purchases_flutter` (already in pubspec)
- [ ] Build paywall screen — feature comparison + CTA
- [ ] Gate chat beyond 3 msgs/month behind Pro

**3. Play Store submission**
- [ ] Create release keystore (`vault-release.jks`)
- [ ] Add release SHA-1 to Google Cloud Console + Firebase
- [ ] `flutter build appbundle --release`
- [ ] Store listing: screenshots, description, icon
- [ ] Submit for review (3–7 days)

**4. Push notifications**
- [ ] Firebase Cloud Messaging (FCM) — already have Firebase project
- [ ] Weekly mission reminder
- [ ] Score improvement alert

---

## Future (Post-launch)

- [ ] Salary negotiation scripts (Claude-powered, Pro feature)
- [ ] Tax action explainer (old vs new regime, 80C, HRA)
- [ ] Vault Score sharing card (WhatsApp/LinkedIn — viral loop)
- [ ] Referral program (share link = 1 month Pro free for both)
- [ ] iOS icon + App Store submission
- [ ] UK/AU/US expansion (add rows to lookup tables, no code rewrite)

---

## Cost Summary (actual)

| Item | Cost |
|---|---|
| Supabase free tier | ₹0/month |
| PostHog free tier | ₹0/month |
| Claude API (~100 users × 3 msgs) | ~₹35/month |
| Anthropic credits | $5 added May 2026 |
| Firebase free tier | ₹0/month |
| RevenueCat (under $2.5K MRR) | ₹0/month |
| Google Play Developer | ₹2,100 one-time |

**Revenue at 100 Pro users: ₹14,900/month**
