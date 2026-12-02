# PRD: Hisaab Kitab App (working name)

Mobile app (Android only) for a family construction-material supply business: bricks (int), sand (ret), gravel (bajri) delivered by 2 tractors and 1 dumper.

## 1. Problem

All records are on paper and the same data is written in about 4 places:

1. Tractor load notebook (who took which load, which date, for whom)
2. Separate dumper notebook (uncle's loads)
3. Big customer register (one page per customer: date, item, quantity, rate, page total)
4. Challan/bill book (father copies from the register, then sometimes photographs the bill and sends it on WhatsApp)

Results:
- One customer's full account takes 10 to 15 minutes to calculate.
- Finding old records (even 3+ years old) means searching through registers.
- Copying by hand causes mistakes and wastes time.

## 2. Goal

Write each delivery ONCE. Everything else (customer account, totals, balance, bill) is produced automatically.

Success metrics:
- Open a customer and see the full account with total and balance in 5 seconds or less (about 2 taps).
- Enter a new delivery in 30 seconds or less.
- Create a bill and share it on WhatsApp in 3 taps or less.
- Zero calculation mistakes (totals and balances are always correct).

## 3. Users

| User | Role in app | Notes |
|---|---|---|
| Father (CEO) | owner | Uses mobile daily. Sees everything, can delete/correct. Needs very simple screens. |
| Uncle | staff | Drives the dumper. Enters deliveries and payments. |
| Syed Ali | owner/admin | Builds and maintains the app, also drives a tractor. |

All users are on Android phones. No public signup: accounts are created by the owner in the Supabase dashboard.

## 4. Features by milestone

### Milestone 1 (MVP: must be in the hands of father and uncle first)
- Login (email and password, Supabase Auth)
- Customer list: add, edit, search by name
- Delivery entry: customer, date (default today), vehicle, item, quantity, unit, rate. Total is calculated automatically.
- Customer account screen: list of all deliveries, total billed, total paid, balance

### Milestone 2
- Payments: record money received from a customer
- Bill as PDF for a customer (date range) and share on WhatsApp
- Filter customer account by date range

### Milestone 3
- Vehicle/driver reports (how many loads per vehicle per day/month)
- Daily summary screen
- Export all data as CSV (manual backup)
- Offline entry queue (entries saved on the phone when there is no internet, sent later)

### Milestone 4 (optional)
- Import of old register records
- Reminders for customers with large unpaid balance

## 5. Non-goals for version 1

- iPhone support, web app
- Own Node.js/Express server (not needed; see ARCHITECTURE.md)
- Full offline sync with conflict handling
- Multi-business or multi-company support
- Inventory/stock tracking, accounting, tax

## 6. Requirements

- Android only.
- Big buttons, simple screens, minimum typing (users are not tech-savvy).
- All money values must always be correct. No rounding surprises.
- Nothing is ever lost: deleted records are soft-deleted (hidden, recoverable).
- Currency: PKR, displayed as `Rs.`.
- Dates shown as DD/MM/YYYY.

## 7. Open questions (owner must answer before related work starts)

1. UI language: English, Urdu script, or Roman Urdu labels?
2. Exact list of units used (trolley, redi, zarang, 1000 bricks, piece, full load?) and whether each item has a fixed unit.
3. Is the rate different for each customer, or per item per day?
4. What must the bill look like (shop name, phone, logo, serial number)?
5. Should old register records be imported, or start fresh from a fixed date?
