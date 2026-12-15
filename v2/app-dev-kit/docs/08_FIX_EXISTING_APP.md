# Fix the Existing App to Match the Approved Designs

Use this when the project folder already contains an app built from an older, wrong brief (English UI, wrong screens, wrong navigation). The goal is NOT a blind rewrite: keep what is correct (Supabase connection, working data logic, tests) and fix or replace everything that does not match `design/` and the docs.

## R0: Inspect (no questions yet)
`git status`, `git log --oneline -20`, project tree, `pubspec.yaml`, routes, DB schema via MCP/CLI (tables, RLS, functions). Create a safety commit: `git add -A && git commit -m "snapshot before design alignment"`.
Then ask the owner exactly ONE question: "Database mein asli business data hai ya sirf testing ka data?"
- Only testing data: you may replace the schema with a new baseline migration set (drop old test tables in a NEW migration) if that is cleaner. Back up first with `supabase db dump`.
- Real data: additive migrations only; map old tables to the new model.

## R1: Gap report -> `docs/GAP_REPORT.md`
For each of the 25 screens: exists? route? matches design? language Urdu/RTL? works with real data? list concrete problems. Also global gaps: language/RTL, fonts, theme tokens, icons, bottom nav (5 tabs), Google login, roles, database model, tests, hard-coded sample values. Rank by impact.

## R2: Foundation fixes
Urdu + RTL + ARB, formatters, fonts, theme tokens, ClayDecoration and shared widgets, Phosphor icons, 5-tab shell and routes, Google sign-in (with the owner steps from `07_SUPABASE_AND_AUTH.md`).

## R3: Screens, in `docs/05_BUILD_PLAN.md` order
For each screen: compare with the design, fix or rebuild the UI to match, connect real data, run the loop in `docs/06_AUTONOMOUS_LOOP.md`, commit.

## R4: Database alignment
Bring schema, RLS, views and RPCs in line with `07_SUPABASE_AND_AUTH.md`. Migrate existing data if it is real.

## R5: Final pass
Full walk-through of all 25 screens on an emulator with screenshots next to the designs, tests, release APK, updated `CHANGELOG.md`, `docs/DECISIONS_LOG.md`.

Report to the owner (Roman Urdu) after R1 (short summary of gaps), after R2, and then after each group of screens from the build plan.
