# TASKS

Rules: pick ONE unchecked task at a time, in order. Follow AGENTS.md. When a task is done, tick it, add short notes, and commit.
A task is done only when it passes the "Definition of done" in AGENTS.md (analyzed, tested, and actually used in the running app).

## Current status
- Current task: Work Version 6 is complete. Owner-approved application table rows and all 3 Auth users were removed from the linked production Supabase project; Storage already had no buckets or objects. SQL verification shows all application/Auth user data tables are empty, with schema and migration history intact. No physical backups are available and PITR is disabled. Recreate login accounts and app reference data before using the app. Work Version 4 Android-specific allocation testing remains unverified; do not create another production QA payment.
- Work Version 7 (in progress): Added a project-scoped read-only Supabase MCP config for database/docs and set VS Code's Java language-server home to the installed Android Studio JDK 25. Both config JSON files parse and the JDK binaries exist. Supabase OAuth is not yet connected; VS Code UI actions were interrupted by active user input. The Java language-server warning could not be verified cleared, and the Java language-support extension was not listed in this VS Code profile.
- V2 audit report: [docs/v2-planning/V1_AUDIT_REPORT.md](./docs/v2-planning/V1_AUDIT_REPORT.md). Work Version 3 access changes and Work Version 4 payment allocations are in progress.
- Known issues: Android emulator sometimes renders or loads the customer screen incorrectly; the owner reports the app works correctly on the connected CPH2127 Android phone. Customer account totals show a loading state during refresh instead of briefly displaying cached totals. The temporary Chrome test needed in-memory replacements for Android-only storage channels; this is not permanent Web support. The emulator reinstall may have cleared phone-only offline queue data; whether any entries existed is unknown.
- Notes for next agent: Task 11 and 16 family testing were deferred by the owner and remain open, not done. Task 20 is only real-user testing; the owner skipped it, so record it as skipped, not completed. Task 21 import is not needed: keep pre-2027 records in the paper registers and start recording new data in the app in 2027. The owner requested a reminder with a note for selected customers only; this is not implemented. Task 12 is complete. Do not create another production QA payment. Android-specific allocation testing remains unverified.

### Work Version 3 checkpoint
- All signed-in users can edit rates and brick marks, and soft-delete or restore deliveries. Hard deletes remain owner-only; anonymous access is unchanged.
- Added a removed-deliveries list and restore action to customer accounts. Normal account totals and delivery lists continue to exclude soft-deleted rows.
- Added additive migration `20261210124337_equal_authenticated_business_access.sql`; after owner approval, applied it to the linked production project. Remote migration history and RLS catalog have been verified.
- Checks: `flutter analyze` passed; all 104 `flutter test` tests passed; `flutter build apk --debug` succeeded.
- Restarted the Medium Phone API 37 emulator and fetched the linked project's public anon key through `supabase projects api-keys --output-format json`; the key was passed only at runtime. The app loaded the customer list, refreshed balances, opened the rate list, and opened a customer account.
- Owner approved applying only `20261210124337_equal_authenticated_business_access.sql`; remote dry-run contained exactly that migration, then `supabase db push --remote --yes` applied it. Remote migration history confirms it is applied. RLS catalog confirms authenticated rate/mark writes, authenticated delivery updates, and owner-only hard deletes remain.
- The removed-deliveries request failed while emulator external DNS lookups failed; read-only remote counts show 16 active and 0 removed deliveries. No business rows were changed. Restore behavior and authenticated use from a non-owner account remain unverified on-device.
- The full 104-test suite and `flutter analyze` passed again. Keep Work Version 3 open until remaining device checks are completed.
- Owner confirmed Phase 2 allocation behavior: oldest outstanding first, manual override when requested, and correction by reverse-and-replace with a recorded reason. Payment methods remain unchanged and destination/custody rules remain open. The implementation is tracked under Work Version 4.
- Next: resolve emulator DNS/reachability and verify removed-delivery fetch/restore and access with a non-owner account without editing business data. Keep Work Version 3 open.

