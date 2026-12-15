# AGENTS.md — shared rules for every coding agent (Copilot, Gemini, Codex, Claude, etc.)

Read `.github/copilot-instructions.md` first; the same rules apply to all agents. This file adds project workflow.

## Project
Android mobile app (Flutter + Supabase) for a family construction-material supply business in Quetta, Pakistan. Replaces paper registers. Full context: `docs/00_PROJECT_BRIEF.md`.

## Source-of-truth order
1. Owner's latest message
2. `design/` (screens) for UI
3. `docs/01_BUSINESS_RULES.md` for business logic
4. `docs/03_BUILD_PLAN.md` for order of work
If two sources conflict, follow the higher one and log the conflict in `docs/DECISIONS_LOG.md`.

## Tech stack (fixed unless there is a strong reason; log any change)
- Flutter (stable), Dart, Android only for now
- Supabase (Postgres + Auth + RLS) accessed directly from the app with `supabase_flutter`. No separate Node/Express backend.
- State: `flutter_riverpod`. Navigation: `go_router` (real routes, bottom navigation shell, back button works).
- Money: `decimal` package. Formatting: `intl`.
- Icons: see `docs/02_DESIGN_RULES.md`.
- Feature-first structure: `lib/core/` (theme, widgets, utils, supabase), `lib/features/<feature>/{data,domain,presentation}`.

## Git
- Work on branch `main` unless told otherwise. Commit after each finished screen/feature with a clear English message. Never rewrite history.
- Keep `CHANGELOG.md` updated. Version in `pubspec.yaml` starts at `0.1.0`.

## Definition of done for a screen
See `docs/04_AUTONOMOUS_LOOP.md` section "Definition of done".

## Brand name
The product name is NOT final. Use a single constant `kAppName` in `lib/core/constants/app_info.dart`. If a design shows a brand name/logo text, treat it as placeholder and use `kAppName`.
