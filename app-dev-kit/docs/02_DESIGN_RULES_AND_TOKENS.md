# Design Rules and Tokens (Flat + Claymorphism + Bento, Urdu RTL)

Truth order for pixels: the HTML file of the screen (exact numbers in Tailwind classes and its own `tailwind.config`) -> the screenshot (overall look). Tokens differ slightly between files (e.g. shadow opacity); when a value differs, use the screen's own value through a per-component parameter, not a global guess.

## Fonts
- Primary: **Noto Sans Arabic** (weights 500, 600, 700, 800). Fallback for Latin text (marks HZR/NSR, phone numbers, codes): **Plus Jakarta Sans**.
- Bundle font files in `assets/fonts/` (declare in pubspec). Use `FontFeature.tabularFigures()` for money (HTML uses `tabular-nums`).
- Tailwind type scale used: 10px, 11px, 12px (xs), 14px (sm), 16px (base), 18px (lg), 20px, 22px, 26px, 36px (hero amount). Weights: semibold 600, bold 700, extrabold 800. Line heights: tight = 1.25, none = 1; check each class in the HTML.

## Colors
| Token | Hex | Use |
|---|---|---|
| surface | #F4F1EA | page background |
| surface-card | #FFFFFF | cards |
| surface-soft | #EAE6DC | inputs, soft tiles, dividers |
| ink | #1F2329 | main text |
| ink-muted | #525862 | secondary text |
| charcoal | #252A34 | dark cards, selected chips |
| teal-brand | #0B7A65 | primary (positive, money received, primary buttons) |
| teal-deep | #085C4C | text on teal-clay |
| teal-clay | #DCF2EC | soft teal tile |
| terracotta | #B53B1A | dumper book, expenses/danger, outgoing money |
| terracotta-clay | #FCE7E0 | soft terracotta tile |
| amber-dark | #8F5900 | customer book, warnings, tractor |
| amber-clay | #F6E6BE | soft amber tile |
Semantic: money received/positive = teal-brand; money out/owed = terracotta; neutral numbers = ink. White text on teal/terracotta/charcoal fills; `black/20` overlay chips inside coloured hero cards (use `Colors.black.withOpacity(0.20)`).

## Radius
`clay` 24, `clay-sm` 16, icon boxes `rounded-xl` 12, chips and avatars fully rounded, bottom nav top corners 24.

## Shadows (clay)
Soft drop + inner top highlight: `0 12 24 -8 rgba(31,35,41,0.12)` + `inset 0 2 5 rgba(255,255,255,0.85)` for white cards. Coloured variants: teal `0 14 28 -8 rgba(11,122,101,0.28..0.36)`, terracotta `rgba(181,59,26,0.30..0.34)`, charcoal `rgba(31,35,41,0.30..0.34)`, amber `rgba(143,89,0,0.18)` with inset white 0.65. Inputs use an inset shadow (`inset 0 2 6 rgba(31,35,41,0.06)` + `0 1 0 rgba(255,255,255,0.85)`).
Flutter has no inset box-shadow: build a reusable `ClayDecoration` (outer BoxShadow + an inner highlight using a clipped gradient/`CustomPainter` or a second inner `DecoratedBox`) and reuse it everywhere. Compare it with the screenshot and tune until the puffy look matches.

## Layout
- Content max width 448 px (`max-w-md`), centered; side padding 16 (`px-4`) or 20 (`px-5`); vertical gaps 12/20 (`gap-3`/`gap-5`).
- Bottom nav: 5 equal columns, white, top corners 24, shadow, icon 22 + label 11, min height 48; active tab = teal-brand + fill icon (the customers tab uses amber-dark and dumper uses terracotta when active, check each screen's HTML), inactive = ink-muted + bold icon.
- Flow screens (entry forms, payment steps, receipts, lists opened from tiles) have NO bottom nav; they have a top bar with a back chevron (`caret-right` because RTL) in a round white button with clay shadow.
- Primary action buttons are fixed at the bottom of the form screens (full width, 48+ height, coloured clay shadow): teal for income/neutral saves, terracotta for expense/purchase saves.
- Hide/show money toggle (👁) exists on hero cards: it masks the amount as `روپے ••••••`.
- Toasts (the hidden `*-toast` blocks in the HTML) appear after saving as a styled snackbar with a check-circle icon and the Urdu message, then disappear after ~2 s.

## Components to build once (lib/core/widgets) and reuse
ClayCard (variants white/teal/terracotta/charcoal/amber/soft), HeroCard with hide toggle, StatPill, BookTile, QuickTile, SectionTitle, EntryRow (icon circle + title + subtitle + signed amount), Chip (selected/unselected, colour variants), FilterChipRow, Stepper (- n +), AmountInput (big number with `روپے` prefix), AmountChips, PayByTile (with "بعد میں: روپے X" pill), CustomerChip list with کھاتہ / نقد switch, DatePill, NoteExpander ("+ نوٹ شامل کریں"), BottomNavBar, FlowTopBar, PrimaryButton, SecondaryButton (white / charcoal), StepIndicator (3 steps), ConfirmDialog (type-name-to-delete), Toast, ReceiptCard, BillTable.

## Icons
Phosphor Icons exactly as listed in `design/ICON_MAP.md` (same name and style: bold / fill / duotone). Package: `phosphor_flutter`. Do not substitute Material icons. Do not auto-mirror icons: arrows/carets are already drawn for RTL in the design. Business logo in login: `book-open-text` duotone in a terracotta circle. Google logo: the 4-colour SVG in `design/html/01_login.html` (copy the paths into `assets/icons/google.svg`, use `flutter_svg`).

## Fidelity checklist for every screen
Colors, font, sizes, weights, paddings, gaps, radius, shadows, icon style/size, element order, text, hide toggles, selected states, empty/loading/error states, no overflow at 360/390/412 px, works at font scale 1.3.