### Work Version 4 checkpoint
- Added payment-to-delivery allocations, oldest-outstanding-first allocation, manual allocation, unallocated remainder display, and reasoned reverse-and-replace corrections.
- Added idempotent payment RPC support for online and queued offline payments, per-delivery outstanding amounts, and database guards against over-allocation, restoring payments beyond delivery totals, or changing allocated payment/delivery values.
- Added regression coverage for payment allocation entry, offline retry payloads, account allocation history, and correction behavior.
- `DATABASE.md` documents the additive schema. Migration `20261210135357_payment_allocations.sql` was applied remotely with owner approval on 2026-12-11.
- Verification so far: focused payment/account tests and all 108 Flutter tests pass; `flutter analyze` is clean; debug APK build succeeds. All migrations applied successfully to a temporary local PostgreSQL 17 database. Local SQL checks cover FIFO ordering, manual partial allocation and remainder, stable-ID retry, correction history, over-allocation rejection, delivery-total and payment-restore guards, and two concurrent attempts against one delivery (one succeeds, one is rejected).
- The initial Android QA attempt could not safely enter text, so Save was not activated and no production rows changed during that attempt.
- The app remains Android-only. For the requested Chrome mobile test, a temporary Web copy used in-memory replacements for the Android storage channels; Supabase reads and writes were still made through the app's normal authenticated RPCs.
- In the approved Chrome test, saved a Rs. 2,000 manual allocation to the oldest Kachra delivery (03/12/2026). `record_customer_payment` returned HTTP 200. The account showed Rs. 10,000 billed, Rs. 4,501.50 paid, and Rs. 5,498.50 balance.
- Corrected that allocation to Kachra dated 06/12/2026 with reason `QA allocation correction test`. `replace_payment_allocation` returned HTTP 200. The account retained the reversal history; the 06/12 delivery has Rs. 2,000 allocated and Rs. 500 outstanding, while the other three deliveries have Rs. 2,500 outstanding each. The overall customer balance did not change.
- Found that paying from the customer list did not refresh its saved balance or invalidate cached account data. The list now invalidates account providers and refreshes the balance after successful payment, with a clear warning if refresh fails. Added widget tests for refresh-on-success, no refresh on an unsaved payment, and refresh-failure feedback.
- The generic Chrome refresh prompt was caused by the app's Android-only `MethodChannel` cache/queue stores being unavailable in Web, not by a failed Supabase request. The in-memory adapters existed only in the temporary test copy.
- Verification after the fix: `flutter analyze` passed, all 110 Flutter tests passed, and `flutter build apk --debug` succeeded. The production payment/allocation flow was exercised in Chrome; Android-specific end-to-end entry remains pending.
- Flutter's install command reported uninstalling the previous app version before installing the debug APK. This may have removed emulator-local login/session or queued offline data; whether any offline entries existed is unknown.
- Next: complete Android payment allocation and correction testing once a valid account session is available. Keep Work Version 4 open until then.

### Work Version 5 checkpoint
- Bumped the Android app version to 1.0.2+3 so the new APK can update the existing installation.
- Built the release APK using the linked production project's public anon key from Supabase CLI and the local bill contact settings; no key or contact values were added to source control.
- `flutter analyze` passed, all 110 Flutter tests passed, and the release APK built successfully.
- Verified package version, APK signature, matching signing certificate with the currently published APK, and zip alignment.
- Published the APK to https://sadaqat-app-download.vercel.app/. Obscura confirmed the production page and its APK link; the published APK was downloaded and its SHA-256 matched the local build.
- The APK has not been installed or exercised on a physical Android phone in this task. Owner phone QA is still needed; Work Version 4 remains in progress until Android allocation behavior is verified.
- Phone QA steps:
  1. Install the downloaded APK as an update; do not uninstall the old app or clear its data.
  2. Open the app and confirm the existing login/session and customer list still work; refresh the list.
  3. Open `QA single` without editing it. Confirm billed Rs. 10,000, paid Rs. 4,501.50, and balance Rs. 5,498.50.
  4. Check its Kachra delivery allocation details: the replacement allocation is Rs. 2,000 on 06/12/2026, leaving Rs. 500 outstanding; the other three deliveries each have Rs. 2,500 outstanding. Confirm the reversal/replacement history and correction reason are visible.
  5. Open a bill preview and confirm its customer, dates, totals, and contacts; do not share the private bill.
  6. With internet briefly off, try refresh and confirm a clear error; reconnect and refresh successfully. Do not save an offline test entry.
  7. Close and reopen the app, then confirm the account data still loads.
