# Proposed V2 Data Model (Audit First; Not Approved SQL)

This is a conceptual proposal only. Copilot must compare it with the actual V1 schema before writing migrations. Preserve existing tables and records. Prefer additive tables/columns, database functions and views.

## Existing documented V1 tables
`profiles`, `customers`, `vehicles`, `items`, `item_prices`, `brick_marks`, `deliveries`, `payments`.

Existing documented view: `customer_balances`.

## Proposed entities

### payment_allocations
- id
- payment_id (FK payments)
- delivery_id (FK deliveries)
- allocated_amount numeric(14,2)
- created_at
Constraints:
- positive allocation.
- total allocations for a payment cannot exceed payment amount.
- total allocations to a delivery cannot exceed its outstanding amount.
- enforce inside a transaction/RPC to avoid race conditions.
- preserve old payments with zero allocation rows; do not fabricate historic allocations.

### cash_accounts / cash_custodians
- id
- name (seed exactly two active accounts: Business/Owner and Syed Ahmed)
- account_type (business/person/bank/mobile_wallet)
- payment_channel where relevant
- is_active
- created_at
Avoid fixed person columns; support 3–10 users and future custodians.

### cash_transactions
- id
- transaction_date
- transaction_type (customer_cash_receipt, cash_advance, handover, expense_payment, opening_balance, adjustment)
- from_account_id nullable
- to_account_id nullable
- amount numeric(14,2)
- related_payment_id nullable
- related_expense_id nullable
- notes
- created_by
- created_at
- deleted_at nullable (or correction/reversal design)
Rules:
- Transfers are balanced movements between accounts.
- No transfer should affect profit/loss.
- Customer cash receipt should be linked to payment, not double-counted.
- Expense payment should link to one expense record.
- Avoid deleting financial movement history; use reversal/correction with audit.

### purchases
- id
- purchase_date
- supplier_name nullable
- item/category
- quantity nullable
- unit nullable
- litres nullable for diesel
- rate nullable
- total_amount numeric(14,2)
- payment_method
- paid_from_account_id nullable
- reference_price_per_litre nullable
- notes
- created_by, created_at, deleted_at
For diesel, litres and per-litre price should be stored. For gravel, total amount includes material + loading.

### expenses (if not already present)
- id
- expense_date
- category
- description
- amount numeric(14,2)
- project_id nullable
- vehicle_id nullable
- paid_from_cash_account_id nullable
- linked_purchase_id nullable
- notes, created_by, created_at, deleted_at

### projects
- id
- name
- customer/client fields (customer_id nullable, client_name nullable)
- category
- deal_type (fixed_contract, per_load, hourly, custom)
- agreed_amount/rate nullable
- start_date/end_date nullable
- status
- notes
- created_by, created_at, updated_at, deleted_at

### project_transactions or project links
Link deliveries, payments/income entries, purchases and expenses to projects without duplicating financial amounts. Decide whether existing delivery records can have nullable `project_id` or whether a join table is safer. One real-world transaction must only count once in reports.

## Shared requirements
- numeric(14,2) or suitable exact numeric types for money; never Dart `double` for money.
- Foreign keys, check constraints, indexes for date/customer/project/custodian queries.
- RLS on every new table.
- Same full permissions for all authenticated business users; logged-out users have no access.
- Keep `created_by`, timestamps and soft-delete/reversal metadata.
- Database is authoritative for totals and balances.
- Add security-invoker RPCs/views for report aggregates where needed.
- No destructive migration. Never edit an applied migration.
- Do not run remote `supabase db push` without explicit owner approval.

## Important accounting design question
A payment may be allocated to one or more deliveries, but customer total paid is counted once. Cash custody is a separate ledger. Do not calculate customer balance by summing allocation rows.
