# Biznify V2 — Master Product & Business Specification

**Status:** Working master specification — discovery consolidated; implementation not yet approved  
**Baseline:** Existing Sadaqat / Hisaab Kitab Flutter Android app (V1)  
**Currency:** PKR (`Rs.`)  
**Date format:** `DD/MM/YYYY`  
**User-facing guidance:** Simple Roman Urdu; source code and project documentation remain English.

> This is an incremental upgrade of V1, not a rewrite. Preserve existing production data, working screens and business history. This document is the V2 planning source of truth. Supporting documents remain useful for detailed workflows and historical context, but this document's confirmed decisions and exclusions take precedence where they differ.

## 1. Status vocabulary

- **CONFIRMED** — explicitly supplied or confirmed by the business owner in discovery.
- **V1 BASELINE** — verified in the supplied source tree or documented V1 implementation; preserve unless a specific defect is found.
- **PROPOSED** — recommended product/accounting design; do not implement until approved where it changes a business workflow.
- **PENDING** — a decision or detail is still required. Do not invent a rule.
- **EXCLUDED** — explicitly out of scope for V2 unless requested later.

## 2. Product goal

**CONFIRMED:** Replace repeated paper-register work with one reliable digital record. Enter each real-world delivery, customer payment, purchase, expense, cash movement or project transaction once. Generate customer ledgers, outstanding balances, cash custody, reports and bills from linked records.

Priorities:
1. Correct money calculations and traceable records.
2. Fast, low-typing workflows suitable for daily use.
3. A complete combined customer account.
4. Clear separation of business cash and cash held by the driver.
5. Useful purchase, expense, service and project reporting.
6. Preserve V1 features and data.

## 3. V1 foundation — preserve and extend

**V1 BASELINE:** The supplied source tree is a Flutter/Dart Android application using Supabase Auth and PostgreSQL, with Riverpod and GoRouter. The app communicates directly with Supabase; there is no required Node/Express backend in V1.

Existing implemented modules found in source:
- Authentication and session routing.
- Customer list, search, create/edit and customer account.
- Delivery entry/edit and editable rate list.
- Customer payments and account history.
- Date-range customer account totals.
- Customer PDF bill and Android share sheet.
- Daily/monthly and vehicle/driver delivery reports.
- CSV backup/export.
- Phone-local pending delivery/payment queue and cached reference data.

Existing database baseline:
- Tables: `profiles`, `customers`, `vehicles`, `items`, `item_prices`, `brick_marks`, `deliveries`, `payments`.
- View: `customer_balances`.
- RPCs: `customer_account_totals_for_date_range`, `delivery_report_for_date_range`.
- Five local migration files are present. The supplied V1 audit document reports that local migration history matched the linked Supabase project. No V2 migration is included or approved here.

**V1 verification limitations:** The repository's `TASKS.md` says real-device offline queue verification and full family testing are still outstanding. Do not represent these as completed. Re-run `flutter analyze`, `flutter test`, build and real-phone checks before release. The audit report's previous test results are historical evidence, not a substitute for rerunning them after changes.

**Preservation rules — CONFIRMED:**
- Do not rebuild V1 from scratch or reorganize unrelated existing folders.
- Do not reset the database, drop tables/columns, or delete production rows.
- Use new additive Supabase migrations; never edit an already-applied migration.
- Preserve existing customer, delivery, payment and bill history.
- Preserve soft-delete/recovery and creator/timestamp audit metadata.
- Existing offline queue must be regression-tested; fix retry duplication risk before relying on it.
- Do not push migrations to the remote Supabase project without the owner's explicit approval.

## 4. Users and access

**CONFIRMED in the V2 planning baseline:** Business owner is Syed Muhammed. Named business users include Syed Muhammed, Syed Ahmed (driver/uncle), and Syed Ali. Expected account range is 3–10 authenticated users.

**CONFIRMED V2 requirement:** All authenticated business users have equal access to ordinary business records and features. Do not use owner/staff roles to hide normal functions or prevent these users from correcting business records. Keep individual email/password accounts, authentication, `created_by`, timestamps and RLS. Logged-out/anonymous users must have no business-data access.

**V1 conflict to resolve technically:** V1 currently has `owner`/`staff` logic in profile roles, UI controls, RLS policies and a delivery soft-delete trigger. Resolve this with a coordinated additive migration and UI/test updates. Do not simply disable RLS or expose data publicly.

## 5. Business operations and materials

### 5.1 Products and service categories

