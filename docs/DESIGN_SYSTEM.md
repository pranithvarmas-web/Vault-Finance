# Vault — Design System

## Philosophy
Premium, trustworthy, and calm. A finance app should feel like a private bank — dark, sophisticated, gold accents. Not playful. Not colourful. The UI should make users feel their money is in safe, capable hands.

Inspired by: Robinhood's dark mode, Revolut's card screens, Groww's clean charts.

---

## Color Palette

### Background layers (dark navy)
```dart
// app_colors.dart
static const Color background   = Color(0xFF0A0E1A);  // deepest layer
static const Color surface      = Color(0xFF131929);  // cards, bottom nav
static const Color card         = Color(0xFF1C2537);  // elevated cards
static const Color cardBorder   = Color(0xFF2A3550);  // subtle card borders
```

### Brand accent (gold)
```dart
static const Color gold         = Color(0xFFF5A623);  // primary CTA, score ring
static const Color goldLight    = Color(0xFFFFD080);  // secondary highlights
static const Color goldMuted    = Color(0xFF7A5318);  // disabled gold state
```

### Semantic colors
```dart
static const Color success      = Color(0xFF00C48C);  // positive score, gain
static const Color successDim   = Color(0xFF00C48C33); // 20% opacity
static const Color danger       = Color(0xFFFF6B6B);  // critical score, loss
static const Color dangerDim    = Color(0xFFFF6B6B33);
static const Color warning      = Color(0xFFFF9F43);  // struggling
static const Color warningDim   = Color(0xFFFF9F4333);
static const Color info         = Color(0xFF4A90D9);  // stable score
static const Color infoDim      = Color(0xFF4A90D933);
```

### Text
```dart
static const Color textPrimary   = Color(0xFFFFFFFF);
static const Color textSecondary = Color(0xFF8B9CB6);
static const Color textMuted     = Color(0xFF4A5568);
static const Color textOnGold    = Color(0xFF0A0E1A);  // text ON gold button
```

---

## Typography
Font: **Inter** (clean, financial app standard)

```dart
// Headings
h1:   32sp, weight 700, textPrimary
h2:   24sp, weight 700, textPrimary
h3:   20sp, weight 600, textPrimary
h4:   18sp, weight 600, textPrimary

// Body
bodyL:  16sp, weight 400, textPrimary
bodyM:  14sp, weight 400, textSecondary
bodyS:  12sp, weight 400, textMuted

// Special
score:  64sp, weight 800, gold       ← the big vault score number
mono:   14sp, weight 500, textPrimary, monospace  ← currency amounts
label:  11sp, weight 600, textMuted, UPPERCASE
```

---

## Score Ring Component
The hero element of the app — a circular progress ring showing 0–100.

```
Outer ring:     cardBorder (full circle, thin)
Progress ring:  color based on score band (animated on load)
Center:         score number in 64sp bold + label below in 12sp
Ring width:     12dp
Size:           200×200dp (home), 120×120dp (compact)
Animation:      1.2s ease-out on first load, 0.6s on update
```

### Score band colors
```
0–30:   danger   #FF6B6B   "Critical"
31–50:  warning  #FF9F43   "Struggling"
51–70:  gold     #F5A623   "Building"
71–85:  info     #4A90D9   "Stable"
86–100: success  #00C48C   "Thriving"
```

---

## Button System

### Primary CTA (gold)
```
Background:  gold #F5A623
Text:        textOnGold #0A0E1A, 16sp, weight 700
Radius:      16dp
Height:      56dp
Width:       full-width
Pressed:     goldLight #FFD080 (slight lighten)
```

### Secondary (outlined)
```
Background:  transparent
Border:      cardBorder 1.5dp
Text:        textPrimary 16sp weight 600
Radius:      16dp
Height:      56dp
```

### Ghost (text-only)
```
Background:  transparent
Text:        gold 14sp weight 600
No border
```

---

## Card System

### Standard card
```
Background:  card #1C2537
Border:      cardBorder #2A3550, 1dp
Radius:      20dp
Padding:     20dp
Shadow:      none (dark theme, no elevation shadows)
```

### Highlight card (for score gaps)
```
Same as standard + left accent bar 4dp wide in semantic color
```

### Mission card
```
Background:  card
Radius:      20dp
Padding:     20dp
Top strip:   4dp in gold (easy) / warning (medium) / danger (hard)
```

---

## Spacing System (8dp grid)
```
xs:  4dp
sm:  8dp
md:  16dp
lg:  24dp
xl:  32dp
xxl: 48dp
```

---

## Onboarding Slider Design
Each of the 8 steps:
- Full screen background: background `#0A0E1A`
- Progress bar at top: thin gold line filling left to right
- Emoji icon: 48sp, centred
- Question: h2, white, centred
- Subtext: bodyM, textSecondary, centred
- Slider: gold thumb, track from cardBorder → gold as value increases
- Current value display: large mono text, gold, below slider
- "Continue" button: gold CTA at bottom

---

## Bottom Navigation
```
4 tabs: Score | Missions | Chat | Profile
Active icon:  filled, gold
Inactive icon: outlined, textMuted
Background:   surface #131929
Border top:   cardBorder 1dp
Height:       80dp (with safe area)
```

---

## Screen Templates

### Home / Dashboard
```
StatusBar: transparent, icons white
Top: "Good morning, Arjun" greeting (textSecondary) + Score ring (centred)
Mid: Wealth gap cards (horizontal scroll or stacked)
Bottom: "This week's mission" card + bottom nav
```

### Chat Screen
```
Header: "AI CFO" + subtitle "powered by Claude"
Messages: user = gold bubble right, AI = card bubble left
Input: bottom floating bar, dark, send button gold
```

---

## Iconography
Use **Phosphor Icons** (`phosphor_flutter` package) — clean, consistent weight.

Key icons:
```
Score tab:     ChartPie (filled)
Missions tab:  Target (filled)
Chat tab:      ChatTeardrop (filled)
Profile tab:   User (filled)
Savings:       PiggyBank
Debt:          CreditCard
Income:        TrendUp
Tax:           Receipt
Settings:      Gear
```

---

## Animation Principles
- Score ring: ease-out on load (feels satisfying, not bouncy)
- Screen transitions: fade + slide up (not Material slide right — feels more premium)
- Number counters: animate up to value on first load (fl_chart + flutter_animate)
- Haptic: light impact on mission complete, medium on paywall CTA

---

## Dark Mode Only
This app is dark-mode-only. No light mode. The premium feel depends on it.
Set `ThemeMode.dark` in MaterialApp. Disable system theme switching.
