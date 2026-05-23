# Vault — Product Requirements Document

## Problem Statement
India has ~400 million middle class individuals earning ₹5–30 LPA. They face:
- Salary growth of 0.4% CAGR while food prices rose 80% in 10 years
- No access to financial advisors (₹5,000+/hour, unaffordable)
- Generic budgeting apps (YNAB, Mint) that track but never advise
- Tax decisions made too late, costing ₹20,000–₹50,000/year in missed savings
- No benchmark for "am I doing well financially vs my peers?"

**The advice gap:** Rich people have a personal CFO fighting for their future. Middle class people have a spreadsheet and anxiety.

Vault is the third option — an AI CFO that knows your actual numbers and tells you what to do, not just what happened.

---

## Target User
**Primary:** Salaried professional, 24–40 years old, ₹6–25 LPA, living in a Tier 1 or Tier 2 Indian city.
- IT engineers, bank employees, teachers, nurses, mid-level managers
- Earning enough to save, but not saving optimally
- Financially stressed but won't admit it
- Uses apps for everything — comfortable paying ₹149/month for value

**Secondary (global):** Same archetype in UK (£30–60K), Australia (AUD 60–120K), USA ($50–100K).

---

## Core Features

### MVP (Phase 1)

#### 1. Onboarding — Financial Profile (8 inputs, <3 minutes)
Collected via slider + picker UI — no typing.
| Input | Type | Example |
|---|---|---|
| Monthly take-home pay | Slider | ₹60,000 |
| Monthly expenses | Slider | ₹35,000 |
| Total savings | Slider | ₹1,50,000 |
| Total debt | Slider | ₹5,00,000 |
| Monthly EMI | Slider | ₹15,000 |
| City | Dropdown | Bangalore |
| Job title | Picker | Software Engineer |
| Tax regime | Toggle | New Regime |

#### 2. Vault Score (0–100)
A single financial health number computed from the 4 formulas below. Shown as an animated ring on the home screen.

**Formula:**
```
savingsRate     = monthlySavings / monthlyIncome          (capped 0–1)
debtHealth      = 1 - (totalDebt / (income × 12))        (capped 0–1)
emergencyFund   = savings / (expenses × 6)                (capped 0–1)
expenseHealth   = 1 - (expenses / income)                 (capped 0–1)

vaultScore = (savingsRate × 30) + (debtHealth × 25) + (emergencyFund × 25) + (expenseHealth × 20)
```

**Score bands:**
| Range | Label | Color |
|---|---|---|
| 0–30 | Critical | Red `#FF6B6B` |
| 31–50 | Struggling | Orange `#FF9F43` |
| 51–70 | Building | Yellow `#F5A623` |
| 71–85 | Stable | Blue `#4A90D9` |
| 86–100 | Thriving | Green `#00C48C` |

#### 3. Wealth Gaps Dashboard
3 sections, each generated from the financial profile:
- **Leaking:** What's costing you unnecessarily (high expense ratio, missed employer match)
- **Missing:** Accounts/benefits not being used (NPS, PPF, tax deductions)
- **This week's action:** One ranked item to fix, with estimated ₹ impact

#### 4. Weekly Financial Mission
One specific, completable task per week. Assigned based on biggest gap. Examples:
- "Call your bank and ask to waive annual credit card fee. Saves ₹1,500/year."
- "Move ₹5,000 to a liquid fund this week. You're earning 3.5% less than you should be."
- "Submit your HRA declaration to HR before March 31. Saves ₹18,000 in tax."

#### 5. Net Worth Tracker
Weekly auto-calculated snapshot:
```
netWorth = totalSavings - totalDebt
```
Trend chart (line graph) showing 12-week history.

### Growth Features (Phase 2)

#### 6. AI CFO Chat
Free-form conversation with Claude API. The system prompt includes the user's full financial profile so every answer is personalised. Not generic advice — YOUR answer.

**System prompt structure:**
```
You are the user's personal CFO. Their financial profile:
- Monthly income: ₹{income}
- Monthly expenses: ₹{expenses}
- Savings: ₹{savings}
- Debt: ₹{debt}
- EMI: ₹{emi}
- City: {city}
- Job: {jobTitle}
- Tax regime: {taxRegime}
- Vault Score: {score}/100

Answer their question as their personal advisor. Be specific, actionable, and use their exact numbers.
```

#### 7. Salary Negotiation Coach
User inputs: current CTC, years of experience, company name/type, role, city.
Claude generates: the exact number to ask for, the script to say it, and 3 responses to pushback.

#### 8. Tax Strategy (Proactive)
- Detects tax regime (old vs new) and calculates which saves more
- Pushes alerts 3–4 months before key deadlines
- Shows unused deductions: 80C, 80D, HRA, NPS, home loan interest

#### 9. Peer Benchmarking (Anonymous)
"How does my net worth compare to others earning ₹50–60K/month in Bangalore, aged 28–35?"
Aggregated anonymously from user data. Shows percentile ranking + what top 20% do differently.

---

## Non-Features (Explicitly Out of Scope)
- Actual bank account linking (Plaid-style) — too complex, regulatory risk
- Stock picking / investment execution — not a SEBI-regulated product
- Tax filing — use a CA for that; we give strategy, not submission
- Loans / credit products — not our business model

---

## Monetisation

### Tiers
| Feature | Free | Pro (₹149/mo) | Elite (₹499/mo) |
|---|---|---|---|
| Vault Score | ✓ | ✓ | ✓ |
| Wealth Gaps | ✓ | ✓ | ✓ |
| Weekly Mission | 1/week | Unlimited | Unlimited |
| Net Worth Tracker | 4 weeks | 52 weeks | Unlimited |
| AI CFO Chat | 3 questions/month | Unlimited | Unlimited |
| Salary Coach | ✗ | ✓ | ✓ |
| Tax Strategy | ✗ | ✓ | ✓ |
| Peer Benchmarking | ✗ | ✓ | ✓ |
| Human CFO Call | ✗ | ✗ | Quarterly |

### Revenue path
- Break-even: 24 Pro subscribers
- Month 3 target: 50 subscribers = ₹7,450 MRR
- Month 6 target: 200 subscribers = ₹29,800 MRR

---

## Launch Strategy
1. **Awareness** — LinkedIn/Reddit posts about the advice gap (no product mention)
2. **Waitlist** — Carrd landing page, collect emails
3. **Beta** — 30-day free access to first 100 signups
4. **Subscription** — RevenueCat paywall after beta
5. **Growth** — Word of mouth + referral program (give 1 month free)

---

## Success Metrics (PostHog)
| Metric | Target (Month 3) |
|---|---|
| Day 7 retention | >40% |
| Onboarding completion | >70% |
| Free → Pro conversion | >15% |
| Mission completion rate | >50% |
| DAU / MAU | >30% |