- Do not create another QA payment/delivery, submit a payment, or use delete/restore during this read-only test.

## Milestone 0: Setup
- [x] 1. Create the Flutter project (`flutter create`), Android only. Set up the folder structure from ARCHITECTURE.md. Add the approved packages. App runs and shows a blank home screen.
- [x] 2. Put `20261201000000_initial_schema.sql` in `supabase/migrations/`. After owner approval, apply it with `supabase db push`. Check in the dashboard that tables, view and RLS exist.
- [x] 3. Owner steps (not for agents): in Supabase dashboard, disable public signup, create accounts for father, uncle and himself, set his own profile role to 'owner'.
- [x] 4. Connect the app to Supabase using `--dart-define` (URL and anon key). Add `.env` to `.gitignore`. Show a simple connection check.
- [x] 5. Money helper in `core/` using `decimal` (parse, format as Rs.) with unit tests.

## Milestone 1: MVP (login, customers, deliveries, account)
- [x] 6. Login screen (email + password), logout, keep user logged in, redirect logged-out users to login.
  - Done when: wrong password shows a clear message; logged-out user cannot reach other screens.
- [x] 7. Customer list with search by name, showing balance from `customer_balances`.
  - Done when: list loads fast, search works, empty state is shown when there are no customers.
- [x] 8. Add and edit customer (name required, phone optional).
- [x] 9a. Add and apply pricing/delivery migration; update DATABASE.md.
- [x] 9b. Build the step-by-step delivery entry flow from PRICING.md, including customer search/add, delivery details, and database-returned total.
- [x] 9c. Build the owner-editable Rate List; staff can view but cannot edit rates or marks.
  - This initial owner-only access was superseded by Work Version 3, Phase 1: all authenticated users now have normal rate and mark edit access.
- [x] 9d. Verify examples on an Android emulator or phone: 2 x 4000 bricks x 20 = 160,000; 2 loads of single-tractor ret = 11,000; 12 redi zarang = 3,600; kachra double tractor = 2,500. Automated tests cover the calculations; manual device verification remains.
  - Done when: entry takes 30 seconds or less, invalid input is rejected, large and decimal numbers work, and the feature is used on Android.
- [x] 10. Customer account screen: all deliveries (newest first), total billed, total paid, balance. Soft delete and edit of a delivery.
  - Account screen, database-sourced totals, delivery edit, and owner-only soft delete implemented. The owner approved QA records for verification.
  - Work Version 3, Phase 1 supersedes the owner-only restriction; authenticated users now have soft-delete and restore access.
  - Web preview checks against the linked project: `Syed haji` showed Rs. 5,000 billed, Rs. 0 paid, Rs. 5,000 balance, matching one Rs. 5,000 delivery; `QA single` showed Rs. 10,000 billed/balance, matching four Rs. 2,500 deliveries; `qA empty` showed zero totals and no deliveries.
  - Added two approved QA deliveries to `QA single` (Kachra, double tractor, one load, Rs. 2,500 each, dated 04/12/2026 and 03/12/2026) to verify refreshed totals and newest-first ordering. The owner later removed the QA customers after completing phone tests.
  - Found that cached account totals remained visible while the invalidated provider fetched fresh data. The account now shows a loading state during refresh; widget regression tests cover hiding old totals until fresh data arrives.
  - The owner reports he tested delivery add, edit-save, and remove successfully on his phone, in addition to customer add/edit/remove.
  - Fixed `/customers/new` matching the dynamic customer route; the router regression test confirms the form opens. Rebuilt the emulator app.
  - Earlier emulator attempts were incomplete; Chrome web preview was used for initial account verification. The owner later completed account testing on his physical Android phone.
  - Latest emulator attempt: `Medium_Phone_API_37.0` came online and the app launched, but the customer screen showed a large gray/blank area; tapping Add customer did not navigate. No account flow was verified on this emulator run.
  - Done when: balance matches a manual calculation for at least 3 test customers.
  - Phone check: installed and launched the debug build on CPH2127 (Android 12); disabled Flutter's DEBUG ribbon in both app entry points. The owner reports the phone checklist and account/delivery flows all passed. QA customers were removed by the owner after testing.