**CONFIRMED:** The business handles:
- Ret — sand.
- Int — bricks.
- Bajri — gravel.
- Purana — old/reusable material (exact product naming/definition remains subject to the existing owner-approved list).
- Kachra — waste pickup/removal.
- Demolition and excavation — one combined service category for now.
- Land leveling / blade service — hourly service.
- Loading and transportation for other suppliers/customers.

A trip or vehicle movement is **not automatically a sale**. Record the actual transaction type: sale/delivery, paid transport, loading service, purchase movement, project work or internal movement. A delivery entry must not create revenue merely because a vehicle made a trip.

### 5.2 Yard / stack and material ownership

**CONFIRMED:** The business has its own yard/stack. When purchased material is paid for and unloaded, it becomes business-owned. The supplier's involvement ends after payment and unloading. Do not model this as supplier consignment stock.

**EXCLUDED:** No quantity-based ret/bajri stock ledger, stock valuation, reorder level or stock reconciliation. The business buys and sells during the day and cannot reliably measure remaining physical sand/gravel. Purchase history is still required for cost reporting.

Material loaded from the business stack may use the business's own bulldozer/loader. Do not invent a third-party loading expense for such work unless a real cost was paid.

### 5.3 Units

**CONFIRMED:** Valid business measures include:
- Bori
- Redi
- Zarang
- Tractor Single
- Tractor Double
- Tractor Dabala
- Dumper

Keep the V1 units and add missing applicable units without rewriting old transaction rows. Do not invent conversions or assume vehicle capacities. A unit conversion may only be automated after the owner explicitly confirms the conversion and its use case.

## 6. Customer sales, deliveries and ledger

**V1 BASELINE:** V1 already supports customers, deliveries, rate prefill, stored transaction rates, combined customer balances and PDF bills. Preserve these workflows.

**CONFIRMED business rules:**
- A customer may purchase different materials/services and use different units.
- Customer account remains one combined account; do not create separate customer debt ledgers for each vehicle.
- Customer udhaar/credit is supported. Customer credit is separate from supplier purchases; suppliers do not provide credit in the normal purchase workflow.
- Vehicle and driver are reporting/filter dimensions, not separate customer balances.
- Historical delivery rates must never change when the rate list changes.
- Keep the actual measure/unit selected on each transaction; no silent conversions.

**V1 pricing baseline to preserve unless owner changes it:**
- Ret rates are prefilled by measure; current rate is editable at delivery entry and stored on the delivery.
- Brick delivery supports quantity, factory mark and quality/variant.
- Bajri delivery supports size/variant and applicable vehicle measure.
- Purana and Kachra have their current V1 rate-list entries.
- Rate list values are defaults, not immutable prices; customer-specific deals can differ.

**PENDING:** Review remaining V1 PRICING.md questions (including Purana meaning/rates, 3/8 naming, redi/zarang details and any missing item-unit combinations) with the owner before changing the affected delivery flow. Existing examples must not be silently promoted into universal rates.

## 7. Customer payments and allocation

**V1 BASELINE:** V1 records customer payments and uses them in the combined customer balance. Payment method is currently free text and there is no allocation or receiver/custodian link.

**CONFIRMED:** Customer payments remain separate from supplier purchases and expenses. A payment must be recorded once and customer balance must count it once.

**PHASE 2 REQUIREMENTS (owner directed implementation on 2026-12-10):** Add payment-to-delivery allocations so a payment can settle one or more deliveries. Support partial and split payments and visibly show any unallocated remainder. Allocation must never change the overall customer balance or count the same payment twice. Enforce limits transactionally in the database to prevent over-allocation, including concurrent requests. Existing V1 payments remain valid with no fabricated historical allocations.

**OWNER-CONFIRMED RULES (2026-12-10):** Default to the oldest outstanding delivery; allow manual selection when the customer specifies a particular/newer delivery. Correct a wrong allocation by reversing it, retaining the original, and recording a reason before adding the replacement.

**PENDING:** Confirm whether payment methods should be standardized to Cash, Bank Transfer, Easypaisa and JazzCash. Confirm how non-cash payment destinations should be represented. Payment-allocation work must preserve the existing free-text method and must not add cash-destination fields before those rules are confirmed.

## 8. Cash custody — two accounts only

<badge>CONFIRMED OWNER DECISION</badge>

**CONFIRMED:** Track exactly two physical cash-custody balances:
1. **Business / Owner** — business cash held by the owner.
2. **Syed Ahmed** — cash currently held by driver Syed Ahmed.

Do not create separate cash balances for Syed Ali or Syed Muhammed as individuals. The owner/business account represents the business cash custody account. Other authenticated users can enter records under their own login, but they are not additional cash custodians.

### 8.1 Required cash movements

