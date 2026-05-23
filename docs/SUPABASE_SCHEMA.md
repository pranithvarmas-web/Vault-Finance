# Vault — Supabase Database Schema

## ⚠️ ACTUAL STATE (May 2026)

**Project ref:** `ederwlxghebafgmzappu`

Only these 3 tables exist in the live DB:

| Table | Status | Notes |
|---|---|---|
| `financial_profiles` | ✅ Live | **No city/job_title/tax_regime columns** — those are SharedPreferences-only |
| `missions` | ✅ Live | Template table (admin-populated), **NOT yet populated with content** |
| `user_missions` | ✅ Live | Per-user assignment: id, user_id, mission_id, status, assigned_at, completed_at |

**NOT yet created:** vault_scores, chat_sessions, tax_strategies, user_settings

**Score history** is local-only (SharedPreferences). Chat history is also local-only.

**Edge function deployed:** `claude-proxy` — using `npm:@anthropic-ai/sdk`, model `claude-haiku-4-5-20251001`, secret `CLAUDE_API_KEY`.

**Auth:** Google Sign-In (replaced email/OTP). Google provider enabled in Supabase dashboard.

---

## Setup Instructions

### 1. Create Supabase project
Go to supabase.com → New project → Name: "vault" → Region: South Asia (Mumbai) → Generate password

### 2. Run migrations in order
Copy each SQL block below into Supabase SQL Editor and run.

---

## Table 1: financial_profiles
Stores the 8 onboarding inputs per user.

```sql
CREATE TABLE financial_profiles (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  country TEXT NOT NULL DEFAULT 'IN',           -- 'IN', 'GB', 'AU', 'US'
  monthly_income NUMERIC(12,2) NOT NULL,         -- take-home pay
  monthly_expenses NUMERIC(12,2) NOT NULL,
  total_savings NUMERIC(14,2) NOT NULL DEFAULT 0,
  total_debt NUMERIC(14,2) NOT NULL DEFAULT 0,
  monthly_emi NUMERIC(12,2) NOT NULL DEFAULT 0,
  city TEXT NOT NULL,
  job_title TEXT NOT NULL,
  tax_regime TEXT NOT NULL DEFAULT 'new',        -- 'old' or 'new'
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- RLS
ALTER TABLE financial_profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users manage own profile"
ON financial_profiles
FOR ALL USING (auth.uid() = user_id);

-- Auto-update updated_at
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN NEW.updated_at = NOW(); RETURN NEW; END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER financial_profiles_updated_at
BEFORE UPDATE ON financial_profiles
FOR EACH ROW EXECUTE FUNCTION update_updated_at();
```

---

## Table 2: vault_scores
Stores the computed score snapshot each time it's recalculated.

```sql
CREATE TABLE vault_scores (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  score NUMERIC(5,2) NOT NULL,                   -- 0.00 to 100.00
  savings_rate NUMERIC(5,4),                     -- component scores
  debt_health NUMERIC(5,4),
  emergency_fund NUMERIC(5,4),
  expense_health NUMERIC(5,4),
  net_worth NUMERIC(14,2),                       -- savings - debt
  snapshot_date DATE NOT NULL DEFAULT CURRENT_DATE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE vault_scores ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users view own scores"
ON vault_scores
FOR ALL USING (auth.uid() = user_id);

-- Index for chart queries (last 12 weeks)
CREATE INDEX vault_scores_user_date ON vault_scores(user_id, snapshot_date DESC);
```

---

## Table 3: missions
One active mission per user per week.

```sql
CREATE TABLE missions (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  action_steps TEXT[] NOT NULL DEFAULT '{}',      -- array of steps
  estimated_impact_inr NUMERIC(10,2),             -- ₹ saved/earned
  category TEXT NOT NULL,                         -- 'savings','tax','debt','income'
  difficulty TEXT NOT NULL DEFAULT 'easy',        -- 'easy','medium','hard'
  week_start DATE NOT NULL,
  completed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE missions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users manage own missions"
ON missions
FOR ALL USING (auth.uid() = user_id);

CREATE INDEX missions_user_week ON missions(user_id, week_start DESC);
```

