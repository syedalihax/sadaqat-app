# Autonomous Development Loop

The owner wants YOU to do development, testing and debugging by yourself and to ask for the minimum permissions.

## Loop (repeat until the phase is complete)
1. Pick the next item from `docs/03_BUILD_PLAN.md`. Write a 3 to 6 line plan in the chat (no approval needed) and start.
2. Implement (database migration first when data is needed).
3. Run checks in this order, fix every failure, re-run until green:
   a. `dart format .` and `flutter analyze` (zero errors and zero warnings)
   b. `flutter test` (unit tests for money/calculation logic, widget tests for key screens)
   c. `flutter build apk --debug`
   d. Supabase checks via CLI/MCP: RLS enabled on every table, anonymous access denied, constraints work (try an invalid insert, expect failure).
4. Visual check (when possible): if `adb devices` or `flutter devices` shows an emulator/device, run the app, open the screen, capture it (`adb exec-out screencap -p > build/shots/NN.png`), compare with `design/screenshots/NN_*.png`, list differences, fix, repeat up to 3 rounds. If no device is available, say so; do not claim a visual check.
5. Commit (`git add -A && git commit -m "..."`).
6. Continue with the next item immediately. Do not wait for the owner.

## When to stop and report
- The phase is complete, or
- You are blocked by something only the owner can provide (missing design, business rule not in docs, destructive action).
Then write ONE report (Roman Urdu, short):
- Kya bana (what was built)
- Kya test/check kiya (exactly which commands/checks ran and passed; what could NOT be verified)
- Owner ko phone par kya dekhna hai (max 5 bullet points)
- Assumptions/DECISIONS_LOG additions
- Agla step
- At most one question.

## Definition of done for a screen
- Matches the design screenshot (or differences are listed and justified).
- Loading, empty, error states exist.
- Real data connected (no hard-coded sample values) with RLS-safe queries.
- No overflow at 360/390/412 px widths, works with large system font scale (1.3).
- `flutter analyze` and `flutter test` pass, debug APK builds.
- Committed, CHANGELOG updated.

## Debugging rules
- When something fails, read the real error, find the root cause, fix it, re-run. Do not ask the owner to paste logs: read them yourself (`flutter run` output, `adb logcat`, Supabase logs via CLI/MCP).
- If the same fix fails 3 times, stop guessing: re-read the relevant docs/design/code, try a different approach, and note the issue in DECISIONS_LOG.md.
- Never "fix" a failing test by deleting or weakening it without explaining why.

## Build the APK
- Debug: `flutter build apk --debug --dart-define-from-file=env.json`
- Release: `flutter build apk --release --dart-define-from-file=env.json` (output: `build/app/outputs/flutter-apk/`). Signing setup only when the owner asks for a Play Store release.
