# FLUTTER HTML-TO-DART CONVERSION GUIDE & PIXEL-PERFECT CHECKLIST

> **Target:** GitHub Copilot / Coding Agent
> **Inputs Provided per Screen:** 1) The approved Stitch **HTML/CSS file**, 2) Its **Screenshot PNG**, and 3) **This Guide**.
> **Rule #1:** Treat the **Screenshot + HTML** as the exact visual truth. Do NOT improvise Material 3 defaults, colors, layouts, or English translations.

---

## 1. STRICT LANGUAGE & DIRECTIONALITY RULES (CRITICAL)

### A. Language Split (System vs. Business Data)
1. **System / App UI Labels = Bilingual (English + Urdu)**
   - Headers, bottom navigation tabs, section headings, action tiles, and buttons show **English paired with Urdu** (e.g., `Dumper Book` + `ڈمپر کھاتہ`, `Books` + `کھاتہ`, `New Load` + `نیا ڈمپر لوڈ`).
2. **Customers, Projects, Services, Products & Ledger Entries = 100% URDU ONLY**
   - **NEVER** display or translate customer names, project/site names, vehicle/service descriptions, material/product names (`ریت`, `باجری`, `کرش`, `مٹی`), or ledger entry titles/subtitles into English.
   - Example: `حاجی اکبر`, `گلبرگ پلازہ`, `2 ڈمپر باجری`, `1 ٹریکٹر ریت`, `نقد وصولی`, `ڈرائیور سید احمد`.
   - **Exception:** Only numeric amounts (`28,000`), dates (`16 Dec 2026`), and vehicle/receipt codes (`LES-4821`, `#RCP-1219`) use Latin digits/codes.

### B. Directionality (`LTR` Shell vs `RTL` Text)
- **Root App & Every `Scaffold` MUST be `TextDirection.ltr`** (`Directionality(textDirection: TextDirection.ltr, child: ...)`).
- **NEVER** set `MaterialApp` or `Scaffold` to `TextDirection.rtl`.
  - Top header: Back arrow (`arrowLeft`) on **LEFT**, title **CENTERED**, bell/actions on **RIGHT**.
  - Bottom nav: `Home` -> `Handover` -> `Payment` -> `More` from **LEFT to RIGHT**.
  - Ledger rows: Icon + title/subtitle on **LEFT**, amount on **RIGHT**.
  - Inputs (Email, Password, Numbers): Left-aligned (`TextDirection.ltr`), leading icon on **LEFT**.
- Apply `textDirection: TextDirection.rtl` **ONLY** to individual Urdu `Text(...)` widgets or Urdu-only summary rows.

---

## 2. HTML / TAILWIND -> FLUTTER EXACT MAPPING

| Stitch HTML / Tailwind | Exact Flutter Implementation |
| :--- | :--- |
| `bg-surface` (`#F4F1EA`) | `Scaffold(backgroundColor: Color(0xFFF4F1EA))` — Warm Paper, NEVER white/grey |
| `bg-surface-card` (`#FFFFFF`) | `Color(0xFFFFFFFF)` |
| `bg-surface-soft` (`#EAE6DC`) | `Color(0xFFEAE6DC)` (input fills & `1px` list dividers) |
| `bg-navy-deep` (`#141A26`) | `Color(0xFF141A26)` (header, bottom nav, primary CTA) |
| `text-gold-bright` (`#F79E1B`) | `Color(0xFFF79E1B)` (active bottom nav, notification dot, header Urdu subtitle) |
| `text-gold-brand` / `amber-clay` | `Color(0xFFE6A832)` / `Color(0xFFF6E6BE)` (Dumper Book card gradient) |
| `text-cash-in` / `text-cash-out` | `Color(0xFF15803D)` (incoming payment green) / `Color(0xFFDC2626)` (expense red) |
| `text-terracotta` / `terracotta-clay` | `Color(0xFFB53B1A)` / `Color(0xFFFCE7E0)` |
| `text-ink` / `text-ink-muted` | `Color(0xFF1F2329)` / `Color(0xFF525862)` |
| `rounded-clay` (`24px`) | `BorderRadius.circular(24)` (header bottom, hero cards, login card, bottom sheets) |
| `rounded-clay-sm` (`16px`) | `BorderRadius.circular(16)` (bento tiles, inputs, buttons, list cards) |
| `shadow-clay` | `BoxShadow(color: Color(0x1A1F2329), blurRadius: 22, offset: Offset(0, 10), spreadRadius: -8)` |
| `shadow-clay-navy` | `BoxShadow(color: Color(0x4D141A26), blurRadius: 24, offset: Offset(0, 12), spreadRadius: -8)` |
| `font-body` | `Plus Jakarta Sans` (English & numbers) + `Noto Sans Arabic` (Urdu) |
| `tabular-nums` | `fontFeatures: [FontFeature.tabularFigures()]` on ALL amounts, dates, counts |
| `divide-y divide-surface-soft` | `Divider(height: 1, thickness: 1, color: Color(0xFFEAE6DC))` inside one white card |
| Illustrated `<svg>` icons | `SvgPicture.string(...)` on `Colors.transparent` — NO colored square background boxes |
| `<i class="ph-bold ...">` | `phosphor_flutter` (`PhosphorIconsBold` / `PhosphorIconsDuotone`) |
| Bottom Nav Active State | **Color-only `#F79E1B`** on icon + English + Urdu labels — NO background pill/indicator |

