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

### Work Version 2 - V2 planning and V1 audit

- Moved the ten V2 planning documents into `docs/v2-planning/` without merging or deleting them.
- Added the owner's Supabase CLI workflow instruction to the V2 handoff.
- Audited the Flutter source, local migrations, linked production migration history, schema metadata, RLS policies, tests, and V2 requirements.
- Added `docs/v2-planning/V1_AUDIT_REPORT.md` with the V1 inventory, current schema/security, V2 gaps, migration sequence, risks, and required owner decisions.
- Verification: `flutter analyze` passed; all 103 `flutter test` tests passed; all five local migration versions matched the linked database. Remote schema inspection used read-only Supabase CLI SQL; schema dump was unavailable because Docker/Podman is not installed. No app build, device test, or remote database write was performed.
- V2 implementation has not started and is waiting for owner approval.

### Work Version 3 - Equal access foundation (in progress)

- Owner approved the Phase 1 scope: make normal rate/mark editing and delivery soft-delete/restore available to all authenticated users.
- Added authenticated insert/update policies for item prices and update access for brick marks. Removed the owner-only delivery soft-delete trigger; existing owner-only hard-delete policies and anonymous denial are unchanged.
- Removed app role gates, added a removed-deliveries view and restore action, and kept active account totals/lists free of soft-deleted records.
- Added `20261210124337_equal_authenticated_business_access.sql`; after owner approval, applied it to the linked production project.
- Verification: `flutter analyze` passed; all 104 Flutter tests passed; `flutter build apk --debug` succeeded.
- Emulator test: restarted Medium Phone API 37 and fetched the linked project's public anon key with `supabase projects api-keys --output-format json`; it was passed only at runtime. The app loaded the customer list, refreshed balances, opened the rate list, and opened a customer account.
- Owner-approved remote dry-run contained exactly the access migration; `supabase db push --remote --yes` applied it. Remote migration history confirms it is applied. Read-only RLS catalog verifies authenticated rate/mark writes and delivery updates, with owner-only hard deletes unchanged.
- The removed-deliveries request failed while the emulator could not resolve external DNS. Read-only remote counts show 16 active and 0 removed deliveries; no business rows were changed. Restore behavior and authenticated use from a non-owner account remain unverified on-device.
- `flutter analyze` passed and all 104 Flutter tests passed again. Still pending: resolve emulator DNS/reachability and complete the remaining device checks. Keep this version in progress.
- The owner confirmed Phase 2 allocation behavior: oldest outstanding first, manual override when requested, and corrections by reverse-and-replace with a recorded reason. Payment-method standardization and non-cash destination rules remain open. The implementation is tracked under Work Version 4.

### Work Version 4 - Payment allocations (in progress)

- Added payment-to-delivery allocations with oldest-outstanding-first and manual allocation, plus an unallocated remainder message.
- Added reasoned reverse-and-replace allocation corrections and history in customer accounts.
- Added an idempotent database RPC for online/offline payment submission, a database RPC for delivery outstanding amounts, and guards against over-allocation, restoring payments beyond delivery totals, and changing amounts on records with allocation history.
- Added widget/repository coverage for manual allocations, remainder display, correction history, and offline payment retries.
- Verification so far: `flutter analyze` passed; all 108 `flutter test` tests passed; `flutter build apk --debug` succeeded.
- Applied all migrations, including the new allocation migration, to a temporary local PostgreSQL 17 database. Local SQL assertions passed for FIFO order, partial/manual allocation, unallocated remainder, retry idempotency, correction history, over-allocation rejection, payment restore and delivery-total protection, and concurrent allocation attempts.
- `20261210135357_payment_allocations.sql` is not applied to the linked production project. No production financial rows were created or changed. The new app flow has not been exercised against Supabase or on an Android device because its RPCs are not yet present remotely.
- Remains open pending separate approval to apply the migration and subsequent Android verification with approved QA data. No production push has been run.

### Next

**Work Version 5** is reserved for the next task after payment allocations.
