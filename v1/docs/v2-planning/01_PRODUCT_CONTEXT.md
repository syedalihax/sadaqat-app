# Product Context

## Product goal
Replace repeated paper-register writing with one reliable digital record. Record a delivery, payment, purchase, expense or cash movement once. Generate customer ledgers, balances, reports and bills from saved records.

Success priorities:
1. Financial correctness and auditability.
2. Fast, low-typing entry for daily use.
3. Clear customer history.
4. Visibility of business cash and cash held by each person.
5. Easy reports and backups.
6. Preserve stable V1 behaviour.

## Business users and access
Business owner: **Syed Muhammed**.
Users explicitly identified:
- Syed Muhammed
- Syed Ahmed (driver / uncle)
- Syed Ali

Expected user count: 3–10. All authenticated users are trusted business participants and should have the same access to business records and functions. Do not create a staff-vs-owner feature restriction for these three users.

Keep individual authentication accounts and record `created_by` / timestamps for accountability. Equal permissions do not mean shared login credentials or removing authentication.

Before changing the existing `profiles.role` design or RLS policies, audit current code and migrations. Prefer a safe migration that grants the same business permissions to all authenticated users. Do not weaken logged-out access. Never expose the Supabase service-role key.

## What V1 already documents as implemented
The uploaded V1 documentation describes:
- Email/password login; public signup disabled.
- Customer list, search, add/edit.
- Delivery entry and editable rate list.
- Customer account with delivery history, totals and balance.
- Payment entry and customer account payment history.
- Date-range customer account filters.
- Customer PDF bill and Android share sheet.
- Daily/monthly and vehicle/driver reports.
- CSV export.
- Phone-local queue for new deliveries/payments, with on-device verification still outstanding.
- Local caching of customer names and delivery options.

Do not rebuild these without verifying the actual code and identifying a real gap.

## Business operations
The business sells and/or provides:
- Ret (sand)
- Int (bricks)
- Bajri (gravel)
- Purana / old material
- Kachra / waste removal
- Demolition and excavation (one combined service category for now)
- Land leveling / blade service (hourly)
- Loading, transportation and delivery services for other suppliers/customers

Projects/deals may be:
- Fixed contract / theka (profit or loss possible).
- Per-load pricing.
- Hourly service.
Every project/deal should be separately identifiable and reportable.

## Materials and stack
- Materials may be purchased and placed in the business yard/stack.
- Purchased materials become business-owned after purchase/unloading.
- Ret and bajri stock quantities are NOT tracked. The business buys and sells throughout the day and cannot reliably estimate remaining physical stock.
- Do not add inventory counts, stock valuation, reorder levels or stock reconciliation for ret/bajri as a V2 requirement.
- Brick direct delivery versus yard transfer may be recorded as delivery workflow details if supported by actual code and owner-approved UI.

## Purchase and supplier payment
- Sand supplier (Dasular) is usually paid immediately in cash.
- Diesel is paid immediately at purchase.
- Suppliers do not provide credit in the described workflow. Do not build supplier payable/udhaar as a core feature.
- Crusher gravel load price Rs. 5,000–6,000 includes BOTH gravel material and loading. It is not a loading-only fee.
- Diesel is purchased in bulk, often around 300 litres, to save roughly Rs. 2–5 per litre compared with pump price.
- No vehicle-wise diesel consumption/mileage/fuel-efficiency tracking is maintained. Do not invent such tracking.

## Important operating examples (examples, not fixed rates)
- Sand Dasular purchase about Rs. 34,000; one Dasular is roughly three business dumper loads.
- Sand screening labour about Rs. 1,300 per Dasular load, sometimes more; it is for the whole Dasular load, not each dumper.
- Crusher bajri about Rs. 5,000–6,000 per dumper load including material and loading.
- Bricks: factory loading example Rs. 1,800 for 4,000 bricks with three workers; yard loading example Rs. 200 per 1,000 bricks. These are different contexts.
- Waste loading labour example: two workers together receive about Rs. 300 for one tractor single load; double load about Rs. 600.
- Driver monthly salary example Rs. 50,000.
- Land leveling example Rs. 6,000/hour.
- Repairs vary widely; examples have ranged from Rs. 500 to Rs. 150,000.
Do not hard-code examples as universal prices. Use editable transaction values and, where appropriate, configurable rate lists.

## Units
Business uses all these measures:
- Bori
- Redi
- Zarang
- Tractor Single
- Tractor Double
- Tractor Dabala
- Dumper

These are valid business measurement units. Small household purchases may use Bori/Redi/Zarang; larger projects use tractor/dumper measures. Do not remove units or force all sales into vehicle loads. Do not invent conversions. Only use a conversion if owner confirms it and the data model supports it.