---

## 3. STEP-BY-STEP CONVERSION WORKFLOW (1 SCREEN AT A TIME)

1. **Inspect Screenshot First:** Look at the screenshot to lock in visual hierarchy, spacing, card colors, and text alignment.
2. **Match HTML DOM Top-to-Bottom:** Build the Flutter widget tree in the exact top-to-bottom order of the HTML (`<header>` -> `<main>` sections -> `<nav>`).
3. **Preserve Exact Copy & Urdu Data:** Copy English + Urdu system labels and Urdu-only customer/product/service names verbatim from the HTML.
4. **Verify Card Gradients:**
   - **Home:** Deep Navy gradient (`#1A2233` -> `#141A26` -> `#0D111A`), white text.
   - **Dumper Book:** Champagne-Gold gradient (`#F6E6BE` -> `#E6A832`), **dark `#141A26` text**.
   - **General Book:** Deep Emerald-Teal gradient (`#134E4A` -> `#0F3F3C` -> `#0A2E2B`), white text + `#F79E1B` Urdu accents.
5. **Run Verification:** Run `flutter analyze` and compare the rendered app side-by-side with the screenshot on a `390px` mobile width.

---

## 4. PIXEL-PERFECT FINAL VERIFICATION CHECKLIST

Before finishing ANY screen, verify every single box:

- [ ] **Direction:** Root `Scaffold` is `TextDirection.ltr` (back button left, bottom nav left-to-right, amounts right).
- [ ] **Urdu-Only Business Data:** All customer names, project names, services, products (`ریت`, `باجری`, `کرش`, `مٹی`), and entry rows are **100% Urdu** (zero English names/products).
- [ ] **Bilingual System UI:** Headers, nav tabs, section titles, and action tiles show English + Urdu exactly like the HTML.
- [ ] **Background & Cards:** Page background is `#F4F1EA` (Warm Paper); cards are `#FFFFFF` with `24px` or `16px` radius and soft `clay` shadow (no flat Material borders or grey cards).
- [ ] **Header:** `#141A26` rounded bottom (`24px`), `40x40` circular `white/10%` buttons, centered title + `#F79E1B` Urdu subtitle.
- [ ] **Hero Summary Card:** Exact screen gradient, chip SVG top-left, eye toggle top-right, `30px` tabular amount, Mastercard overlapping red/yellow circles bottom-right.
- [ ] **Icons & SVGs:** Custom SVGs have transparent backgrounds (no colored box behind them); UI icons match Phosphor weights.
- [ ] **Ledger List:** Single white card with `1px` `#EAE6DC` horizontal dividers, no middle dots (`·`), green `#15803D` for incoming payments, red `#DC2626` for expenses.
- [ ] **Bottom Nav:** 4 tabs (`Home / ہوم`, `Handover / حوالگی`, `Payment / وصولی`, `More / مزید`), `#141A26` background, active tab `#F79E1B` color-only (no pill).
- [ ] **No Overflow / Clipping:** Zero `RenderFlex` overflow, zero truncated Urdu text, `flutter analyze` passes with 0 errors.