**CONFIRMED workflow examples:**
- Owner gives Syed Ahmed Rs. 20,000 for business purchases. Record an internal transfer/advance: Owner cash decreases by Rs. 20,000; Syed Ahmed cash increases by Rs. 20,000. This is neither income nor expense.
- Syed Ahmed spends Rs. 15,000 on a real business purchase/expense. Record the purchase/expense once and reduce his cash custody by Rs. 15,000. His remaining held cash is Rs. 5,000.
- When Syed Ahmed returns the remaining Rs. 5,000 to the owner, record a transfer: driver cash decreases and owner cash increases. This is not new income.
- If Syed Ahmed receives customer cash, record the customer payment once and increase his custody balance by the cash received.
- If cash is received directly by the owner, it increases Business/Owner custody.

**Accounting rules:**
- Cash custody is not profit. Cash held by a person is a balance of money in their custody.
- Internal handovers/advances do not create income or expense.
- A business expense paid from driver cash must reduce Syed Ahmed's custody and create one linked expense record, not two expenses or a separate handover.
- A customer cash receipt affects the customer ledger once and cash custody once through a linked movement.
- Never automatically assign all customer cash to the owner; select the actual receiver.
- Non-cash payments must not increase either physical cash balance. Their destination/accounting treatment is **PENDING** and must not be guessed.
- Cash movements need date, amount, from/to account where relevant, notes, creator and links to the underlying payment/expense.

**PROPOSED:** Use a cash movement ledger with balanced transfers and links to payments/expenses. Financial corrections should use an auditable reversal/correction, not silent edits or permanent deletion.

## 9. Purchases and supplier rules

**CONFIRMED:** Suppliers are paid immediately. Do not build supplier payable/udhaar as a core feature. Sand and diesel purchases are normally cash-paid immediately. Customer credit remains supported as a separate workflow.

Record purchases with date, supplier (if known), material/category, useful quantity/unit, total amount, payment method/cash account and notes. A purchase is a cost record; it does not create a supplier balance or stock quantity.

Business-specific purchase rules and examples:
- **Sand / Dasular:** Example purchase about Rs. 34,000. One supplier Dasular is approximately three business dumper loads. After payment and unloading, sand belongs to the business.
- **Sand screening/chan:** Screening/cleaning is a separate labour cost. Example about Rs. 1,300 per supplier Dasular load, sometimes higher; it applies to the Dasular load, not each business dumper. Work may take 1–2 days. Use actual transaction amount; do not hard-code the example.
- **Crusher bajri:** Example Rs. 5,000–6,000 per dumper load includes both gravel material and loading. It is not a loading-only fee. Record as a material purchase with the combined cost meaning clear.
- **Bricks:** Factory loading example: Rs. 1,800 for 4,000 bricks with three workers. Yard/stack loading example: Rs. 200 per 1,000 bricks. These are different situations; do not merge them into one universal rate.

**CONFIRMED:** Do not double-record one purchase as both a purchase and a second expense. Where a separate associated labour cost exists (e.g., sand screening), record it separately and link it to the purchase if appropriate.

## 10. Diesel purchases

**CONFIRMED:** All business vehicles/machinery in this workflow use diesel, not petrol. Diesel is purchased in bulk, typically around 300 litres, to save approximately Rs. 2–5 per litre compared with pump price. Example: actual bulk price Rs. 290/L against pump reference Rs. 295/L.

Required purchase information: date, litres, actual rate per litre, total paid, supplier/pump if known, payment method/cash custodian and optional pump reference price. Exact arithmetic should calculate total and optional savings: `(reference price - actual price) × litres` when the reference is higher.

**EXCLUDED:** Do not build vehicle-wise diesel consumption, mileage, fuel-efficiency, tank-level or per-vehicle fuel tracking. A bulk purchase record is not a vehicle consumption record. Dumper may sometimes be refuelled externally; record that as an actual diesel purchase/payment when it happens, without inventing consumption tracking.

## 11. Expenses and labour

Record real business expenses once, with date, category, description, amount, payment method/custodian, optional vehicle/project/purchase link and notes. Use exact numeric money values.

Known categories/examples (examples only, not fixed rates):
- Labour/loading and material cleaning/screening.
- Vehicle/machinery repair and maintenance; costs vary widely (examples Rs. 500 to Rs. 150,000).
- Tyres and parts.
- Hired vehicle/machinery.
- Driver salary (example Rs. 50,000/month; not a universal fixed value).
- General operating expenses.

Waste loading examples: two workers together receive about Rs. 300 for one tractor single load and about Rs. 600 for a double load. Store actual paid amount; do not hard-code.

## 12. Projects, contracts and other services

