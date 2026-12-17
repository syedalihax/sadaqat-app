# Supabase, Auth (incl. Google) and Data Model

## General
- Supabase CLI and MCP are installed and logged in. Use them. Never ask for keys (see `.github/copilot-instructions.md`).
- Inspect the current schema first. All changes in `supabase/migrations/<timestamp>_<name>.sql`; never edit an applied migration.
- Every table: RLS on, policies for authenticated approved members only, anonymous denied, `id uuid default gen_random_uuid()`, `created_at`, `updated_at`, `created_by default auth.uid()`; soft delete (`deleted_at`, `deleted_by`) where deletion is allowed.
- Money: `numeric(14,2)` (rates may need more decimals) with CHECK constraints. Totals/balances come from views or functions. Multi-table operations (payment + cash movement, handover) are one RPC (atomic).
- Seed only reference data: 2 cash accounts (مالک کیش, سید احمد), vehicles, brick marks (HZR, NSR, 105, 102, 101), legacy rates (flagged unconfirmed), pumps list. Never seed fake customers or transactions in the real project.

## Auth
- Email + password (Supabase Auth) and **Google sign-in**. Public signup disabled: the owner creates/approves users.
- Password recovery uses the Android callback `sadaqatapp://auth/reset-password`. Add this exact URI under Supabase Dashboard > Authentication > URL Configuration > Redirect URLs; the app handles the recovery session and lets the user set a new password.
- Approved-member allowlist: table `profiles` (id = auth user id, email, display_name, role `owner` | `driver`, is_active). Policies use a function `is_member()` (user exists in `profiles` and `is_active`). A Google account that is not approved gets signed out and sees an Urdu error. Never rely only on the client for this.
- Google in Flutter: `google_sign_in` with `serverClientId` = the Web OAuth client ID, then `supabase.auth.signInWithIdToken(provider: OAuthProvider.google, idToken: ..., accessToken: ...)`. Verify the current steps in the Supabase docs (Auth > Social Login > Google) because package APIs change.
- Things only the owner can do (Google Cloud Console and Supabase dashboard). The agent must prepare exact instructions in Roman Urdu with the real values (package name, SHA-1 from `cd android && ./gradlew signingReport`, redirect URLs) and then continue with everything else using mock-free code behind a feature flag until the owner finishes:
  1. Create a Google Cloud project -> OAuth consent screen.
  2. Create OAuth clients: **Web** (client ID + secret go into Supabase > Authentication > Providers > Google) and **Android** (package name + SHA-1 of the debug keystore, later the release keystore).
  3. Put the Web client ID in `env.json` as `GOOGLE_WEB_CLIENT_ID`.
- Roles: owner = everything; driver (سید احمد) = Dumper Book, receive payment, cash handover only. Enforce in RLS and hide in UI. Syed Muhammed and Syed Ali = owner-level (assumption, logged).

## Proposed data model (review against the existing schema; adapt names, keep semantics)
- `profiles`, `cash_accounts` (owner_cash, driver_syed_ahmed), `vehicles`, `brick_marks`, `pumps`
- `customers` (name, phone, project_status active|completed, notes) and a special cash customer
- `rates` (item, measure/vehicle type, size/quality optional, rate, unit) with history
- `deliveries` (book dumper|general, entry_date, entry_time, customer_id nullable, sale_type credit|cash, material, size, quality, mark, vehicle_type, load_type full|half|freight, loads, rate, total, cash_account_id for cash sales, note)
- `services` (type leveling|kachra|demolition|transport, hours, rate, total, labour_cost, customer, sale_type, note)
- `payments` (customer_id, amount, method cash|easypaisa|jazzcash|bank, received_by, cash_account_id nullable, payment_date, note, receipt_no PR-)
- `cash_transfers` (from_account, to_account, amount, date, note, receipt_no CH-)
- `purchases` (material fields, vehicle_type, loads, rate, amount, paid_from owner_cash|driver_cash|non_cash, supplier_note, date)
- `diesel_purchases` (pump, litres, rate_per_litre, total, paid_from, pump_reference_rate, note, date)
- `expenses` (category diesel|labour|repairs|salary_other, book dumper|general, amount, paid_from, note, date, optional vehicle/project/purchase link)
- `projects` (name, customer_id nullable, status active|completed) with views for income, direct cost, profit
- `bills` (bill_no HB-, customer_id, period_from, period_to, include_old_balance, snapshot json of lines and totals)
- Views/functions: customer balance, today's totals per book, cash account balances (opening + receipts + transfers - expenses/purchases), reports by period.
- Cash balance rule: only cash payments, cash sales, transfers and cash-paid purchases/expenses touch `cash_accounts`; "non_cash" never does.
