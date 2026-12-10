# DATABASE

Database: Supabase PostgreSQL. Schema changes are tracked in `supabase/migrations/`.
The initial schema is in `20261201000000_initial_schema.sql`; pricing and delivery
flow changes are in `20261205000000_pricing_and_delivery_flow.sql`. Owner-only
delivery soft-delete enforcement is in
`20261206000000_owner_only_delivery_soft_delete.sql`; customer account date-range
totals are defined in `20261207000000_customer_account_date_range_totals.sql`.
Equal authenticated access to rate/mark maintenance and delivery soft-delete/
restore is defined in `20261210124337_equal_authenticated_business_access.sql`.
Payment-to-delivery allocation tables, constraints and RPCs are defined in
`20261210135357_payment_allocations.sql`. This migration is local only and has
not been applied to the linked project.

## Rules for changing the database

- Never edit a migration that is already applied. Create a new one: `supabase migration new <name>`.
- Never run `supabase db reset` or any command that drops data. Never run `supabase db push` on the remote project without the owner's approval.
- Never delete tables, columns or rows unless the owner explicitly asks.
- Every new table must have Row Level Security enabled and policies.
- Update this file whenever the schema changes.

## Tables

### profiles
One row per login user (created automatically when a user is created in Supabase Auth).
- `id` (uuid, same as auth user id), `full_name`, `role` ('owner' or 'staff', default 'staff'), `created_at`
- The owner sets his own role to 'owner' once, in the Supabase dashboard (Table editor).

### customers
- `id`, `name` (required), `phone`, `address`, `notes`, `is_active`, `created_by`, `created_at`, `updated_at`

### vehicles
- `id`, `name` (unique), `type` ('tractor' or 'dumper'), `driver_name`, `is_active`, `created_at`
- Starter rows: Tractor 1, Tractor 2, Dumper

### items
- `id`, `name` (unique), `default_unit`, `default_rate`, `kind` ('product' or 'service'), `is_active`, `created_at`
- Starter rows: Ret (Sand), Int (Bricks), Bajri (Gravel)

### item_prices
Current pre-fill rates for each item and measure. Editing a rate affects new
deliveries only; the used rate is stored on the delivery.
- `id`, `item_id`, `unit`, `rate`, `redi_per_unit`, `asks_quantity`, `sort_order`, `is_active`, `created_at`, `updated_at`
- Logged-in users can read, insert, and update; hard delete remains owner-only.
- Seeded measures and rates are documented in `PRICING.md`.

### brick_marks
Factory marks shown during brick delivery entry.
- `id`, `name` (unique, uppercase and trimmed), `is_active`, `created_at`
- Logged-in users can read, add, and edit marks; hard delete remains owner-only.

### deliveries (one row = one load delivered)
- `id`, `delivery_date`, `customer_id`, `vehicle_id`, `item_id`
- `loads` (integer > 0), `quantity` (> 0), `unit` (measure), `rate` (>= 0)
- `mark` (brick factory mark), `variant` (brick quality or bajri size)
- `total` = round(loads * quantity * rate, 2), calculated by the database (generated column). Never write it from the app.
- `notes`, `deleted_at` (soft delete), `created_by`, `created_at`, `updated_at`

### payments (money received)
- `id`, `customer_id`, `payment_date`, `amount` (> 0), `method` (default 'cash'), `notes`
- `deleted_at` (soft delete), `created_by`, `created_at`, `updated_at`

### payment_allocations
Links a payment to a delivery. One payment can be split across deliveries and
one delivery can be paid by multiple payments. `amount` is positive and stored
to two decimal places. Existing payments remain valid without allocation rows;
no historical allocations are inferred.

### payment_allocation_reversals
Records a correction by linking the original allocation to its replacement
allocation and storing the reason. Allocation history is retained; only active
allocations count toward a delivery's outstanding amount.

## View