- [ ] 11. Test with the owner's family on a real Android phone. Collect feedback and fix bugs before moving on.
  - Deferred by owner until the app features are complete. Keep unchecked and return to it before the final family test in task 16.

## Milestone 2: Payments and bills
- [x] 12. Add payment (amount, date, method, notes); show in the customer account; balance updates.
  - Implemented payment entry and account listing using the existing payments table and customer_balances view; no database migration or schema change.
  - Whole-rupee displays omit `.00`; non-zero decimal amounts retain their decimals. Brick Rate List continues to show two decimal places.
  - Chrome preview rejected zero, amounts with more than 2 decimal digits, and amounts over the database limit.
  - With owner approval, saved a Rs. 1.50 Cash payment dated 07/12/2026 with note `QA payment test` to `QA single`. Account showed billed Rs. 10,000, paid Rs. 1.50, balance Rs. 9,998.50; customer list reflected the same updated balance.
  - Reloaded the app and reopened the account; the saved payment, notes, paid total and balance persisted.
  - `flutter analyze`, full `flutter test` suite (60 tests), and `flutter build apk --debug` pass. Manual payment was tested in the Chrome preview, not on the phone.
- [x] 13. Filter customer account by date range.
  - Added inclusive date filters for deliveries and payments; billed, paid, and balance totals come from a security-invoker database RPC.
  - Added a test verifying the selected bounds reach the repository. `flutter analyze`, all 61 `flutter test` cases, and `flutter build apk --debug` pass.
  - With owner approval, applied both pending migrations (including the earlier owner-only delivery soft-delete rule) to the linked project and verified migration history and RPC execution grants.
  - Tested on the Android emulator: 03/12–06/12 showed Rs. 10,000 billed and the four in-range deliveries; 07/12 showed the Rs. 1.50 payment only; 10/12–11/12 showed zero totals and empty lists; Clear restored all-time totals (Rs. 10,000 billed, Rs. 1.50 paid, Rs. 9,998.50 balance). Read-only database sums matched.
  - Emulator still shows intermittent text-rendering artifacts around the filter and totals; the date selection, results, and reset worked. The previously reported emulator rendering issue remains known.
- [x] 14. Bill PDF for a customer (date range): shop name, customer, rows, total, paid, balance.
  - Owner provided the shop name and two business contacts; no logo or serial number. Contact values are supplied at build time and are not stored in the repository.
  - Added the approved `pdf` and `printing` packages. The PDF includes the shop heading and contacts, customer and date range, delivery rows, and database-provided billed, paid, and balance totals.
  - Verified on the Android emulator for all dates, 03/12–06/12 (four deliveries), and the empty 10/12–11/12 range. The zero-value empty bill rendered correctly; the Android print preview opened and was cancelled without saving.
  - PDF tests cover normal and empty bills, a very large total, and missing bill details. `flutter analyze`, all 67 tests, and `flutter build apk --debug` pass.
- [x] 15. Share the bill PDF on WhatsApp (share sheet).
  - Added a share-sheet button that sends the generated bill PDF with its customer-specific filename and PDF MIME type.
  - Automated tests verify the shared PDF payload and an error message when sharing fails. The earlier phone APK lacked the required Supabase build-time settings; rebuilt with the linked project's public key and bill settings, and documented the required APK build flags in README.md.
  - Installed the configured debug APK on the owner's CPH2127. Owner confirmed the app works on the phone.
- [ ] 16. Real-user test with the family. Fix bugs.
  - Family testing remains deferred until the app features are complete, per the owner's earlier instruction; return to this at task 20.

