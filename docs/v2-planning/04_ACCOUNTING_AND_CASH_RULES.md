# Accounting, Payments and Cash Rules

## Golden rule
Every real-world money movement is recorded once. Customer balance, custodian cash, project totals and reports must derive from linked records without duplicate income/expense.

## Customer ledger
- One combined balance per customer.
- Customer detail screen shows full history, not only current balance.
- Delivery = billed amount.
- Payment = money received.
- Customer balance = total active deliveries - total active payments.
- Payment allocation does not change total customer balance; it identifies which delivery is considered settled.
- Soft-deleted transactions are excluded from active totals but remain recoverable/auditable.

## Payment allocation
Recommended additive data model:
- `payments`: payment header (customer, date, amount, method, receiver/custodian, notes, creator).
- `payment_allocations`: payment ID, delivery ID, allocated amount, created timestamp.
- A payment may have multiple allocation rows.
- One delivery may be paid by multiple payments.
- Database constraints/RPC must prevent allocation above payment amount or delivery outstanding.
- Allocation is transactional: save payment + allocations atomically.
- Default allocation: oldest outstanding deliveries first.
- Manual allocation: user selects delivery rows and amounts.
- Remaining unallocated amount must be shown.
- Existing V1 payments must remain valid. Create additive migration only; do not rewrite or discard old payment rows.

## Cash custody ledger
Recommended concepts:
- `cash_accounts` or `cash_custodians`: Business/Owner, Syed Ahmed, Syed Ali, Syed Muhammed, plus future named custodians.
- `cash_transactions`: receipt, cash advance/transfer, handover, business expense payout, adjustment (adjustment should be restricted/audited).
- Every movement has from_account / to_account where applicable, amount, date, notes, related payment/expense, created_by.
- For customer Cash payment, increase the receiver's custody account.
- For cash handover, decrease giver custody and increase receiver custody by same amount.
- For owner-to-driver cash advance, decrease owner/business custody and increase driver custody. It is not income or expense by itself.
- For business expense paid from driver's cash, reduce driver's custody and record expense linked to that cash transaction.
- Cash held by a person is their running custody balance, not company profit.
- Do not automatically treat all customer cash receipts as owner cash.

Before coding, confirm whether cash should be tracked separately for all three named people or only Business/Owner + Driver. The data model should support configurable custodians either way.

## Payment channels
Cash, Bank Transfer, Easypaisa, JazzCash. Payment method and cash custodian are separate concepts. A bank transfer should not be assigned to a physical cash custodian unless business explicitly defines that account as receiver.

## Purchases and expenses
Distinguish:
- Material purchase (e.g., gravel purchase including loading).
- Labour cost (e.g., sand screening labour).
- Diesel purchase (bulk stock purchase, paid immediately).
- Vehicle repair/maintenance.
- Hired vehicle/machinery cost.
- General business expense.
Do not label gravel material+loading as loading-only.
No supplier credit/payable feature unless the owner later requests it.

## No inventory
No quantity-based ret/bajri stock ledger. Purchases are cost transactions, not stock additions that must reconcile with sales.

## Reports
Required report dimensions:
- Date range.
- Customer.
- Vehicle/driver.
- Project/deal.
- Item/service.
- Payment method.
- Cash custodian.
- Income, expense, net result.
- Outstanding customer balances.
Reports must clearly distinguish billed sales, cash collected, expenses, and cash currently held. Cash-in-hand is not profit.
