# Project Work Versions

These work-version numbers track project tasks and their commits. They are
separate from the Android app version in `pubspec.yaml`.

## Rules

- All project work through commit `1059a2a` belongs to **Work Version 1**.
- Starting with the next task, assign each task the next number in order:
  Version 2, Version 3, Version 4, and so on. Never reuse or skip a number.
- Keep all commits for one task under that task's version. Start each commit
  subject with `Version N:`.
- Update this history when a version's work is committed. Record what changed
  and what was actually tested; do not mark unfinished app tasks complete just
  because they are part of a version.

## History

### Work Version 1 - existing project baseline

Baseline: all work committed through `1059a2a` (`Publish offline caching
release APK`). This includes the app foundation and Supabase setup, login,
customers, deliveries, accounts and payments; date filters, bills and sharing;
reports and CSV exports; the offline entry queue and local reference-data
caching; and the public APK download page.

The configured Android release is **1.0.1+2**. Its APK signing certificate
matches the previously published APK. The production download page and APK
endpoint returned HTTP 200, and the downloaded APK checksum matched the local
build.

The recorded automated checks include a clean `flutter analyze`, 103 passing
Flutter tests, and a successful debug APK build. Phone verification of offline
restart, queued delivery/payment, and later sync is still outstanding. Family
testing also remains outstanding; see `TASKS.md`.

### Next

**Work Version 2** is reserved for the next task after this baseline. Add its
actual scope and verification results here when that task is committed.
