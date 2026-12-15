# Business Workflows and Rules

## A. Customer delivery and ledger
1. Select an existing customer or add a new customer.
2. Choose item/service and its applicable measurement unit.
3. Enter load count/quantity and rate according to the existing pricing flow.
4. Select vehicle/driver where relevant; allow customer pickup when no vehicle is used.
5. Save one delivery record.
6. Customer's combined account immediately reflects the delivery.
7. Opening a customer shows their complete ledger: deliveries, payments, adjustments if later approved, totals and outstanding balance.

The customer account must not split the customer's main balance by vehicle. Vehicle is a filter/report dimension, not a separate customer debt account.

## B. Customer payment and allocation
Supported methods:
- Cash
- Bank Transfer
- Easypaisa
- JazzCash

When a payment is recorded:
- Default allocation is to the oldest outstanding delivery/oldest unpaid balance first.
- The user can switch to manual allocation and select one or more specific deliveries.
- This is necessary because sometimes a customer explicitly says the payment is for a new/specific load, not old outstanding.
- The payment amount must be fully accounted for. If allocated amount is less than payment, show unallocated amount and ask user what to do; never silently lose it.
- If payment exceeds selected delivery outstanding, do not allocate beyond the delivery amount without an explicit owner-approved rule. Offer remaining amount for oldest outstanding or leave it unallocated.
- Keep a complete payment record even if it is not allocated to a specific delivery.
- Customer's overall balance remains combined: total billed minus total received, independent of which delivery was selected for allocation.
- Allocation changes presentation/settlement history; it must not double-count payment in customer balance.

## C. Cash custody / driver cash
Cash received by a driver is not automatically business cash-in-hand.

Required concept: cash is held by a named custodian until transferred:
- Driver Syed Ahmed can hold customer cash collected during deliveries.
- The owner/business may give cash to the driver for approved business purchases/loading.
- Cash held by each person must be visible.
- When the driver hands cash to owner, record a transfer from driver custody to business/owner custody.
- When owner gives money to driver, record the opposite transfer/advance.
- Customer payment is recorded once against the customer ledger and simultaneously increases the selected cash custodian's cash balance if method is Cash and the receiver is the driver.
- Non-cash payment methods (bank/Easypaisa/JazzCash) must go to their corresponding account/custody destination, not driver's physical cash.
- Do not create a second payment entry when recording a handover. Handover is an internal cash transfer, not new income.
- Cash spent by driver on business expense should reduce driver-held cash and create one expense record. Do not count it as both a cash transfer and a separate payment unless the accounting model explicitly links them.

Important: ask/confirm actual cash-custody options during implementation discovery. At minimum support Business/Owner and Driver. Syed Ali and Syed Muhammed may also need separate custody balances if they personally hold cash. Do not assume all cash sits in one drawer.

## D. Material purchases
- Purchases from suppliers are paid immediately; no supplier credit workflow is needed.
- Record supplier/name (if known), date, item, quantity/measure where useful, total amount, payment method/cash custodian and notes.
- Purchases should be visible in purchase/expense reporting.
- Crusher bajri per dumper purchase amount includes both gravel and loading. Use a purchase transaction, not a loading-only expense.
- Sand Dasular purchase and its screening labour are separate costs.
- No ret/bajri stock balance or inventory count.

## E. Diesel purchases
- Diesel purchases are paid immediately.
- Support bulk purchase records (litres, rate per litre, total paid, date, supplier/pump, payment method, notes).
- Show purchase history and effective purchase price / savings if pump reference price is entered.
- Savings can be calculated as (reference pump price - actual purchase price) × litres, using exact decimal money arithmetic.
- No vehicle-wise consumption, mileage, fuel efficiency or tank tracking.

## F. Projects and contracts
A project/deal is a separate financial grouping:
- Project name/customer/client.
- Work category (delivery, transport, waste removal, demolition & excavation, land leveling/blade, other).
- Deal type: fixed contract/theka, per-load, hourly, or custom.
- Agreed amount/rate and dates if known.
- Income entries linked to project.
- Expenses linked to project (labour, hired vehicles, fuel where specifically assigned, machinery hire, repair or other direct cost).
- Project financial result = project income minus linked expenses. This may be negative.
- Do not force all daily retail deliveries into projects. Project link is optional unless work is created as a project.

## G. Other services
- Waste removal/loading: record customer, date, measure/load, income, workers/labour cost and any hired vehicle cost.
- Demolition and excavation remain one combined category for now. Record deal, income, expenses, hired excavator/vehicles and notes without inventing complex sub-workflows.
- Land leveling/blade: record hours and agreed hourly rate; do not hard-code Rs. 6,000/hour. Partial-hour billing rule is not confirmed; allow explicit total amount or ask owner before automating rounding.
- Other suppliers' vehicles can be hired. Record supplier/vehicle, loads/hours, agreed hire cost and related project/delivery.

## H. Units
Use configurable selectable units: Bori, Redi, Zarang, Tractor Single, Tractor Double, Tractor Dabala, Dumper. A project can use any applicable unit. Never silently convert units or assume a fixed capacity.
