# Business Rules (condensed from the owner's knowledge pack)

Status tags: CONFIRMED = build it. PROPOSED = build safe minimal version. PENDING = do not invent, log in DECISIONS_LOG.md.

## Materials and services
- Ret (sand), Int (bricks), Bajri (gravel), Purana (old/used material; exact meaning PENDING).
- Kachra = construction-waste pickup SERVICE (not stock).
- Other services: loading other suppliers' vehicles, transport, demolition+excavation (one combined category), land leveling (per hour), yard loading with own bulldozer.
- A trip is not always a sale. Record the real purpose (delivery, transport, service, hired work).

## Units
Bori, Redi, Zarang, Tractor Single, Tractor Double, Tractor Dabala, Dumper. CONFIRMED: do NOT invent conversions between units unless listed below.
- Legacy redi equivalents for sand: single tractor = 20 redi, dabala = 30, double = 40. Dumper-to-redi is UNKNOWN: do not convert.

## Bricks
- Qualities: `1 No` (best), `2 No` (red brick), `Kanker`.
- Factory marks: NSR, 105, 102, 101, HZR + custom marks (trim, uppercase, save once, selectable next time).
- Quantity chips: 100, 400, 1000, 4000, Other. Rate is per brick. Total = loads x quantity per load x rate.
- Bill line example: `Int 1 No, mark NSR, 4000 bricks, rate 20`.

## Rates (legacy prefill values, NOT guaranteed current; must be editable in a Rate List)
- Ret: redi 300; zarang 300 (counted in redi); tractor single 5500; dabala 8500; double 11000; dumper 24000.
- Int: 20 per brick (decimals allowed, e.g. 16.5).
- Bajri (zero, adha, pona, khaka, 3/8 share one rate; "38" probably means 3/8, PENDING): tractor single 5000; dabala 7500; double 10000; dumper 22000 (sometimes 21000).
- Purana: tractor double 5000; dumper 10000.
- Kachra: tractor single 1500; double 2500.
- Rate list only PREFILLS a rate. The user can edit the rate on each delivery. The rate used is stored with that delivery. Changing the rate list never changes old deliveries or bills. Rates can differ per customer.

## Customers and ledger
- Customer udhaar (credit) is supported. One combined balance per customer across all vehicles. Vehicle is only a report filter.
- Balance = active delivery totals - active payments. Soft-deleted items are excluded but kept for audit.
- Customer account shows history, billed total, paid total, outstanding.
- Payment allocation to specific deliveries: PENDING (proposal: oldest first, manual override). Until confirmed, build only the simple balance formula.
- Payment methods: Cash CONFIRMED. Bank Transfer / Easypaisa / JazzCash PROPOSED as labels only. Non-cash payments never change physical cash balances.
- PDF bill with share sheet: preserve saved item, unit, quantity, rate and total.

## Delivery entry flow (CONFIRMED)
Step by step; each next input is disabled until the previous is filled:
1. Number of loads that day (so identical loads are one entry). "2 loads" = every load has identical details; total quantity = loads x quantity.
2. Item (ret, int, bajri sizes, purana, kachra) 3. Quantity/measure 4. For bricks: mark, then quality 5. Customer 6. Vehicle (blank if customer picks up) 7. Rate (prefilled, editable). A load with different details is a separate entry.

## Cash custody (CONFIRMED)
Exactly two cash accounts: Business/Owner and Driver Syed Ahmed. No cash account for Syed Ali or Syed Muhammed.
- Customer cash payment: one payment record, increases the selected custodian once.
- Owner -> driver advance, driver -> owner return: internal transfer (not income, not expense).
- Expense paid by driver: one expense record, reduces driver cash once.
- Cash held is not profit.

## Purchases, diesel, expenses
- Supplier purchases and diesel are paid immediately; no supplier payable.
- Purchase record: date, supplier, material, quantity/unit, total paid, method, cash custodian, notes (PROPOSED).
- Diesel: bought in bulk (~300 L), record litres, rate per litre, total, optional pump reference price and saving. No per-vehicle consumption.
- Expense categories: labour/loading, repairs/maintenance, tyres/parts, hired vehicle/machinery, driver salary, general. Linked optional vehicle/project/purchase.
- Never record the same amount as both a purchase and an expense.

## Projects / theka (PROPOSED, optional)
Group income and direct costs; result = income - costs; may be a loss. Do not double count.

## Accounting invariants
Every real-world money event is counted once. Transfers are not income/expense. Totals and balances are computed by the database (views/functions), not by the app. Use Postgres `numeric`, Dart `Decimal`.

## Corrections
Wrong payment/expense/transfer: audited reversal, not silent delete. Exact flow PENDING (log it, build simple soft-delete with archive; deleted items are permanently removed after 2 months). Deleting a customer or a delivery requires typing its name to confirm. Logout needs a confirmation dialog.

## Users and permissions
Separate logins (Supabase Auth email/password, public signup disabled), `created_by` and timestamps on every record. Owner/staff vs equal permissions: PENDING. Never allow anonymous access to business data.

## Other PENDING items (do not invent)
Purana definition; 38 = 3/8; dumper-to-redi; brick rate by quality; Zarang counting; land-leveling partial hours (use agreed total); bulldozer in vehicles table or not; app name; customer reminder notes scope.
