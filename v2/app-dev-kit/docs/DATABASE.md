# Database

## Linked project

- Project: `mobile app`
- Project ref: `wvjywzzywmvwlwtikqrs`
- Environment: production-linked test project

## V1 baseline

The linked project retains the seven V1 migrations and the existing public
business tables. Application business rows were removed before V2 work:

- `customers`
- `deliveries`
- `payments`
- `profiles`
- `vehicles`
- `items`
- `item_prices`
- `brick_marks`
- `payment_allocations`
- `payment_allocation_reversals`

## Phase 2

- No additive schema migration was required for email/password shell auth.
- Existing V1 RLS policies remain in place and business tables permit access
  only to authenticated users.
- One QA auth user was created for testing: `qa@sadaqat.test`.
- The QA profile role is `owner`.
- The QA account is testing data only.
- Cash accounts `Business/Owner` and `Driver Syed Ahmed` are seeded as reference
  rows in migration `20261215080000_v2_phase3_home.sql`.
- `cash_account_balances` is a database view and
  `home_dashboard_summary(date)` is the authenticated RPC used by the home
  dashboard. Both exclude soft-deleted ledger entries and use numeric values.
- Migration `20261215093000_v2_phase4_customers.sql` adds `deleted_at` and
  `deleted_by` audit columns to customers and excludes archived customers from
  `customer_balances`.
- Delivery migrations seed two tractors, dumper, five materials/services,
  five brick marks, and editable legacy prefill rates.

## Phase 11 cash payment consistency

- Migration `20261215140000_v2_phase11_payment_cash.sql` adds an authenticated
  RPC that records a customer payment and its cash-ledger entry atomically.
- Cash payments require one active custodian account. Non-cash methods cannot
  change physical cash balances.
- A partial unique index makes cash-ledger posting idempotent by payment ID.
- The existing `record_customer_payment` RPC remains unchanged for backward
  compatibility; the app now uses `record_customer_payment_with_cash`.
