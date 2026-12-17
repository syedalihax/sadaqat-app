# Design Rules and Tokens (Bilingual Claymorphism + Bento)

Use `design/BRAND_KIT.md` as the global source for brand colors, typography, spacing, and ledger-row content. Screen-specific HTML and screenshots provide layout and behavior; the latest owner-supplied reference overrides older screen files and tokens.

## Fonts
- English system labels and tabular currency: **Plus Jakarta Sans**. Urdu headings and user-entered Urdu: **Noto Sans Arabic**. Use **JetBrains Mono** only for reference and receipt IDs.
- Bundle font files in `assets/fonts/` (declare in pubspec). Use `FontFeature.tabularFigures()` for money.
- Tailwind type scale used: 10px, 11px, 12px (xs), 14px (sm), 16px (base), 18px (lg), 20px, 22px, 26px, 36px (hero amount). Weights: semibold 600, bold 700, extrabold 800. Line heights: tight = 1.25, none = 1; check each class in the HTML.

## Colors
| Token | Hex | Use |
|---|---|---|
| surface | #F4F1EA | page background |
| surface-card | #FFFFFF | cards |
| surface-soft | #EAE6DC | inputs, soft tiles, dividers |
| ink | #1F2329 | main text |
| ink-muted | #525862 | secondary text |
| navy-deep | #141A26 | header, bottom navigation, cash card |
| navy-mid | #1E2430 | dark card surfaces |
| gold-brand / gold-bright / gold-warm | #E6A832 / #F79E1B / #D98A1C | active navigation, cash accents, handovers |
| charcoal | #252A34 | dark surfaces, entry icons |
| terracotta | #B53B1A | yard equipment highlights |
| amber-dark / amber-clay | #8F5900 / #F6E6BE | warnings and warm accents |
| cash-in / cash-out | #15803D / #DC2626 | received payments / expenses and purchases |
Warm paper `#F4F1EA`, white cards `#FFFFFF`, soft surface `#EAE6DC`, ink `#1F2329`, muted ink `#525862`. Use the latest screen-specific HTML for its gradients and shadows.

## Radius
`clay` 24, `clay-sm` 16, icon boxes `rounded-xl` 12, chips and avatars fully rounded, bottom nav top corners 24.

## Shadows (clay)
Use the brand kit's diffused shadow and crisp inner highlight on white cards. The navy header, cash card, and bottom navigation use their screen-specific dark shadows; use the approved HTML for exact opacity and offset. Inputs use an inset shadow (`inset 0 2 6 rgba(31,35,41,0.06)` + `0 1 0 rgba(255,255,255,0.85)`).
Flutter has no inset box-shadow: build a reusable `ClayDecoration` (outer BoxShadow + an inner highlight using a clipped gradient/`CustomPainter` or a second inner `DecoratedBox`) and reuse it everywhere. Compare it with the screenshot and tune until the puffy look matches.

## Layout
- Content max width 448 px (`max-w-md`), centered; side padding 16 (`px-4`) or 20 (`px-5`); vertical gaps 12/20 (`gap-3`/`gap-5`).
- Home shell bottom nav: 4 equal columns on navy-deep, bilingual labels, active icon and labels in gold-bright with no background indicator.
- Flow screens (entry forms, payment steps, receipts, lists opened from tiles) have NO bottom nav; they have a top bar with a back chevron (`caret-right` because RTL) in a round white button with clay shadow.
- Primary action buttons are fixed at the bottom of the form screens (full width, 48+ height, coloured clay shadow) and follow each screen's current brand reference.
- Hide/show money toggle (👁) masks the amount; use the screen's specified currency style.
- Toasts (the hidden `*-toast` blocks in the HTML) appear after saving as a styled snackbar with a check-circle icon and the Urdu message, then disappear after ~2 s.

## Components to build once (lib/core/widgets) and reuse
ClayCard (white/navy/charcoal/terracotta/amber/soft), HeroCard with hide toggle, StatPill, BookTile, QuickTile, SectionTitle, EntryRow (Urdu-only title/subtitle + directional icon/sign before the amount), Chip (selected/unselected, colour variants), FilterChipRow, Stepper (- n +), AmountInput, AmountChips, PayByTile, CustomerChip list with کھاتہ / نقد switch, DatePill, NoteExpander, BottomNavBar, FlowTopBar, PrimaryButton, SecondaryButton, StepIndicator (3 steps), ConfirmDialog (type-name-to-delete), Toast, ReceiptCard, BillTable.

## Icons
Use the transparent illustrated SVGs supplied for the current Home dashboard and Phosphor icons listed in `design/ICON_MAP.md` for the other screens. Do not auto-mirror icons: arrows/carets are already drawn for RTL in the design. Business logo in login: `book-open-text` duotone in a terracotta circle. Google logo: the 4-colour SVG in `design/html/01_login.html` (copy the paths into `assets/icons/google.svg`, use `flutter_svg`).

## Fidelity checklist for every screen
Colors, font, sizes, weights, paddings, gaps, radius, shadows, icon style/size, element order, text, hide toggles, selected states, empty/loading/error states, no overflow at 360/390/412 px, works at font scale 1.3.
