# V2 Acceptance Tests

All money logic needs unit tests and database-level constraints/RPC tests. Run `flutter analyze`, `flutter test`, build the Android app, and test on a real phone. A successful build alone is not done.

## Customer ledger
- Create a customer with no transactions: zero totals and clear empty state.
- Add multiple deliveries with different items, units, dates and vehicles.
- Customer list shows one combined balance.
- Open customer: full ledger, billed, paid and balance match database.
- Date filter includes correct deliveries and payments.
- Soft-deleted records excluded from active totals and recoverable.

## Payment allocation
- Rs. 100,000 outstanding across several deliveries.
- Receive Rs. 30,000: default allocates to oldest unpaid delivery/debt.
- Manual mode allocates payment to a selected newer delivery.
- Partial allocation to one delivery works.
- Split payment across multiple deliveries works.
- Payment amount remains counted exactly once in customer balance.
- Reject allocations above payment amount.
- Prevent over-allocation of a delivery.
- Show unallocated remainder clearly.
- Cash, Bank Transfer, Easypaisa and JazzCash persist correctly.

## Cash custody
- Driver receives Rs. 20,000 from owner: owner cash decreases, driver cash increases; no income/expense.
- Driver receives Rs. 8,000 customer cash: customer payment recorded once; driver custody increases by Rs. 8,000.
- Driver hands Rs. 5,000 to owner: driver custody decreases and owner/business custody increases by Rs. 5,000.
- Driver pays Rs. 2,000 business expense: expense recorded once and driver custody decreases by Rs. 2,000.
- Cash custody totals reconcile across transfers.
- Non-cash customer payment does not increase physical driver cash.
- Correcting a transaction leaves an audit trail.

## Purchases and expenses
- Record sand Dasular purchase with immediate cash payment.
- Record sand screening labour separately.
- Record crusher gravel purchase Rs. 5,500; label/semantics include gravel + loading, not loading-only.
- Record 300 litres diesel at Rs. 290/L, optional pump reference Rs. 295/L; calculate Rs. 1,500 savings accurately.
- No supplier payable/credit created.
- No ret/bajri stock quantity appears or is calculated.
- No vehicle-wise diesel consumption is requested or generated.

## Projects
- Fixed contract can finish with positive or negative result.
- Per-load project can include several income and cost transactions.
- Hourly land-leveling entry records hours and amount without unapproved rounding.
- Demolition & excavation appear as one combined category.
- Hired vehicle cost is linked to project.
- Project report does not double-count linked income/expenses.

## Users/security
- 3 users can sign in independently.
- All three see and use the same business features and records.
- 4th through 10th authenticated user can be supported without schema redesign.
- Logged-out/anonymous user cannot read or write business data.
- `created_by` correctly records who entered a transaction.
- No service-role key in Flutter source or Git.

## Regression
- Existing customer, delivery, rate list, payment, date filter, PDF, share, reports and CSV export still work.
- Existing historical records remain unchanged.
- Offline queued delivery/payment does not duplicate on retry.
- Offline sync is verified on an actual Android phone.
