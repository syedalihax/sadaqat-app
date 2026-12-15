# V2 Feature Requirements

Priority labels:
- P0 = required for reliable V2 accounting.
- P1 = important operational feature.
- P2 = later enhancement after owner approval.

## P0 — Preserve and stabilize V1
1. Preserve login, customer management, delivery entry, rates, customer ledger, payments, PDF bill, sharing, reports, CSV export.
2. Audit and fix offline queue; real-device verification is required.
3. Keep existing data and customer history. Never reset or drop production tables.
4. Equal business permissions for all authenticated users (3–10). Keep login, attribution and RLS protection.
5. Keep soft delete/restore and audit trail. No automatic permanent purge.

## P0 — Customer ledger and payments
1. One combined customer balance.
2. Customer detail opens full ledger: deliveries, payments, allocations, date, method, vehicle, notes, running/summary totals.
3. Default payment allocation to oldest unpaid deliveries.
4. Manual selection of specific deliveries for payment allocation.
5. Payment methods: Cash, Bank Transfer, Easypaisa, JazzCash.
6. Payment receiver/custodian field for cash receipts.
7. Partial payment and split allocation supported.
8. No duplicate payment totals when allocation records are created.
9. PDF bill should continue to show billed, paid and balance correctly; consider allocation details only if owner approves.

## P0 — Cash custody
1. Show cash held by each configured custodian.
2. Record cash given to driver for business use.
3. Record cash collected by driver from customers.
4. Record driver-to-owner handover.
5. Record cash expenses paid by driver and link them to expense records.
6. Keep internal transfers out of income/expense totals.
7. Maintain a traceable cash movement history.

## P1 — Purchases and expenses
1. Material purchase record with immediate payment.
2. Diesel bulk purchase record: litres, price/litre, total, reference pump price (optional), savings.
3. Separate labour, repair, tyre, maintenance, hired vehicle/machinery and other expense categories.
4. Editable/custom expense description.
5. Link expense to project, vehicle or custodian where relevant.
6. No supplier credit module.
7. No fuel consumption tracking by vehicle.
8. No ret/bajri inventory quantity tracking.

## P1 — Projects and services
1. Create project/deal.
2. Select category: transport/delivery, waste removal, demolition & excavation, land leveling/blade, other.
3. Deal model: fixed contract, per-load, hourly, custom.
4. Record income and direct expenses against project.
5. Show project income, expense and net profit/loss.
6. Record hired vehicle/other supplier costs.
7. Land leveling records hours and amount; no automatic partial-hour rounding until owner confirms.

## P1 — Measurement units and rate handling
1. Retain all existing V1 pricing units and items.
2. Add Bori and any missing units without breaking old rows.
3. Allow applicable units per item/service and per project.
4. Do not hard-code unconfirmed unit conversions.
5. Rates are editable and stored on each transaction so historic entries do not change when rate list changes.

## P2 — Selected-customer reminders
V1 docs mention reminder note for selected customers only. This was requested but not implemented. Do not create automatic balance-triggered reminders. Scope only after confirming reminder delivery method, notification permissions and scheduling requirements.

## Explicit exclusions
- No supplier credit/payable module.
- No ret/bajri stock counts or inventory reconciliation.
- No vehicle-wise diesel consumption, mileage or fuel efficiency.
- No import of pre-2027 paper-register records.
- No multi-company SaaS support.
- No role hierarchy that prevents any of the three named users from seeing/editing ordinary business records.
- No destructive database reset.
