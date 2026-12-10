# V1 Baseline, Known Gaps and Required Audit

## Source status
The owner subsequently supplied the complete Sadaqat app source ZIP, including the Flutter source tree, `pubspec.yaml`, tests and local Supabase migrations. Use `V1_AUDIT_REPORT.md` for the source-level audit and verify the live repository again before implementation. This document's original source-limitation note is superseded by that later source delivery.

## Documented V1 stack
- Flutter / Dart, Android only.
- Supabase PostgreSQL + Supabase Auth.
- `supabase_flutter`, Riverpod, GoRouter, `intl`, `decimal`, `pdf`, `printing`, `share_plus`.
- Direct Flutter-to-Supabase access; no Node/Express server in V1.
- RLS enabled for application tables.
- Public signup disabled.

## Documented V1 tables
- `profiles`
- `customers`
- `vehicles`
- `items`
- `item_prices`
- `brick_marks`
- `deliveries`
- `payments`

Documented view: `customer_balances`.
Documented RPCs:
- `customer_account_totals_for_date_range`
- `delivery_report_for_date_range`

Documented delivery row includes one load/delivery entry, customer, vehicle, item, loads, quantity, unit, rate, generated total, notes, soft-delete metadata and creator.
Documented payment row includes customer, date, amount, method, notes, soft-delete metadata and creator.

## Documented V1 known unfinished items
- Offline queue implementation exists but needs real Android device verification for offline entry and later sync.
- Family testing was deferred and remains outstanding.
- Emulator has intermittent customer-screen loading/rendering problems; owner reported the connected CPH2127 phone worked.
- Account totals may show loading state during refresh.
- Reminder note for selected customers was requested but not implemented.
- Import of pre-2027 register data was explicitly declined; start new digital records in 2027 and keep earlier history in paper registers.
- Some pricing/bill details remained open in V1 docs.

## Required audit checklist
Before implementation, inspect and report:

### App code
- Actual Flutter version, dependencies and folder structure.
- App entry, theme, router and authentication guard.
- Every screen and its route.
- Existing customer, delivery, payment, bill, report, CSV and offline flows.
- State management and repository patterns.
- Error/loading/empty states.
- Accessibility, text sizes and Android device behaviour.
- Whether V1 has uncommitted changes. Run `git status`; do not overwrite work.

### Database
- All migration files and migration history.
- Actual schema, constraints, indexes, triggers, generated columns and views.
- RLS policies and grants.
- Whether remote database has migrations not present locally.
- Existing test/QA data; do not modify or delete it.
- Confirm whether `profiles.role` is still used by app or RLS.

### Financial correctness
- Confirm `deliveries.total` is database-generated.
- Confirm `customer_balances` is authoritative for all-time balances.
- Confirm payment soft-delete behaviour and report exclusion.
- Inspect any current payment allocation logic (likely absent from V1 docs).
- Inspect offline queue idempotency and account binding.

### Output required before coding
Produce `V1_AUDIT_REPORT.md` with:
1. Existing feature matrix: working / partial / broken / unverified.
2. Current schema and data flow.
3. Safe additive migration proposal.
4. UI screen inventory.
5. Known risks and unresolved questions.
6. Ordered V2 implementation plan.
7. Exact files likely to change.
Wait for owner approval before broad changes.