**CONFIRMED business capabilities:**
- Loading other suppliers' vehicles.
- Transportation for other suppliers/customers.
- Waste pickup/removal.
- Demolition and excavation (combined category).
- Land leveling / blade service charged by time.
- Fixed-deal/theka work may produce a profit or a loss.

**PROPOSED:** Add optional projects/deals to group related income and direct costs. Suggested deal types: fixed contract/theka, per-load, hourly and custom. A project may link a customer/client, dates, income transactions and direct expenses. Project result is linked income minus linked costs and may be negative. Do not duplicate an existing delivery/payment/expense amount into a second financial ledger. Ordinary retail deliveries do not need a project unless the user creates one.

Land leveling: capture hours and the agreed amount/rate. Example Rs. 6,000/hour is not a universal fixed price. **PENDING:** partial-hour billing/rounding rule. Until confirmed, allow explicit agreed total rather than automatic rounding.

## 13. Vehicles and equipment

**V1 BASELINE:** Tractor 1, Tractor 2 and Dumper exist as vehicle records. **CONFIRMED business context:** Bulldozer/loader is also used for yard loading and related work. Keep vehicle/machinery identity useful for reporting, but do not assume every piece of equipment needs a customer delivery record or diesel-consumption tracking.

**PENDING:** Decide whether bulldozer/loader should be represented as an equipment record in the same vehicle/equipment list or as an expense/service resource. Do not silently alter V1 vehicle schema.

## 14. Reports and backup

Required reporting outcomes:
- Customer outstanding and full customer ledger.
- Delivery totals by date, item, measure, vehicle and driver.
- Customer payments by date and payment method.
- Purchases and expenses by date/category.
- Cash held by Business/Owner and Syed Ahmed, plus movement history and reconciliation.
- Project income, direct costs and net result.
- Clear separation between billed sales, received payments, expenses, cash currently held and profit/loss.

Extend the existing CSV export to include new V2 records, linked identifiers and enough metadata for audit/recovery. Keep its privacy warning. A CSV export is not a complete substitute for database backups.

## 15. UI / navigation

**V1 BASELINE:** Current visible app title is `Hisaab Kitab`; package name is `sadaqat_app`. Existing routes cover login, customers, customer details, delivery create/edit, payment, bill preview, rate list, reports and CSV backup.

**PENDING:** Final visible product branding (`Hisaab Kitab`, `Sadaqat`, or `Biznify`) must be confirmed before changing it.

**CONFIRMED process rule from the V2 handoff:** Google Stitch designs are the UI source of truth. Implement approved screens faithfully. The Stitch design files are not present in the supplied source ZIP, so do not invent a new dashboard or generic redesign before the owner supplies/approves the design.

The target screen/workflow inventory includes login, home, customers, customer ledger, delivery, payment/allocation, cash overview and handover, purchases, diesel purchase, expenses, projects, reports, rate list/units, bill/share, CSV export and settings. Implement incrementally, not as one giant change.

## 16. Security, data integrity and technical rules

- Keep Flutter/Dart Android + Supabase Auth/PostgreSQL + Riverpod + GoRouter unless a concrete requirement justifies an approved change.
- Do not add Node/Express, a new database or extra service by default.
- Every new table must have RLS. Authenticated users get the approved equal business permissions; anonymous access stays denied.
- Never include Supabase `service_role` keys, database passwords or private tokens in the app or repository.
- Money uses PostgreSQL `numeric` and Dart `Decimal`; never use Dart `double` for money.
- Database is authoritative for saved totals/balances. Do not duplicate financial calculations across UI screens.
- Use foreign keys, check constraints, indexes and transactional database functions for allocation and cash movement integrity.
- Every real-world financial event is counted once. Transfers are not income/expense. Linked cash movement must not double-count a payment or expense.
- Use additive migrations only. Do not mutate applied migrations or perform remote writes without explicit approval.
- Preserve audit metadata and soft-delete/reversal history.

## 17. V2 priorities

### P0 — Must be reliable before V2 is considered usable
1. Preserve and regression-test all V1 flows.
2. Resolve equal authenticated-user permissions safely.
3. Fix/test offline retry idempotency and verify offline queue on a real Android phone.
4. Implement customer payment allocation only after its default/manual rules are approved.
5. Implement the two-account cash custody ledger (Business/Owner + Syed Ahmed).
6. Ensure exact money math, auditability and cash reconciliation.

### P1 — Core operational expansion
1. Immediately paid material purchases.
2. Bulk diesel purchases and optional savings calculation.
3. Expense and labour records linked to their cash source.
4. Projects/deals and service-income/cost grouping.
5. Additional units without unconfirmed conversions.
6. Extend reports and CSV export for new records.

