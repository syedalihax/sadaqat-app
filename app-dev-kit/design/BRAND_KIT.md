---
name: "Sadaqat Material Suppliers — Brand Kit"
description: "Bilingual (English + Urdu) construction material ledger brand kit pairing deep charcoal-navy and warm gold with warm paper surfaces and transparent illustrated icons."
---

## Overview

Sadaqat Material Suppliers is a bilingual (English + Urdu) mobile ledger and yard operations system built for Pakistani construction material suppliers, drivers, and cashiers. The interface balances executive clarity with daylight legibility: deep charcoal-navy (`#141A26`) anchors the app shell and cash card, warm gold (`#F79E1B` / `#E6A832` / `#D98A1C`) marks active navigation and cash handovers, and warm paper (`#F4F1EA`) grounds scannable white cards.

## Colors

Deep charcoal-navy (`#141A26`) establishes authority across the top header, bottom navigation bar, and Mastercard-style cash summary card. Warm gold (`#E6A832` / `#F79E1B`) highlights active navigation states and handover amounts, while semantic green (`#15803D`) and red (`#DC2626`) distinguish incoming cash from outgoing expenses and material purchases.

- **Navy Deep (`#141A26`) & Navy Mid (`#1E2430`):** Primary brand surfaces for header, bottom navigation, and dark summary cards.
- **Gold Brand (`#E6A832`), Gold Bright (`#F79E1B`), & Gold Warm (`#D98A1C`):** Active navigation color-only indicator, card accents, and cash handover amounts.
- **Warm Paper (`#F4F1EA`) & Card White (`#FFFFFF`):** Daylight-legible ground and elevated card surfaces.
- **Semantic Ledger Accents:** Green (`#15803D`) for received payments (`+`), Red (`#DC2626`) for expenses and purchases (`-`), and Terracotta (`#B53B1A`) for yard equipment highlights.

```yaml
colors:
  navy-deep: "#141A26"
  navy-mid: "#1E2430"
  charcoal: "#252A34"
  gold-brand: "#E6A832"
  gold-bright: "#F79E1B"
  gold-warm: "#D98A1C"
  amber-dark: "#8F5900"
  amber-clay: "#F6E6BE"
  terracotta: "#B53B1A"
  terracotta-clay: "#FCE7E0"
  cash-in: "#15803D"
  cash-out: "#DC2626"
  light:
    primary: "#141A26"
    on-primary: "#FFFFFF"
    primary-container: "#1E2430"
    on-primary-container: "#F79E1B"
    secondary: "#8F5900"
    on-secondary: "#FFFFFF"
    secondary-container: "#F6E6BE"
    on-secondary-container: "#432C00"
    tertiary: "#B53B1A"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#FCE7E0"
    on-tertiary-container: "#611300"
    background: "#F4F1EA"
    on-background: "#1F2329"
    surface: "#F4F1EA"
    surface-dim: "#EAE6DC"
    surface-bright: "#FAF6EE"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#FAF6EE"
    surface-container: "#F4F1EA"
    surface-container-high: "#EAE6DC"
    surface-container-highest: "#DFDBD0"
    on-surface: "#1F2329"
    surface-variant: "#EAE6DC"
    on-surface-variant: "#525862"
    outline: "#76777C"
    outline-variant: "#EAE6DC"
    error: "#DC2626"
    on-error: "#FFFFFF"
    error-container: "#FEE2E2"
    on-error-container: "#7F1D1D"
```

## Typography

**Plus Jakarta Sans** provides crisp geometric clarity for English system labels, navigation, and tabular currency figures, paired with **Noto Sans Arabic** for legible Urdu headings, bilingual subtitles, and pure Urdu ledger entries. **JetBrains Mono** is reserved for reference codes and receipt IDs.

Icons: Phosphor Icons

All numeric figures use `tabular-nums`, and entry amounts place their directional icon or sign (`+`, `-`, `↑`, `↓`, `⇄`) before the number in left-to-right order.

