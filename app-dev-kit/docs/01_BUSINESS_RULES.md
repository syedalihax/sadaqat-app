# Business Rules

Tags: CONFIRMED = build. DESIGN = decided by the approved designs. PROPOSED = safe minimal version. PENDING = do not invent; build the minimal version and log it in DECISIONS_LOG.md.

## Materials (DESIGN)
- Ret (ریت, sand), Int (اینٹ, brick), Bajri (بجری, gravel), Purana maal (پرانا مال, old material; exact meaning PENDING), plus services (see below).
- Brick quality: اول (1 No), دوم (2 No), کنکر (Kanker). Brick marks (بھٹہ مارکہ): HZR, NSR, 105, 102, 101 + new marks added in settings (toggle on/off). Mark names: trim, uppercase, save once.
- Bajri sizes: زیرو, آدھا, پونا, خاکہ, 3/8 (the old "38 bajri" = 3/8, now shown as one of the sizes).
- Vehicle/measure types: ڈمپر (10-wheeler), ٹریکٹر سنگل, ڈبلہ, ڈبل, زرنگ. Do NOT invent conversions between them. Legacy: single tractor = 20 redi, dabla = 30, double = 40 (sand); dumper-to-redi is unknown.

## Books and where entries live (DESIGN)
- Dumper Book: dumper trips (material delivered by the 10-wheeler), dumper expenses, cash handover. Cash custodian shown: Syed Ahmed.
- General Book: tractor/zarang loads, services, expenses, cash handover, stock purchases.
- Customer Book: accounts (people or sites). A customer can be tied to projects. Status: active project / completed project. Balance status: قرضدار (owes) or حساب ختم (settled).
- A trip is not always a sale; record the real purpose.

## Sales (DESIGN)
- Sale type is "کھاتہ" (credit to a customer account) or "نقد" (cash). Cash sale uses the special customer "نقد گاہک" (cash customer) or a named customer and is paid immediately.
- Dumper trip: material, size/quality/mark when relevant, load type (فل ڈمپر لوڈ / ہاف لوڈ / صرف کرایہ = freight only), number of trips (stepper), rate (prefilled from the rate list, shown as a pill, total editable), note (pump/site), customer.
- Tractor/zarang load: material, quality/mark/size when relevant, vehicle type (ٹریکٹر سنگل / ڈبلہ / ڈبل / زرنگ), number of loads, rate, total, note, customer.
- Total = loads x rate by default; the user may overwrite the total. The rate used is stored with the entry. Changing the rate list never changes old entries or bills. Rates can differ per deal.
- Rates in the designs are samples. Seed the rate list only with the legacy values below, all editable and flagged "unconfirmed" in DECISIONS_LOG.md.

## Legacy prefill rates (editable, not guaranteed current)
Ret: redi 300, zarang 300, tractor single 5500, dabla 8500, double 11000, dumper 24000. Int: 20 per brick. Bajri: single 5000, dabla 7500, double 10000, dumper 22000. Purana: double 5000, dumper 10000. Kachra: single 1500, double 2500. Land leveling: 6000 per hour.

## Customers and ledger (DESIGN + CONFIRMED)
- Customer udhaar (credit) is supported. One combined balance per customer.
- Balance = billed (loads + services on credit) - payments received. Soft-deleted rows excluded.
- Customer detail shows: remaining balance, bill total of the current month, received total, history grouped by month with status chips, filters (all / loads / payments) and date range chips.
- Payment allocation to specific deliveries: PENDING. Do not build; use the simple balance.

## Receiving payments (DESIGN)
3 steps: choose customer -> enter amount -> confirm. Methods: نقد (cash), ایزی پیسہ, جاز کیش, بینک ٹرانسفر. Receiver (وصول کنندہ): سید احمد, سید محمد, سید علی.
- Cash payment increases a physical cash account once. Non-cash methods never change cash balances.
- ASSUMPTION (log it): receiver سید احمد -> driver cash account; سید محمد and سید علی -> owner cash account.
- Receipt number format PR-NNNN; shareable on WhatsApp.

