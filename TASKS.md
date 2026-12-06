# TASKS

Rules: pick ONE unchecked task at a time, in order. Follow AGENTS.md. When a task is done, tick it, add short notes, and commit.
A task is done only when it passes the "Definition of done" in AGENTS.md (analyzed, tested, and actually used in the running app).

## Current status
- Current task: Milestone 1, task 10 (customer account screen)
- Known bugs: Emulator sometimes renders partial/garbled text on the account screen or customer list after navigation or launch; scrolling makes it readable. Needs physical-device retest.
- Notes for next agent: Tasks 1 through 9d are complete. Pricing rules are in PRICING.md. Delivery examples and invalid/decimal input were verified on Android. Customer search refreshes when keyboard visibility changes, with a regression test. The owner confirmed the linked project has no real data and approved clearly named test records that will remain there. Two QA customer records have been added; Task 10's three-customer balance verification is still pending.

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
  - Emulator account checks: one populated and one empty account; edit form and delete confirmation opened, then canceled without saving. The owner approved QA records to remain on the linked project; two test customers were added. No test delivery was confirmed saved.
  - Fixed `/customers/new` matching the dynamic customer route; the router regression test confirms the form opens. Rebuilt the emulator app.
  - The emulator was no longer connected when resuming the test. The three-customer balance verification is incomplete; do not mark this task done.
  - Partial text appeared on first frame and after navigation, then cleared after scrolling; retest on a physical Android device.
  - The owner-only soft-delete migration has not been applied to production.
  - Done when: balance matches a manual calculation for at least 3 test customers.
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
