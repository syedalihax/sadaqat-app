# AGENTS.md — rules for every coding agent (Copilot, Gemini, Codex, Claude, ...)

Read `.github/copilot-instructions.md` first; the same rules apply to all agents.

## Project
Android app (Flutter + Supabase) for a family construction-material supply business in Quetta (brand shown in designs: صداقت میٹریل سپلائرز). The app shell and navigation are **strictly LTR**; individual Urdu labels use RTL text direction. Replaces paper notebooks: Dumper Book, General Book, Customer Book (khata), payments, bills, cash handover, purchases, diesel, expenses, services, projects, rates, reports.

## Source-of-truth order
1. Owner's latest message
2. `design/BRAND_KIT.md` (global palette, typography, spacing, and content rules)
3. Latest screen-specific HTML and screenshots in `design/` (layout and behavior)
4. `docs/04_SCREEN_SPECS.md` (what each screen does and stores)
5. `docs/01_BUSINESS_RULES.md`
6. `docs/05_BUILD_PLAN.md`
The latest owner-provided screen reference can override the brand kit for that screen. If sources conflict, follow the higher source and log it in `docs/DECISIONS_LOG.md`.

## Stack (keep; log any change)
- Flutter stable, Dart, Android only
- Supabase (Postgres + Auth + RLS) directly via `supabase_flutter`. No Node/Express backend.
- Auth: email+password and Google (`google_sign_in` + `signInWithIdToken`)
- State `flutter_riverpod`; routing `go_router` (4-item Home shell + pushed flow screens); money `decimal`; formatting `intl` (`en_IN` grouping); icons `phosphor_flutter` (same names/styles as design); `flutter_localizations` with Urdu; `share_plus` (WhatsApp/share), `pdf`/image rendering via `RepaintBoundary` for bills and receipts.
- Structure: `lib/core/{theme,widgets,l10n,utils,supabase,constants}`, `lib/features/<feature>/{data,domain,presentation}`.

## Git
Commit after each finished screen/feature, English messages, never rewrite history. Keep `CHANGELOG.md` updated.

## Brand
Visible brand text comes from `kAppName` / `kBusinessName` in `lib/core/constants/app_info.dart`. Business name in the designs: `صداقت میٹریل سپلائرز`.

## Obsolete files
An older kit may have left these files behind. IGNORE them (they are wrong): `docs/02_DESIGN_RULES.md`, `docs/03_BUILD_PLAN.md`, `docs/04_AUTONOMOUS_LOOP.md`, `docs/05_SUPABASE_RULES.md`, `docs/06_PROMPTS_FOR_COPILOT.md`, and any older `design/DESIGN_INDEX.md` content that is not the 25 screens listed now.