---

## Table 4: chat_sessions
AI CFO chat history.

```sql
CREATE TABLE chat_sessions (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('user', 'assistant')),
  content TEXT NOT NULL,
  tokens_used INTEGER,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE chat_sessions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users view own chat"
ON chat_sessions
FOR ALL USING (auth.uid() = user_id);

-- Only keep last 90 days of chat (cost control)
CREATE INDEX chat_sessions_user_created ON chat_sessions(user_id, created_at DESC);
```

---

## Table 5: tax_strategies
Proactive tax alerts per user.

```sql
CREATE TABLE tax_strategies (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  country TEXT NOT NULL DEFAULT 'IN',
  strategy_type TEXT NOT NULL,                    -- '80C','HRA','NPS','home_loan'
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  potential_saving_inr NUMERIC(10,2),
  deadline DATE,
  is_applicable BOOLEAN DEFAULT TRUE,
  is_actioned BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE tax_strategies ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users manage own tax strategies"
ON tax_strategies
FOR ALL USING (auth.uid() = user_id);
```

---

## Table 6: user_settings
App preferences and subscription state mirror (RevenueCat is source of truth).

```sql
CREATE TABLE user_settings (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL UNIQUE,
  subscription_tier TEXT NOT NULL DEFAULT 'free', -- 'free','pro','elite'
  notifications_enabled BOOLEAN DEFAULT TRUE,
  currency TEXT NOT NULL DEFAULT 'INR',
  locale TEXT NOT NULL DEFAULT 'en_IN',
  onboarding_completed BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE user_settings ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users manage own settings"
ON user_settings
FOR ALL USING (auth.uid() = user_id);

CREATE TRIGGER user_settings_updated_at
BEFORE UPDATE ON user_settings
FOR EACH ROW EXECUTE FUNCTION update_updated_at();
```

---

## Edge Function: claude-proxy
This MUST be used instead of calling Claude API directly from Flutter.

### Create in Supabase Dashboard → Edge Functions → New Function → Name: `claude-proxy`

```typescript
// supabase/functions/claude-proxy/index.ts
import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2"

serve(async (req) => {
  // Verify user is authenticated
  const authHeader = req.headers.get('Authorization')
  if (!authHeader) return new Response('Unauthorized', { status: 401 })

  const supabase = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_ANON_KEY')!,
    { global: { headers: { Authorization: authHeader } } }
  )

  const { data: { user } } = await supabase.auth.getUser()
  if (!user) return new Response('Unauthorized', { status: 401 })

  const body = await req.json()

  // Call Claude API server-side (key is safe here)
  const response = await fetch('https://api.anthropic.com/v1/messages', {
    method: 'POST',
    headers: {
      'x-api-key': Deno.env.get('CLAUDE_API_KEY')!,
      'anthropic-version': '2023-06-01',
      'content-type': 'application/json',
    },
    body: JSON.stringify({
      model: 'claude-sonnet-4-6',
      max_tokens: 1024,
      system: body.systemPrompt,
      messages: body.messages,
    }),
  })

  const data = await response.json()
  return new Response(JSON.stringify(data), {
    headers: { 'Content-Type': 'application/json' },
  })
})
```

### Set Edge Function secrets
```bash
supabase secrets set CLAUDE_API_KEY=sk-ant-...
```

---

## Useful Queries

### Get user's last 12 vault score snapshots (for chart)
```sql
SELECT score, net_worth, snapshot_date
FROM vault_scores
WHERE user_id = auth.uid()
ORDER BY snapshot_date DESC
LIMIT 12;
```

### Get current active mission
```sql
SELECT * FROM missions
WHERE user_id = auth.uid()
  AND week_start = date_trunc('week', CURRENT_DATE)::DATE
LIMIT 1;
```

### Get applicable tax strategies
```sql
SELECT * FROM tax_strategies
WHERE user_id = auth.uid()
  AND is_applicable = TRUE
  AND is_actioned = FALSE
ORDER BY potential_saving_inr DESC;
```
