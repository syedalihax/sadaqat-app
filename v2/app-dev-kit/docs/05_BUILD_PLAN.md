# Build Plan (work top to bottom; commit after each screen)

Screen numbers refer to `design/DESIGN_INDEX.md`. If an app already exists in this folder, FIRST run `docs/08_FIX_EXISTING_APP.md` (audit and gap report), then follow this plan for everything that is missing or wrong.

## Phase 0: Environment and setup (once)
1. `flutter doctor`, `flutter devices`, `adb devices`, `supabase --version`, `git status`.
2. Flutter project exists (create with `flutter create --platforms android .` if not). Packages: `supabase_flutter`, `google_sign_in`, `flutter_riverpod`, `go_router`, `decimal`, `intl`, `flutter_localizations`, `phosphor_flutter`, `flutter_svg`, `share_plus`, `url_launcher`, `path_provider`, `pdf`/`printing` only if needed.
3. `env.json` + `lib/core/config/env.dart`; launch config in `.vscode/launch.json`.
4. Assets: fonts (Noto Sans Arabic, Plus Jakarta Sans) in `assets/fonts/`, `assets/icons/google.svg`, `assets/images/syed_ahmed_signature.jpg` (copy from `design/assets/`).
5. Supabase linked? Inspect the current schema through MCP/CLI.
6. `flutter analyze` and `flutter build apk --debug` pass.

## Phase 1: Foundation (design system, Urdu RTL, shell)
- Urdu locale + RTL + ARB strings, number/date/time formatters (see localization doc).
- Theme tokens, fonts, ClayDecoration, all shared widgets from `02_DESIGN_RULES_AND_TOKENS.md`, a debug-only "design gallery" screen.
- go_router with the 5-tab shell (Home, Dumper, General, Customers, More) and the flow routes.
- Verify against screenshots 02 and 20 (nav bar, hero cards).

## Phase 2: Auth and access (screen 01)
Email/password, Google sign-in, forgot password, error banner states, session restore, allowlist check, role loading (owner / driver), logout confirm dialog. Role-based visibility of tabs and actions.

## Phase 3: Database baseline
Migrations for the data model in `07_SUPABASE_AND_AUTH.md` (additive; see the R0 rule if old tables exist), RLS, views/functions for balances and totals, seed (cash accounts, vehicles, brick marks, legacy rates). Tests for money logic and RLS.

## Phase 4: Home and books (02, 03, 04)
Home dashboard, Dumper Book, General Book with real data, date filters, hide toggles, entries lists.

## Phase 5: Sales entries (23, 17, 15)
Dumper trip, tractor/zarang load, services, with rate prefill, totals, customers (credit/cash), toasts.

## Phase 6: Customers, payments, bills (05, 06, 09-12, 07, 08)
Customer list/search/filters, customer detail and ledger, receive-payment flow (3 steps + receipt), bill generation, share image, bill record HB-NNNN.

## Phase 7: Cash custody (13, 14)
Handover with before/after preview, receipt CH-NNN, balances everywhere consistent.

## Phase 8: Purchases, diesel, expenses (18, 21, 16)
Paid-by tiles with balance-after pill, non-cash handling, diesel savings.

## Phase 9: Rates, projects, settings, reports (19, 24, 25, 20, 22)
Rate list editing (owner), projects & deals, vehicles/marks/access settings, reports, CSV export and share, close-day WhatsApp message.

## Phase 10: Polish and release
Empty/loading/error states audit, 360/390/412 widths, font scale 1.3, performance, release APK (`flutter build apk --release --dart-define-from-file=env.json`), release notes.

## Rules for every phase
Database first (migration + RLS + tests), then UI. Update `CHANGELOG.md` and the progress list in `docs/DECISIONS_LOG.md`.