## Milestone 3: Reports, backup, offline
- [x] 17. Daily summary and vehicle/driver report.
  - Added daily and monthly summaries for deliveries, loads, billed totals, payments, and paid totals, plus vehicle/driver breakdowns.
  - Totals come from the security-invoker database RPC; it excludes soft-deleted records and returns money as decimal strings to preserve precision.
  - Applied the additive RPC migration to the linked project after confirming the dry run contained only this migration.
  - `flutter analyze` is clean, all 80 Flutter tests pass, and the configured debug APK builds successfully.
  - Used the feature on the Android emulator: checked a populated day and month, plus empty month and day periods. The report screen rendered correctly; no records were changed.
- [x] 18. CSV export of all data (manual backup).
  - Added timestamped CSV exports for profiles, customers, vehicles, items, item prices, brick marks, deliveries, and payments. Inactive and soft-deleted records are included; login credentials and the derived balance view are not.
  - Exports are paginated, UTF-8 encoded, escaped for CSV/spreadsheet safety, and shared through Android's share sheet. The screen warns that the files contain private business data.
  - `flutter analyze` is clean, all 88 Flutter tests pass, and the configured debug APK builds successfully.
  - Used the export on the Android emulator; it prepared and displayed all 8 files in the share sheet. Dismissed the sheet without sending or saving the data.
- [ ] 19. Offline queue for new deliveries and payments (simple; ask the owner before adding anything complex).
  - Implemented phone-private persistence for delivery and payment entries, stable UUIDs for idempotent retries, same-account-only sync, pending-count/manual retry, and automatic retries on app resume.
  - Added tests for queue serialization, stable-ID retry, account mismatch, server rejection, offline delivery/payment entry, storage failure, and manual retry. `flutter analyze` is clean; the full Flutter test suite passes; the configured debug APK builds and installs on the emulator.
  - Emulator manual testing is still blocked: the customer screen failed to load data and the delivery screen remained loading. The owner asked to shut down the Android emulator; no phone is connected. No cloud records were changed. Verify offline entry and later sync on a working Android device before marking this task done.
  - Built the configured release APK, verified its signature, and deployed a public download page at https://sadaqat-app-download.vercel.app/. The page and APK endpoint return HTTP 200. This does not complete the pending on-device offline verification.
  - Fixed the release manifest's missing INTERNET permission, rebuilt the APK, and redeployed it to the same URL. The APK manifest now declares the permission; the latest URL checksum matches the local build. `flutter analyze` is clean and all 97 tests pass; phone login still needs family confirmation.
  - Added per-user phone-local caching for customer names and delivery options. The customer screen now offers a refresh button for both datasets; cached balances are not stored or shown, and customer account history remains online-only. Cached delivery options show their last update time because rates may have changed.
  - The full Flutter suite passes (103 tests), `flutter analyze` is clean, and `flutter build apk --debug` succeeds. This session has no connected Android phone, so verify first online load, offline restart, queued delivery/payment, and later sync on a phone before marking this task done.
  - Built release version 1.0.1+2 (versionCode 2) with the linked project's public Supabase key and configured bill settings. Its signing certificate matches the previous APK. Deployed the updated APK to https://sadaqat-app-download.vercel.app/; the page and APK endpoint return HTTP 200, and the downloaded APK checksum matches the local build. Phone installation and offline use still need verification.
- [ ] 20. Real-user test and bug fixes.
  - This is only family real-user testing and bug fixes, not a feature. The owner skipped it; testing was not performed and this task is not complete.
  - Prepared [family-phone-test-checklist.pdf](./family-phone-test-checklist.pdf) with 40 phone checks and 10 feedback questions. Family testing has not yet been performed.

## Milestone 4: Optional
- [ ] 21. Import of old register data (format decided with owner).
  - Not needed per owner. Keep pre-2027 records in the paper registers and start recording new data in the app in 2027. Do not build an import feature.
- [ ] 22. Reminder note for selected customers.
  - Requested by the owner: choose specific customers and set a reminder date with a note for that customer. Do not create reminders for every customer or trigger them based on balance. Not implemented.

## Open questions (owner must answer, see PRD.md section 7 and PRICING.md section 7)
- Remaining pricing details and bill format.
