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
- On 2026-12-11, the owner approved applying `20261210135357_payment_allocations.sql` and a Rs. 2,000 QA payment test on `QA single`. The migration was applied to the linked production project; remote migration history confirms it. Both new tables have RLS enabled, and all three RPCs have authenticated execute privileges.
- Built and installed the configured debug APK on the Medium Phone API 37 emulator. After the owner signed in, `QA single` loaded with four outstanding deliveries. Text entry could not be completed safely through the emulator control interface, and Save was not activated. No QA payment or allocation was recorded. Read-only verification confirms `QA single` remains at Rs. 10,000 billed, Rs. 2,501.50 paid, Rs. 7,498.50 balance, with zero allocations.
- `flutter analyze` passed; all 108 `flutter test` tests passed; the configured debug APK build succeeded. Isolated PostgreSQL checks already passed for FIFO/manual allocation, retry idempotency, correction history, over-allocation rejection, payment restore and delivery-total protection, and concurrent allocation attempts.
- The Flutter install command reported uninstalling the previous app version; this may have cleared emulator-local session or offline queue data. Whether queued entries existed is unknown. No production business rows were changed during device testing.
- At the owner's request, generated a temporary web scaffold outside the repository and built the app for Chrome. The 393x873 mobile viewport rendered the login screen and input fields. Chrome had no authenticated app session, so allocation entry/correction was not exercised. Temporary files and server were removed; the repository remains Android-only.
- Later, the owner requested continuing the Chrome mobile test. A temporary Web-only copy used in-memory replacements for Android `MethodChannel` storage; Supabase requests continued through the signed-in app.
- Saved the approved Rs. 2,000 payment to `QA single`, manually allocated to the oldest Kachra delivery dated 03/12/2026. The payment RPC returned HTTP 200. Refreshed account totals were Rs. 10,000 billed, Rs. 4,501.50 paid and Rs. 5,498.50 balance.
- Corrected the allocation to the 06/12/2026 Kachra delivery with reason `QA allocation correction test`; the correction RPC returned HTTP 200. The account displays the original reversal and replacement history. The replacement delivery has Rs. 2,000 allocated and Rs. 500 outstanding; the other three each have Rs. 2,500 outstanding. Overall customer balance remained unchanged.
- The Chrome flow exposed stale customer/account data after a payment launched from the customer list. The list now invalidates account providers and refreshes its balance after a successful save, and warns if that refresh fails. Widget tests cover successful refresh, unsaved payment, and refresh failure.
- The initial Chrome refresh prompt was due to Android-only `MethodChannel` cache/queue stores being unavailable on Web. In-memory adapters were used only in the temporary test copy; the Android-only architecture is unchanged.
- After the fix, `flutter analyze` passed, all 110 Flutter tests passed, and `flutter build apk --debug` succeeded. Work Version 4 remains in progress until Android-specific payment/allocation entry is verified. Do not create another production QA payment.

### Work Version 5 - Release build for phone testing

- Bumped the Android app version to **1.0.2+3** so the APK can update the
  existing installation.
- Built a configured release APK using the linked production project's public
  anon key retrieved with Supabase CLI and local bill contact settings. No
  private key or contact values were added to source control.
- Verification: `flutter analyze` passed; all 110 Flutter tests passed; the
  release APK build succeeded; package version is 1.0.2 with version code 3;
  APK signature and zip alignment passed; its signing certificate matches the
  previously published APK.
- Published to https://sadaqat-app-download.vercel.app/. Obscura confirmed the
  production page and APK link. Downloaded the published APK and verified its
  SHA-256 matches the local release.
- Physical phone installation and manual QA have not yet been performed.
  Work Version 4 allocation testing remains open until the Android flow is
  verified; do not create another production QA payment.

### Work Version 6 - Owner-approved Supabase data removal

- The owner approved removing all application records, Auth users, and Storage
  objects from the linked production project `mobile app`
  (`wvjywzzywmvwlwtikqrs`), while retaining its schema and Supabase-managed
  system metadata.
- Read-only inventory found 5 customers, 15 deliveries, 6 payments, 3 profiles,
  3 Auth users, 3 vehicles, 5 items, 15 item prices, 5 brick marks, 5 payment
  allocations, and 2 allocation reversals. Storage has no buckets or objects.
- Used Supabase CLI to delete the rows from all application tables in a single
  transaction. Deleted all 3 Auth users through the Auth admin API; their
  profiles, identities, sessions, and refresh tokens are also gone.
- Post-removal SQL verification confirms all application tables, Auth users,
  and Auth identity/session tables have 0 rows. Storage buckets and objects
  remain at 0. The 7 migration-history rows and schema remain intact.
- `supabase backups list` reports no physical backups; PITR is disabled. No
  Supabase-managed logs, configuration, or schema were deleted.
- App login and reference data must be recreated before normal use. No Flutter
  code changed; verification was limited to the remote database and Auth data.

### Work Version 7 - Supabase MCP and Java runtime setup (in progress)

- Added `.vscode/mcp.json` for the linked project, scoped to read-only database
  and docs features. No credential or access token is stored in the repository.
- Set the VS Code user setting `java.jdt.ls.java.home` to Android Studio's JDK
  25. Verified the JDK's `java.exe` and `javac.exe` are present and runnable.
- Verification: MCP and VS Code settings JSON parse successfully. OAuth
  authorization was not completed because VS Code UI actions were interrupted
  by active user input. The Java language-server warning could not be verified
  cleared; the Java language-support extension was not listed in the VS Code
  profile. `flutter doctor` was unavailable because Flutter is not on this
  shell's PATH. No remote database operation was performed.
- Keep this version open until OAuth is authorized and the Java warning is
  verified cleared or its remaining cause is identified.

### Next

**Work Version 8** is reserved for the next task after Work Version 7 is done.