```yaml
typography:
  display-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 34px
    fontWeight: 800
    lineHeight: 40px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 30px
    fontWeight: 800
    lineHeight: 34px
    letterSpacing: -0.4px
  headline-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 22px
    fontWeight: 800
    lineHeight: 28px
    letterSpacing: -0.2px
  headline-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 18px
    fontWeight: 800
    lineHeight: 24px
    letterSpacing: 0px
  title-lg:
    fontFamily: "Noto Sans Arabic"
    fontSize: 16px
    fontWeight: 700
    lineHeight: 22px
    letterSpacing: 0px
  title-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 15px
    fontWeight: 800
    lineHeight: 20px
    letterSpacing: 0px
  body-md:
    fontFamily: "Noto Sans Arabic"
    fontSize: 13px
    fontWeight: 600
    lineHeight: 19px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 12px
    fontWeight: 800
    lineHeight: 16px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 11px
    fontWeight: 700
    lineHeight: 15px
    letterSpacing: 0.1px
  label-sm:
    fontFamily: "Noto Sans Arabic"
    fontSize: 10px
    fontWeight: 700
    lineHeight: 14px
    letterSpacing: 0px
  mono-sm:
    fontFamily: "JetBrains Mono"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0px
```

## Layout & Spacing

Mobile-first `390px` single-column **Fluid Grid** on a `4px` / `8px` spacing scale (`page-margin: 16px`, `gutter-md: 16px`, `gutter-sm: 10px`). Books use a 3-column grid; Business Operations use a 2x2 grid; Today's Entries stack in a single divided list with `1px` `outline-variant` horizontal separators.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 20px
  gutter-xl: 32px
  page-margin: 16px
```

## Elevation & Depth

Tactile soft cards (`surface-container-lowest` `#FFFFFF`) sit over warm paper (`#F4F1EA`) with subtle diffused ambient shadows and crisp inner top highlights. The top header and sticky bottom navigation bar use deep charcoal-navy (`#141A26`) to frame the workspace cleanly without heavy borders.

## Shapes

Generous rounded containers (`24px` `xl` for the header, cash card, and primary sheets; `16px` `lg` for action tiles and entry cards) paired with `12px` (`md`) for buttons and `9999px` (`full`) for avatars and toggles.

```yaml
rounded:
  none: 0px
  sm: 6px
  DEFAULT: 12px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Press feedback is immediate (`100ms` `ease-out` with subtle `scale-[0.97]` tap compression on tiles and buttons). Entering panels and expanded lists settle smoothly in `200ms`.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 200ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

- **Bilingual System UI:** App headers, navigation tabs, section titles, and action buttons display English paired with Urdu (`Books / کھاتہ`, `Business Operations / کاروباری امور`, `Today's Entries / آج کے اندراجات`).
- **Pure Urdu User Entries:** Customer names, material descriptions, and ledger entry rows are written exclusively in Urdu (`حاجی عباس - 1 ڈمپر ریت`) with zero English words, zero timestamps, and zero middle-dot (`·`) separators.
- **Numeric Signs:** Always place the directional icon or sign before the number (`↑ 28,000`, `↓ 14,000`, `+15,000`, `-12,000`, `⇄ 30,000`), omitting currency words inside dense entry rows.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Tabs** → `@components/tabs.html` — `tabs-horizontal`, `tabs-with-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`

## Do's and Don'ts

- **Do** use transparent backgrounds on all custom illustrated SVG icons.
- **Do** indicate the active bottom navigation tab strictly by icon and label color (`#F79E1B`), never with a background pill or box, and use a 3-dots-in-circle icon for `More / مزید` and a wallet icon for `Payment / وصولی`.
- **Do** separate Today's Entries rows with horizontal divider lines (`1px` `outline-variant`).
- **Do** show the Notification bell icon (with gold dot) on the right of the Home header instead of a Logout button, and show `Date / تاریخ` (without `Account / SADAQAT YARD`) on the Mastercard-style cash card.
- **Don't** use middle dots (`·`) anywhere in headers, entries, or buttons.
- **Don't** use generic green themes or `<select>` dropdowns on forms.
