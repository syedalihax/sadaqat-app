# Autonomous Development Loop

The owner wants YOU to develop, test and debug by yourself and ask for almost no permissions.

## Loop (repeat until the phase is complete)
1. Take the next item from `docs/05_BUILD_PLAN.md`. Write a 3-6 line plan in the chat (no approval needed) and start.
2. Implement (migration first when data is needed).
3. Checks, fix every failure, re-run until green:
   a. `dart format .` and `flutter analyze` (no errors, no warnings)
   b. `flutter test` (unit tests for money/balance logic, widget tests for key screens incl. Urdu text and RTL)
   c. `flutter build apk --debug --dart-define-from-file=env.json`
   d. Supabase checks via CLI/MCP: RLS on every table, anonymous access denied, constraints reject invalid data.
4. Visual check against the design (when an emulator/device exists: `adb devices`): run the app, open the screen, capture it (`adb exec-out screencap -p > build/shots/NN.png`), open `design/screenshots/NN_*.png` next to it, list every visible difference (text, colors, spacing, radius, shadows, icons, order, RTL direction) and fix them. Up to 3 rounds per screen. If no device exists, say so honestly and do not claim a visual check.
5. Commit (`git add -A && git commit -m "..."`).
6. Continue with the next item immediately. Do not wait for the owner.

## Stop and report only when
The phase is complete, or you are blocked by something only the owner can do (Google Cloud console, destructive action, missing business rule). Then ONE report in short Roman Urdu:
- Kya bana
- Kya check kiya (exact commands and results; what could NOT be verified)
- Owner ko phone par kya dekhna hai (max 5 points)
- DECISIONS_LOG mein kya likha
- Agla step
- At most one question

## Definition of done for a screen
- Same as the design screenshot (differences listed and justified).
- All text Urdu from the design; RTL correct; numbers and dates formatted as specified.
- Loading, empty, error states exist; real data connected (no sample values); RLS-safe queries.
- No overflow at 360/390/412 px; works at font scale 1.3.
- analyze/test pass, debug APK builds, committed, CHANGELOG updated.

## Debugging rules
- Read real errors yourself (`flutter run` output, `adb logcat`, Supabase logs). Never ask the owner to paste logs.
- Root cause first. If the same fix fails 3 times, re-read the docs/design/code and change approach; note it in DECISIONS_LOG.md.
- Never delete or weaken a failing test without explaining why.

## APK
Debug: `flutter build apk --debug --dart-define-from-file=env.json`. Release: `flutter build apk --release --dart-define-from-file=env.json`; output in `build/app/outputs/flutter-apk/`.
