# DATABASE

Database: Supabase PostgreSQL. The full SQL is in `supabase/migrations/20261201000000_initial_schema.sql`.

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
- `id`, `name` (unique), `default_unit`, `default_rate`, `is_active`, `created_at`
- Starter rows: Ret (Sand), Int (Bricks), Bajri (Gravel)

### deliveries (one row = one load delivered)
- `id`, `delivery_date`, `customer_id`, `vehicle_id`, `item_id`
- `quantity` (> 0), `unit` (text, e.g. trolley), `rate` (>= 0)
- `total` = round(quantity * rate, 2), calculated by the database (generated column). Never calculate or write it from the app.
- `notes`, `deleted_at` (soft delete), `created_by`, `created_at`, `updated_at`

### payments (money received)
- `id`, `customer_id`, `payment_date`, `amount` (> 0), `method` (default 'cash'), `notes`
- `deleted_at` (soft delete), `created_by`, `created_at`, `updated_at`

## View

### customer_balances
Per customer: `customer_id`, `name`, `phone`, `is_active`, `total_billed`, `total_paid`, `balance` (= total_billed - total_paid).
Rows with `deleted_at` set are ignored. Use this view for the customer list and account screens. Do not recompute balances in Dart.

## Relationships

```
customers 1---* deliveries *---1 items
                    *
                    |
                    1
                vehicles

customers 1---* payments
```

## Row Level Security summary

| Table | Read | Insert | Update | Delete (hard) |
|---|---|---|---|---|
| customers, vehicles, items, deliveries, payments | logged-in users | logged-in users | logged-in users | owner only |
| profiles | logged-in users | automatic (trigger) | owner only | n/a |

Logged-out users (anon) can access nothing.
In the app, "delete" on a delivery or payment means setting `deleted_at = now()` (soft delete). Hard delete is not used by the app.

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