### P2 — Later, only after scope is confirmed
- Selected-customer reminder note. No automatic balance-triggered reminders. Confirm delivery method, scheduling and permissions first.

## 18. Proposed additive data model (not approved SQL)

The exact schema must be designed against the current database before migrations are written. Likely additions:
- `payment_allocations`: links existing payments to deliveries; existing payments may remain unallocated.
- `cash_accounts`: exactly two seeded active accounts for this business — Business/Owner and Syed Ahmed. Do not seed Syed Ali or Syed Muhammed as separate cash accounts.
- `cash_transactions`: balanced receipt/transfer/expense-payout movements linked to payments and expenses.
- `purchases`: material and diesel purchases, paid immediately; no supplier payable.
- `expenses`: labour, repairs, hired vehicles and other costs, with optional project/vehicle/purchase links.
- `projects` and/or transaction-link table: group existing income and expenses without duplicating amounts.

Payment-allocation relationships, allocation correction/reversal handling, and reporting totals are confirmed above. Do not add payment-destination or cash-custody fields until their rules are confirmed. Prefer database functions for operations that must be atomic.

## 19. Open decisions — ask before the related implementation

1. **Payment allocation:** Confirmed: oldest-outstanding default with manual selection when requested; reverse-and-replace a wrong allocation with a recorded reason.
2. **Payment channels:** Confirm standard method list and how Bank/Easypaisa/JazzCash are represented outside physical cash custody.
3. **Corrections:** Allocation correction is confirmed as reverse-and-replace with a recorded reason. Confirm how payment headers, cash movements, purchases and expenses should be corrected/reversed and who can perform it. Keep an audit trail regardless.
4. **Project transaction linking:** Decide which income types (deliveries, service invoices, customer payments) and cost types should be linkable to a project. Payment is settlement of income, not a second project income.
5. **Units/pricing:** Resolve remaining owner questions in V1 `PRICING.md`; no conversions without approval.
6. **Land leveling:** Confirm partial-hour pricing/rounding.
7. **Equipment:** Confirm how bulldozer/loader appears in the app.
8. **Branding:** Confirm visible app/product name before renaming.
9. **Stitch:** Supply or approve final Stitch screen exports before UI redesign.
10. **Reminders:** Confirm whether reminder notes remain in V2 scope and how notifications should work.

Ask one topic at a time during discovery; do not overwhelm the owner with all questions at once.

## 20. Implementation sequence and approval gates

**Phase 0 — Documentation and owner decisions:** This master spec, source audit, pending questions. No app/database changes.

**Phase 1 — Access foundation:** Additive permission migration and UI changes; test all authenticated users and logged-out denial. Preserve `created_by` and authentication.

**Phase 2 — Payment allocation:** Finalize rules; transactional allocation model; tests for partial, split, manual, oldest-first, unallocated and concurrent over-allocation.

**Phase 3 — Cash custody:** Seed only Business/Owner and Syed Ahmed; link cash customer receipts, advances, handovers and expense payouts; reconciliation tests.

**Phase 4 — Purchases and expenses:** Material purchase, immediate payment, diesel bulk purchase, screening/loading labour and expense categories. No supplier credit or ret/bajri stock count.

**Phase 5 — Projects and services:** Add projects/deals and links to existing income/cost records. Ensure no double-counting.

**Phase 6 — Approved UI:** Implement approved Stitch screens one at a time, preserving V1 navigation/features where possible.

**Phase 7 — Reports, backup and release QA:** Extend reports/CSV, run automated checks, build APK, test on actual Android phones, verify offline sync, complete family workflow tests.

Every phase needs a short implementation plan and owner approval before broad code changes. Remote database migrations require separate explicit approval.

## 21. Definition of done

A feature is not done because it compiles. For each feature:
- `flutter analyze` has no errors/warnings.
- `flutter test` passes, including money and repository/database tests.
- Android APK builds successfully.
- Feature is used on a real device through normal, empty, invalid-input, large-value and no-internet cases as relevant.
- Database RLS and transaction integrity are tested.
- CSV export includes the new data where applicable.
- `TASKS.md`, `DATABASE.md`, version history and known limitations are updated.
- Report exactly what was and was not tested. Never claim unperformed tests.

---

**Current state:** V1 source has been inspected and this specification consolidates the V1 baseline with the business rules gathered so far. Phase 1 is in progress. The owner has directed the next implementation stage and confirmed the payment-allocation defaults and correction rule above. This does not authorize production database writes or UI redesign; remote migrations still require separate explicit approval.