### customer_balances
Per customer: `customer_id`, `name`, `phone`, `is_active`, `total_billed`, `total_paid`, `balance` (= total_billed - total_paid).
Rows with `deleted_at` set are ignored. Use this view for the customer list and account screens. Do not recompute balances in Dart.

`customer_balances` continues to count each active payment once, regardless of
its allocation rows. Allocation changes do not change the customer's overall
balance.

For account date filters, RPC `customer_account_totals_for_date_range(customer_id,
start_date, end_date)` returns database-calculated billed, paid, and balance
totals for the inclusive dates. It runs as the signed-in user and remains
subject to table RLS. The matching deliveries and payments are filtered by their
own dates in the app's repository.

For daily and monthly reporting, RPC
`delivery_report_for_date_range(p_start_date, p_end_date)` returns
database-calculated delivery count, load count, billed total, payment count,
paid total, and a per-vehicle/driver breakdown for the inclusive dates.
Soft-deleted records are excluded. It runs as the signed-in user and remains
subject to table RLS. Monetary values are returned as decimal strings to
preserve their exact precision in JSON.

The pending allocation migration adds these authenticated RPCs:

- `record_customer_payment(...)` inserts a payment and its allocations in one
  transaction. Without manual allocations, it allocates to the oldest active
  outstanding deliveries first. Manual allocations are validated against both
  the payment amount and each delivery's remaining total. Repeating the same
  payment ID and details returns the saved result.
- `replace_payment_allocation(...)` reverses one allocation and creates a
  replacement for the same amount, requiring a reason.
- `customer_delivery_outstanding_balances(customer_id)` returns each active
  delivery's database-calculated outstanding amount.

The RPCs lock customer and delivery rows while validating and writing, preventing
concurrent payments from allocating more than a delivery's total. Direct
authenticated inserts/updates to the allocation tables are not granted.
Restoring a soft-deleted payment also checks that its allocations still fit
within each delivery's total.

## Relationships

```
customers 1---* deliveries *---1 items
                    *
                    |
                    1
                vehicles

customers 1---* payments 1---* payment_allocations *---1 deliveries
                                 |
                                 0..1 payment_allocation_reversals
items 1---* item_prices
```

## Row Level Security summary

| Table | Read | Insert | Update | Delete (hard) |
|---|---|---|---|---|
| customers, vehicles, items, deliveries, payments | logged-in users | logged-in users | logged-in users | owner only |
| item_prices | logged-in users | logged-in users | logged-in users | owner only |
| brick_marks | logged-in users | logged-in users | logged-in users | owner only |
| profiles | logged-in users | automatic (trigger) | owner only | n/a |
| payment_allocations | logged-in users | allocation RPC only | allocation RPC only | n/a |
| payment_allocation_reversals | logged-in users | correction RPC only | correction RPC only | n/a |

Logged-out users (anon) can access nothing.
In the app, "delete" on a delivery or payment means setting `deleted_at = now()` (soft delete). Hard delete is not used by the app.
All authenticated business users can soft-delete and restore deliveries. Soft-deleted
deliveries are excluded from customer balances and normal account delivery lists;
authenticated users can view and restore them from the customer account. Hard
deletes remain owner-only. Migration
`20261210124337_equal_authenticated_business_access.sql` removes the earlier
owner-only soft-delete trigger and widens rate/mark write policies; it does not
change anonymous access or hard-delete policies.

## Example queries (Supabase Flutter)

```dart
// Customer list with balances
supabase.from('customer_balances').select().eq('is_active', true).order('name');

// One customer's deliveries (newest first), not deleted
supabase.from('deliveries')
  .select('*, items(name), vehicles(name)')
  .eq('customer_id', customerId)
  .isFilter('deleted_at', null)
  .order('delivery_date', ascending: false);

// Soft delete
supabase.from('deliveries').update({'deleted_at': DateTime.now().toIso8601String()}).eq('id', id);
```
