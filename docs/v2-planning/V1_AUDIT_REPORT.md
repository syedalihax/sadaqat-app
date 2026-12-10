# V1 Audit Report for Biznify V2

Audit date: 2026-12-10

Scope: Read-only review of the Flutter app, local migrations, linked Supabase schema and policies, tests, and V2 handoff documents.

## Executive summary

V1 is an existing Flutter/Supabase app, not a blank project. The source already has feature-first folders and working implementations for its documented customer, delivery, payment, bill, report, backup, and offline-queue flows. Preserve these flows and extend them incrementally; a source-folder reorganization or V1 rewrite is not needed.

The local migration files and linked database migration history match at all five versions. A read-only Supabase CLI schema inspection also confirmed the eight documented business tables, `customer_balances`, the two reporting/account RPCs, and the currently deployed RLS policies. No schema writes or production data changes were made.

The main V2 foundation conflict is permissions: V1 has `owner`/`staff` restrictions in both Flutter UI and database RLS/triggers, while V2 requires equal access for every authenticated business user. This must be changed in a new additive migration and matching UI/tests, without weakening anonymous denial or removing individual authentication and attribution.

## Existing V1 feature inventory

| Area | Source evidence | Audit status |
|---|---|---|
| Login and session routing | `lib/features/auth/ui/login_screen.dart`, `lib/app/router.dart` | Implemented; automated tests pass. |
| Customer search and add/edit | `lib/features/customers/` and customer routes | Implemented; automated tests pass. |
| Delivery entry, edit, rate list and marks | `lib/features/deliveries/` and delivery routes | Implemented; automated tests pass. |
| Customer ledger, totals and date filter | `CustomerAccountRepository`, `customer_balances`, date-range RPC | Database totals are authoritative; automated tests pass. |
| Payments | `PaymentRepository`, payment entry and account history | Implemented, but method is free text and there is no allocation or cash receiver. |
| Bill PDF and share sheet | `lib/features/bills/` | Implemented; automated tests pass. PDF tests emit Helvetica Unicode-support warnings; tests still pass. |
| Daily/monthly delivery and vehicle reports | `lib/features/reports/` and report RPC | Implemented; automated tests pass. |
| CSV backup | `lib/features/backup/` | Exports the eight current tables; new V2 tables will need inclusion. |
| Offline delivery/payment queue and reference cache | `lib/features/offline_queue/` | Implemented in source with automated tests; real-device offline entry and later sync remain unverified in `TASKS.md`. |

The current app routes are login, customer list, customer create/edit/detail, payment entry, bill preview, delivery create/edit, rate list, reports, and CSV backup. There are no current routes or feature modules for payment allocation, cash custody, purchases, expenses, or projects.

## Current app and folder structure

- Flutter/Dart, Android, Supabase Auth/PostgreSQL, Riverpod, GoRouter, `intl`, `decimal`, PDF/printing, and sharing are present in `pubspec.yaml`.
- The existing manifest also includes `material_ui`, which is not listed in the approved packages in `ARCHITECTURE.md`; it is part of the current V1 baseline and was not changed.
- Current visible app title is **Hisaab Kitab**; the package name is `sadaqat_app`. Confirm product branding before changing it to Biznify.
- `lib/app/`, `lib/core/`, and `lib/features/` already follow the feature-first architecture. Existing feature modules include auth, customers, deliveries, payments, bills, reports, backup, and offline queue.
- Keep current V1 source locations. Add new V2 modules under `lib/features/` and matching tests under `test/features/`; do not reshuffle unrelated V1 folders.
- V2 planning documents are now kept individually in `docs/v2-planning/`. The root `AGENTS.md`, `PRD.md`, `ARCHITECTURE.md`, `DATABASE.md`, `PRICING.md`, `TASKS.md`, and `VERSIONING.md` remain the project-level references.

## Database and migration audit

The linked production migration history matches every local migration:

1. `20261201000000_initial_schema.sql`
2. `20261205000000_pricing_and_delivery_flow.sql`
3. `20261206000000_owner_only_delivery_soft_delete.sql`
4. `20261207000000_customer_account_date_range_totals.sql`
5. `20261207085510_daily_delivery_vehicle_reports.sql`

The linked schema contains these eight application tables:

- `profiles`: auth user ID, name, `role` (`owner` or `staff`), creation time.
- `customers`: name/contact details, active flag, creator, timestamps.
- `vehicles`: name, tractor/dumper type, driver name, active flag.
- `items`: name, default unit/rate, product/service kind, active flag.
- `item_prices`: item/unit/rate, optional redi conversion, quantity prompt, ordering and active flag.
- `brick_marks`: unique normalized mark and active flag.
- `deliveries`: date, customer, vehicle, item, loads, quantity, unit, rate, generated total, mark/variant, notes, soft-delete and audit fields.
- `payments`: customer, date, exact amount, free-text method, notes, soft-delete and audit fields.

`customer_balances` is a `security_invoker` view. Delivery totals are generated in PostgreSQL as `loads * quantity * rate`; payments and totals use numeric columns. The two deployed date-range/report RPCs are `security invoker`. The migrations define customer/date indexes, updated-at triggers, and the owner-only delivery soft-delete trigger.

