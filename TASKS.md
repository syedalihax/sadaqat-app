# TASKS

Rules: pick ONE unchecked task at a time, in order. Follow AGENTS.md. When a task is done, tick it, add short notes, and commit.
A task is done only when it passes the "Definition of done" in AGENTS.md (analyzed, tested, and actually used in the running app).

## Current status
- Current task: Milestone 1, task 10 (customer account screen)
- Known bugs: Android emulator sometimes renders the customer screen as a large gray/blank area; needs physical-device retest. Customer account totals now show a loading state during refresh instead of briefly displaying cached totals.
- Notes for next agent: Tasks 1 through 9d are complete. Pricing rules are in PRICING.md. Delivery examples and invalid/decimal input were verified on Android. Customer search refreshes when keyboard visibility changes, with a regression test. The owner confirmed the linked project has no real data and approved clearly named test records that will remain there. Two QA customer records are present. Task 10's three-customer balance verification passed in the browser preview; edit/soft-delete and physical Android checks remain.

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
- [x] 9d. Verify examples on an Android emulator or phone: 2 x 4000 bricks x 20 = 160,000; 2 loads of single-tractor ret = 11,000; 12 redi zarang = 3,600; kachra double tractor = 2,500. Automated tests cover the calculations; manual device verification remains.
  - Done when: entry takes 30 seconds or less, invalid input is rejected, large and decimal numbers work, and the feature is used on Android.
- [ ] 10. Customer account screen: all deliveries (newest first), total billed, total paid, balance. Soft delete and edit of a delivery.
  - Account screen, database-sourced totals, delivery edit, and owner-only soft delete implemented. Manual balance checks for 3 test customers remain; owner approved QA rows on the linked project.
  - Web preview checks against the linked project: `Syed haji` showed Rs. 5,000 billed, Rs. 0 paid, Rs. 5,000 balance, matching one Rs. 5,000 delivery; `QA single` showed Rs. 10,000 billed/balance, matching four Rs. 2,500 deliveries; `qA empty` showed zero totals and no deliveries.
  - Added two approved QA deliveries to `QA single` (Kachra, double tractor, one load, Rs. 2,500 each, dated 04/12/2026 and 03/12/2026) to verify refreshed totals and newest-first ordering. QA rows are to remain on the linked project.
  - Found that cached account totals remained visible while the invalidated provider fetched fresh data. The account now shows a loading state during refresh; widget regression tests cover hiding old totals until fresh data arrives.
  - Edit form and remove confirmation opened; edit was canceled and removal was canceled. No delivery was edited or deleted. The owner-only soft-delete migration remains unapplied to the linked project, so actual deletion was not tested.
  - Three-customer balance verification is complete, but keep this task open until edit/soft-delete behavior can be fully verified without removing the owner's QA data; physical Android retest is also outstanding.
  - Fixed `/customers/new` matching the dynamic customer route; the router regression test confirms the form opens. Rebuilt the emulator app.
  - The emulator was no longer connected when resuming the test; Chrome web preview was used instead. Physical Android verification remains outstanding.
  - Partial text appeared on first frame and after navigation, then cleared after scrolling; retest on a physical Android device.
  - Latest emulator attempt: `Medium_Phone_API_37.0` came online and the app launched, but the customer screen showed a large gray/blank area; tapping Add customer did not navigate. No account flow was verified on this emulator run.
  - The owner-only soft-delete migration has not been applied to production.
  - Done when: balance matches a manual calculation for at least 3 test customers.
  - Current phone check: installed and launched the debug build on CPH2127 (Android 12); disabled Flutter's DEBUG ribbon in both app entry points. The phone display is not exposed as a computer-use window, so the owner should follow the on-device checklist below.
  - Phone checklist: confirm no DEBUG ribbon; log in; verify Syed haji Rs. 5,000 billed / Rs. 0 paid / Rs. 5,000 balance; verify QA single Rs. 10,000 / Rs. 0 / Rs. 10,000 with four Rs. 2,500 deliveries dated 06/12, 05/12, 04/12, 03/12/2026 newest first; verify qA empty has Rs. 0 totals and no deliveries; open and cancel a QA delivery edit; open and cancel the remove prompt without confirming Remove; revisit accounts and check totals remain fresh.
- [ ] 11. Test with the owner's family on a real Android phone. Collect feedback and fix bugs before moving on.

## Milestone 2: Payments and bills
- [ ] 12. Add payment (amount, date, method, notes); show in the customer account; balance updates.
- [ ] 13. Filter customer account by date range.
- [ ] 14. Bill PDF for a customer (date range): shop name, customer, rows, total, paid, balance.
- [ ] 15. Share the bill PDF on WhatsApp (share sheet).
- [ ] 16. Real-user test with the family. Fix bugs.

## Milestone 3: Reports, backup, offline
- [ ] 17. Daily summary and vehicle/driver report.
- [ ] 18. CSV export of all data (manual backup).
- [ ] 19. Offline queue for new deliveries and payments (simple; ask the owner before adding anything complex).
- [ ] 20. Real-user test and bug fixes.

## Milestone 4: Optional
- [ ] 21. Import of old register data (format decided with owner).
- [ ] 22. Reminders for large unpaid balances.

## Open questions (owner must answer, see PRD.md section 7 and PRICING.md section 7)
- Remaining pricing details, bill format, and whether to import old records or start fresh.