## Cash custody (CONFIRMED + DESIGN)
Exactly two physical cash accounts: مالک کیش (Business/Owner) and سید احمد (driver). Handover (کیش ہینڈ اوور): direction مالک ← سید (advance/expense) or سید ← مالک (cash return); preview before/after for both accounts; receipt CH-NNN. Transfers are not income or expense.
- Cash sales in the Dumper Book increase the driver account. Cash in the General Book: ASSUMPTION owner cash (log it).
- Purchases, diesel and expenses are paid from: مالک کیش, سید احمد, or بینک / آن لائن (non-cash: no change in cash). The screen shows "بعد میں: روپے X" (balance after) for cash accounts and "نقد رقم میں کوئی تبدیلی نہیں" for non-cash.

## Purchases, diesel, expenses (DESIGN + CONFIRMED)
- Material purchases (میٹریل خریداری): paid immediately, becomes business-owned. No supplier credit.
- Bulk diesel (تھوک ڈیزل): pump/supplier choice, litres (stepper + chips 100/200/300/500), rate per litre, total, note, paid-by. Savings vs pump price shown on the expense screen (300 L x 290 vs pump 295 = saving 1,500). Tank stock card (e.g. "420 لیٹر موجود"): how stock goes down is PENDING; show last purchase info and show the stock figure only as litres purchased/entered, log it. No per-vehicle consumption.
- Expenses (اخراجات) categories: تھوک ڈیزل (stock purchase), مزدوری اور جالی (loading/screening), مرمت (tyres/parts), تنخواہ اور دیگر (driver/general). Quick amount chips. Never record the same amount as both purchase and expense.

## Services (DESIGN)
Types: زمین ہموار کرنا (land leveling, per hour, hours stepper, default 6000/hour), کچرا اٹھانا (waste pickup), توڑ پھوڑ اور کھدائی (demolition and excavation, one category), لوڈنگ / کرایہ (loading/rental of other vehicle). Fields: bill amount, optional labour/rental cost, note, customer (credit or cash). Partial-hour billing is PENDING: allow the agreed total.

## Projects & deals (DESIGN)
Sites/projects with income (آمد), direct cost (خرچ), profit (منافع); filters all/active/complete; create new project by name. Result = linked income - linked direct costs; may be a loss. Do not double count.
For the existing V2 project summaries, use linked delivery and service totals as recorded/billed income minus project-linked expenses. Label the difference as recorded net, not cash profit; do not include the unused `project_costs` table in the same summary.

## Bills (DESIGN)
Digital bill for a customer and a period: bill number HB-NNNN, business header, table (date, description with quantity and rate, amount), totals: total bill, old balance (toggle "پرانا حساب"), received amount (shows receiver, e.g. سید احمد), remaining, signature image `design/assets/syed_ahmed_signature.jpg`, date. Actions: share, save as image. Bill lines preserve the saved item, quantity, rate and total.

## Reports (DESIGN)
Detailed reports for today / this week / month / all: net income = total income - total expenses & purchases; breakdown per book; cash reconciliation (owner + driver = total). CSV report/backup. "دن بند کریں" = close the day and share summary on WhatsApp. Definition of "income" (billed vs received) is PENDING: show billed totals and log it.

## Users and roles (DESIGN)
- Owner (مالک / admin): full access: all books, rates, reports, settings.
- Syed Ahmed (ڈرائیور): Dumper Book, receiving payments and cash handover only.
- Syed Muhammed and Syed Ali: ASSUMPTION owner-level access (log it).
- Separate logins, `created_by` and timestamps everywhere. Public signup disabled. Only pre-approved members may use the app (see `docs/07_SUPABASE_AND_AUTH.md`).

## Corrections
Deleting is soft delete (archive; permanently removed after 2 months). Deleting a customer or an entry requires typing its name in a confirm dialog. Logout asks for confirmation. Financial corrections: audited reversal (flow PENDING, keep simple).

## Accounting invariants
Every money event is counted once. Transfers are not income or expense. Totals/balances are computed in the database (views/functions), not in Flutter. Postgres `numeric`, Dart `Decimal`.

## PENDING list (do not invent)
Purana definition; dumper-to-redi; brick rate by quality; Zarang counting rule; partial hours; tank stock decrease; "income" definition in reports; payment allocation; entry point for Projects & Deals and Detailed Reports (not drawn; see screen specs).