RLS is enabled on all eight tables. Policies grant authenticated users ordinary read/insert/update access on customers, vehicles, items, deliveries, and payments; hard delete is owner-only. `item_prices` writes and brick-mark update/delete are owner-only. `profiles` updates are owner-only. Delivery soft-delete/restore is also blocked for staff by a trigger. The policies are scoped to `authenticated`; no anonymous business-table policies were found. V2 must retain logged-out denial.

## V2 gaps and implementation risks

1. **Equal user permissions conflict with V1 controls.** `profiles.role`, `is_owner()`, the rate-list UI, delivery-delete UI, RLS policies, and the soft-delete trigger all encode owner/staff distinctions. A coordinated additive migration and UI change is required. Do not remove authentication, `created_by`, timestamps, or anonymous denial.
2. **Payment allocation is absent.** V1 payments are standalone customer payments. Add allocations transactionally, keep historic payments valid and unallocated, and continue counting each payment exactly once in the customer balance. Enforce payment and delivery outstanding limits under concurrency in the database.
3. **Cash custody is absent.** Confirm which custodians to configure before implementation. Link cash receipts and cash-paid expenses to movements without double-counting income, expenses, or transfers.
4. **Purchases, expenses, and diesel purchases are absent.** Choose a single accounting source for each real-world cost and link its cash movement; avoid recording one purchase as duplicate expense rows. Do not add supplier credit, stock quantities, or fuel-consumption tracking.
5. **Projects and project-linked income/costs are absent.** Link existing business transactions instead of copying their amounts into a second ledger.
6. **Units need additive extension.** Existing rates support configurable units, but the V2-required Bori and other applicable units need to be added without inventing conversions or changing historical transaction rates.
7. **Offline retry idempotency needs a focused test.** The queue retries stable UUIDs, but the delivery and payment writers use `insert`. If the server commits and the response is lost, a retry may encounter a duplicate primary key and remain queued. This is a risk identified from the code path, not a reproduced production failure; add an integration/fault-injection test and make retry reconciliation safe before relying on it for V2.
8. **Real-device verification remains outstanding.** `TASKS.md` records that offline entry/sync was not verified on a working phone, and family tests remain deferred. Do not mark those tasks complete based on unit tests.
9. **Approved Stitch designs are the UI source of truth.** Obtain the approved design files before implementing redesigned screens; do not invent a dashboard.

## Safe additive migration and implementation sequence

No migration SQL is approved or written by this audit. Proposed sequence:

1. **Foundation/access:** design an additive migration and UI changes for equal authenticated-user permissions. Keep anonymous access denied and preserve user identity/audit metadata. Test each authenticated account and logged-out access.
2. **Payment allocation:** add an allocation table and transactional database operation that locks/validates payment and delivery balances. Preserve old payments with no fabricated allocations; keep the balance view based on total payments, not allocation sums.
3. **Cash custody:** after confirming custodian choices, add cash accounts and a balanced movement ledger linked to customer cash receipts and expenses. Transfers must not affect profit/loss.
4. **Purchases and expenses:** add immediately-paid material/diesel purchases and categorized costs with exact numeric money fields. Keep cash movement and expense linkage unambiguous.
5. **Projects/services:** add project/deal records and links to existing income and cost transactions. Avoid duplicate totals; allow a project result to be negative.
6. **Approved UI:** implement one approved Stitch screen/workflow at a time, preserving V1 routes where appropriate.
7. **Reports, CSV and verification:** extend database-backed reports and CSV backup; add money, RLS, allocation, cash-reconciliation, and project tests. Verify on a real Android phone, including offline sync and family workflows.

All schema changes must use new migration files. Never edit an applied migration or run `supabase db push` without separate owner approval.

## Decisions needed before related phases

- Confirm cash custodians: Business/Owner and Syed Ahmed only, or also Syed Ali and Syed Muhammed as separate balances.
- Confirm which cash account receives each cash payment and how non-cash channels map to accounts.
- Confirm how owner-approved corrections/reversals should appear in the audit history.
- Supply/approve Stitch screen output before UI redesign.
- Confirm the V2 app branding before changing visible names.

## Verification performed

- `flutter analyze`: passed with no issues.
- `flutter test`: all 103 tests passed. PDF tests printed Helvetica Unicode warnings.
- Supabase CLI 3.4.0: linked migration history read successfully; all five local and remote migration versions matched.
- Supabase CLI read-only remote SQL queries inspected table columns, RLS policies, constraints, indexes, triggers, views, and function security. No remote writes were made.
- `supabase db dump --remote --schema public` could not run because Docker/Podman is not installed. Schema metadata was instead checked using `supabase db query --remote --read-only`.
- Flutter was not on `PATH`; checks ran using the existing SDK at `C:\\src\\flutter\\bin\\flutter.bat`.
- No APK build, emulator session, or real-device workflow was run for this documentation/audit task.
- The owner reports Supabase CLI is installed/configured on this laptop. Use the CLI for Supabase work; do not ask for the anon key. If CLI authentication/configuration fails, report that exact issue without requesting the key.

## Approval gate

This report is the end of Phase 0. No application code, schema, or production data was changed for V2. Review this audit and approve the first implementation task before broad changes begin.
