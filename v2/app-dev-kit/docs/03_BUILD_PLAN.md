# Build Plan (work top to bottom; do not skip phases)

Screens are numbered in `design/DESIGN_INDEX.md`. Map each screen to a phase there. Complete a phase fully (screens + data + tests) before the next one. Commit after each screen.

## Phase 0: Project setup (do once)
1. Check environment: `flutter doctor`, `flutter devices`, `adb devices`, `supabase --version`, `git status`.
2. If no Flutter project exists here: `flutter create --org com.yourcompany --platforms android .` inside this folder (keep existing docs/design files). Set app display name via `kAppName`.
3. Add packages: `supabase_flutter`, `flutter_riverpod`, `go_router`, `decimal`, `intl`, `phosphor_flutter`, `flutter_svg`, `share_plus`, `pdf`, `printing` (last three only when the bill feature starts).
4. Config: load `env.json` through `--dart-define-from-file=env.json`; create `lib/core/config/env.dart`. Create `.vscode/launch.json` entries if missing.
5. Supabase: verify the CLI is linked to the project (`supabase status` / `supabase projects list`). Use MCP/CLI to inspect the current database. Create `supabase/migrations/` and keep every schema change there.
6. Create folder structure, `CHANGELOG.md`, `docs/DECISIONS_LOG.md` entry for the stack.
7. Verify: `flutter analyze`, `flutter build apk --debug` pass on the empty app.

## Phase 1: Design system
Extract tokens from all HTML files, create theme, fonts, icons, reusable widgets (see `02_DESIGN_RULES.md`). Create a hidden "design gallery" screen (debug only) that shows all shared widgets to compare against the design.

## Phase 2: App shell and auth
Splash (if designed), login, session handling (Supabase Auth email/password, no public signup), bottom navigation shell with real routes, logout with confirmation dialog.

## Phase 3: Home dashboard
Summary cards (today's deliveries, payments received, customer outstanding), cash custody cards, quick actions. Real data comes from database views/functions, not from the app.

## Phase 4: Customers
Customer list with search, add/edit customer, customer account (history, billed, paid, outstanding), soft delete with type-name confirmation, archive/trash screen.

## Phase 5: Deliveries
Step-by-step delivery entry flow (see business rules), rate list (editable, prefill only), delivery list/detail/edit, soft delete.

## Phase 6: Payments and bills
Add payment (cash receiver: Business/Owner or Syed Ahmed), customer ledger update, PDF bill with Android share sheet.

## Phase 7: Cash custody
Two cash accounts, transfers (owner<->driver), balances and history.

## Phase 8: Purchases, diesel, expenses
Records and lists as designed; links per business rules.

## Phase 9: Services and projects (only if designed)
Transport, loading, demolition/excavation, land leveling, optional projects.

## Phase 10: Reports and backup
Daily/monthly reports, vehicle/driver breakdown, CSV export, any other designed screens.

## Phase 11: Polish and release
Empty/error states audit, performance, release APK build (`flutter build apk --release`), release notes.

## Rules for every phase
- Database first: migration + RLS + constraints + tests, then app code.
- Update `CHANGELOG.md` and tick the phase in `docs/DECISIONS_LOG.md` progress section.
