# TASKS

Rules: pick ONE unchecked task at a time, in order. Follow AGENTS.md. When a task is done, tick it, add short notes, and commit.
A task is done only when it passes the "Definition of done" in AGENTS.md (analyzed, tested, and actually used in the running app).

## Current status
- Current task: Milestone 0, task 1 (implementation complete; Android runtime verification pending SDK component download)
- Known bugs: none
- Notes for next agent: Flutter 3.50.1 SDK and Android project are set up. Run `flutter analyze` and `flutter test` pass. Android emulator was started, but closing it interrupted final APK launch while SDK components were downloading.

## Milestone 0: Setup
- [ ] 1. Create the Flutter project (`flutter create`), Android only. Set up the folder structure from ARCHITECTURE.md. Add the approved packages. App runs and shows a blank home screen.
- [ ] 2. Put `20261201000000_initial_schema.sql` in `supabase/migrations/`. After owner approval, apply it with `supabase db push`. Check in the dashboard that tables, view and RLS exist.
- [ ] 3. Owner steps (not for agents): in Supabase dashboard, disable public signup, create accounts for father, uncle and himself, set his own profile role to 'owner'.
- [ ] 4. Connect the app to Supabase using `--dart-define` (URL and anon key). Add `.env` to `.gitignore`. Show a simple connection check.
- [ ] 5. Money helper in `core/` using `decimal` (parse, format as PKR) with unit tests.

## Milestone 1: MVP (login, customers, deliveries, account)
- [ ] 6. Login screen (email + password), logout, keep user logged in, redirect logged-out users to login.
  - Done when: wrong password shows a clear message; logged-out user cannot reach other screens.
- [ ] 7. Customer list with search by name, showing balance from `customer_balances`.
  - Done when: list loads fast, search works, empty state is shown when there are no customers.
- [ ] 8. Add and edit customer (name required, phone optional).
- [ ] 9. Delivery entry screen: customer, date (default today), vehicle, item, quantity, unit, rate. Show the total after saving (from database).
  - Done when: entry takes 30 seconds or less, invalid input is rejected, large and decimal numbers work.
- [ ] 10. Customer account screen: all deliveries (newest first), total billed, total paid, balance. Soft delete and edit of a delivery.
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

## Open questions (owner must answer, see PRD.md section 7)
- UI language? Exact units? Rate per customer or per item? Bill format? Import old records or start fresh?
