# Screen Specs (25 approved screens)

For each screen: open the latest screen HTML and matching screenshot. Home's latest HTML is `design/html/02_home_claymorphism_bento.html`; the 25 numbered references remain useful for other screens. Below: purpose, content, behavior, data, navigation. "Hide toggle" = 👁 button that masks the amount.

## Navigation map
- Bottom-nav shell (4 items): Home, Handover, Payment, More. Dumper Book, General Book, and Customer Book are opened from Home.
- Pushed flow screens (no bottom nav, back chevron): 06 Customer detail, 07 Bill, 08 Bill complete, 09-12 Receive payment, 13-14 Cash handover, 15 Services, 16 Expenses, 17 Add tractor/zarang load, 18 Material purchases, 19 Rate list, 21 Diesel, 22 Detailed reports, 23 Add dumper trip, 24 Projects & deals, 25 Yard settings.
- Entry points that ARE drawn: Home tiles -> 03, 04, 05, تھوک ڈیزل -> 21, خریداری -> 18, اخراجات -> 16, ریٹ لسٹ -> 19. Dumper Book -> 23, 16 (اخراجات), 13 (نقدی حوالگی). General Book -> 17 (نیا اندراج), 13, 15 (خدمات), 16. Customer Book -> 09 (رقم وصول کریں), tap row -> 06, add-customer icon. Customer detail -> 09 (preselected customer), 07 (بل بنائیں). More -> 19, 25 (گاڑیاں اور ڈرائیورز, اینٹ بھٹہ مارکے), 22 (روزانہ رپورٹ / ماہانہ), CSV backup, close day, logout.
- Entry points NOT drawn (decide minimal, log in DECISIONS_LOG.md): 24 Projects & Deals (add a row in More, same style as the other More rows), 22 from "ماہانہ".

## 01 Login (`01_login`)
The owner's latest supplied screenshot supersedes the older login reference: use the light neutral background, Version 2.0 label, centered English welcome, dark navy rounded book icon with amber accent, and bilingual supplier name. Place the email and password fields in a large white rounded card, with English/Urdu forgot-password links, a navy login button with amber Urdu label, OR divider, Google button, and underlined English privacy label. Keep the copyright at the bottom. Errors remain visible only after a failed action. Forgot password sends a Supabase recovery email that deep-links into the app to set a new password.

## 02 Home (`02_home`)
Use the owner's latest Stitch dashboard reference: light neutral canvas; deep navy header with profile and notification icons; dark navy gradient received-cash card with the live date, hide toggle, and card-chip/bubble illustrations; three white illustrated book tiles (Dumper Book -> 03, General Book -> 04, Customers -> 05); a 2x2 grid of white illustrated actions (diesel -> 21, purchase -> 18, expense -> 16, rates -> 19); and a white recent-entries card showing the latest three records, expandable to six. Keep the bilingual English/Urdu labels, compact clay shadows, and four-item navy bottom navigation (Home, Handover -> 13, Payment -> 09, More -> 20). Entries use actual deliveries, payments, services, expenses, purchases, diesel, and paired cash transfers from the database; never use reference sample names or amounts.

## 03 Dumper Book (`03_dumper_book`)
Use the latest Dumper Stitch reference: a single-row navy header with truck illustration and notification indicator; a champagne-gold `Driver Cash` card with a hide toggle, live driver-account balance, today's dumper load count and cash spent; then three illustrated action tiles (New Load -> 23, Expenses -> 16, Handover -> 13). Show a bilingual dated records heading with a calendar menu for Today / This Month / All / custom range, followed by a divided white record list. Preserve actual deliveries, payments, purchases, diesel, expenses, services, handovers, and adjustments from Supabase; never use sample names, amounts, dates, or counts. Today's cash-spent total includes outgoing driver-account expense entries, including purchases and diesel, and excludes transfers. Record rows are Urdu-first with no timestamps or middle-dot separators; keep user-entered names and notes intact. No bottom-nav item is highlighted while viewing this page.

## 04 General Book (`04_general_book`)
Charcoal hero `آج کا جنرل کام` (today's total value of general-book work) + hide toggle, chips (`N ٹریکٹر اور زرنگ`, `N خدمات`). Tiles: نیا اندراج -> 17, نقدی حوالگی -> 13, خدمات -> 15, اخراجات -> 16. Records list with the same date filters. Rows: tractor load, service (land leveling...), waste pickup (+ cash), stock purchase (-, owner cash), zarang supply (+ cash).

## 05 Customer Book (`05_customer_book`)
Top: `N فعال پروجیکٹس`, title, add-customer button. Search `کسٹمر یا پروجیکٹ تلاش کریں...`. Wide teal-clay button `رقم وصول کریں` -> 09. Filter chips: سب / قرضدار / حساب ختم / فعال پروجیکٹس. Card list grouped under `فعال پروجیکٹس` and `مکمل شدہ پروجیکٹس`; row = initials avatar, name, balance (`روپے 1,42,000` terracotta) + status text (قرضدار / حساب ختم). Tap -> 06. Add customer: small form (name, phone, project status) in a bottom sheet in the same style (not drawn; log it). Delete customer = soft delete with type-name confirm.

## 06 Customer detail (`06_customer_detail`)
Top: back, `جاری منصوبہ` caption + name, phone (call) button. Terracotta hero `باقی قرضداری` + hide toggle + two sub-stats (`دسمبر بل`, `دسمبر وصولی (نومبر حساب صاف)`). Actions: `رقم وصول کریں` -> 09 (customer preselected), `بل بنائیں` -> 07. `کھاتہ تاریخ`: period chip (calendar) and chips نومبر – دسمبر / دسمبر 2026 / نومبر 2026 / custom range (`از`, `تا`); filter chips سب / لوڈز / وصولیاں. Month cards: header (`دسمبر 2026`, `بل: ... · وصول: ...`, status chip `بقایا روپے X` or `حساب ختم`), rows for loads (truck/tractor icon, description, date and time, amount) and payments (hand-coins or Easypaisa/bank icon, `+ روپے X`, `ڈرائیور سید احمد` / `مالک` = receiver).

## 07 Customer bill (`07_customer_bill`)
Top: back, `ڈیجیٹل بل`, customer name, switch `پرانا حساب` (include old balance). Period chips (نومبر – دسمبر 2026, دسمبر 2026, نومبر 2026, `مخصوص تاریخ` with از/تا and `تاریخ لاگو کریں`). Bill sheet: logo + business name + `بل نمبر: #HB-NNNN`, customer, period, date; table (تاریخ، تفصیل / مقدار اور ریٹ، رقم), totals (`کل بل`, `پرانا حساب`, `وصول شدہ رقم (سید احمد)` as negative, `باقی رقم`), signature image, bill date. Buttons: `شیئر کریں`, `تصویر محفوظ کریں`. Bill text format per line: `1 لوڈ 4000 اینٹ اول HZR · ریٹ 20/اینٹ`, `2 ڈمپر بجری 3/8 · 2 × 22,000`, `15 ریڑھی زرنگ ریت · 15 × 300`. Saving creates a bill record with number HB-NNNN and a snapshot of its lines, then -> 08.

## 08 Bill complete (`08_bill_complete`)
Success check card: `بل محفوظ اور تیار ہے`, business + bill number, segmented `محفوظ تصویر` / `شیئر شدہ`, summary (customer, period, bill date, remaining). Buttons: `بل شیئر کریں` (share image via share sheet), `کسٹمر کھاتہ پر واپس جائیں` -> 06, `بل دوبارہ دیکھیں` -> 07 read-only. Toast `شیئر مینو کھل گیا`.

## 09-12 Receive payment flow (neumorphic steps)
Step indicator (3 steps) in the top bar.
- 09 Customer: `کسٹمر منتخب کریں`, search by name or phone, `حالیہ وصولیاں` list (initials, name, last payment amount and date, `بقایا` amount), radio selection, empty search text `آپ کی تلاش کے مطابق کوئی کسٹمر نہیں ملا۔`. Bottom button `اگلا: رقم درج کریں (name)`.
- 10 Amount: `رقم درج کریں`, `وصولی از: name`, big amount input with `روپے`, `ابھی تک کا بقایا` chip (tap = fill full outstanding), `+ نوٹ شامل کریں`. Button `آگے بڑھیں`. Amount must be > 0.
- 11 Confirm: method tiles (نقد, ایزی پیسہ, جاز کیش, بینک ٹرانسفر), receiver chips (سید احمد, سید محمد, سید علی), customer card with phone, summary (amount, date picker default today, remaining after payment). Button `ادائیگی محفوظ کریں`.
- 12 Complete: check animation, `رقم وصول ہو گئی`, business + `#PR-NNNN`, amount, details (customer, method, receiver, date, remaining). Buttons `واٹس ایپ پر شیئر کریں`, `کسٹمر کھاتہ پر واپس جائیں` -> 06, `مزید رقم وصول کریں` -> 09.
Saving = one payment record (+ cash account movement for cash). Receipt text for WhatsApp in Urdu.

## 13-14 Cash handover
- 13: top `کیش ہینڈ اوور`, subtitle. `منتقلی کی سمت`: two tiles `ایڈوانس / خرچہ  مالک ← سید` and `کیش واپسی  سید ← مالک`. `تحویل کا اثر`: two cards (مالک کیش, سید احمد) each with delta chip (-/+ amount), new balance, `پہلے: روپے X`, centre arrow that flips with direction. Amount input (big) + chips 5,000 / 10,000 / 20,000 / 50,000, date, optional note. Button `رقم منتقل کریں`. Amount cannot exceed the sender's balance (balance never below 0).
- 14 Receipt: `کیش ہینڈ اوور مکمل`, `#CH-NNN`, amount, direction chip, before/after cards, date, note. Buttons `واٹس ایپ پر شیئر کریں`, `جنرل بک پر واپس جائیں` -> 04, `نیا کیش ہینڈ اوور` -> 13.

## 15 Services (`15_services`)
Four service tiles (زمین ہموار کرنا بلیڈ · فی گھنٹہ, کچرا اٹھانا ٹریکٹر ملبہ, توڑ پھوڑ اور کھدائی, لوڈنگ / کرایہ دیگر گاڑی). For leveling: hours stepper (`2 گھنٹے`) with rate pill `روپے 6,000 / گھنٹہ`; total = hours x rate (editable). Big total `سروس بل کی رقم` + chips (4,500, 6,000, 12,000, 22,000). `+ نوٹ / مزدوری شامل کریں` reveals `مزدوری / کرایہ لاگت` and a note. Customer / site: switch کھاتہ / نقد + customer chips. Button `سروس محفوظ کریں`, toast `سروس محفوظ ہو گئی`.

## 16 Expenses (`16_expenses`)
Category tiles: تھوک ڈیزل (اسٹاک خریداری), مزدوری اور جالی (لوڈنگ / چھان), مرمت (ٹائر / پرزہ جات), تنخواہ اور دیگر (ڈرائیور / عام). Diesel category shows a strip: litres stepper, `300 لیٹر × روپے 290` and saving pill `بچت روپے 1,500`. Big amount `خرچے کی رقم` + chips (1,300, 5,000, 15,000, 87,000; selected chip highlighted terracotta). Note/supplier, date. `ادائیگی بذریعہ`: three tiles مالک کیش / سید احمد / بینک-آن لائن (غیر نقد) with balances and pill `بعد میں: روپے X` or `نقد رقم میں کوئی تبدیلی نہیں`. Terracotta button `خرچہ محفوظ کریں`. Default amounts per category in the HTML are demo values: do not prefill real data from them.

## 17 Add tractor / zarang load (`17_add_tractor_zarang_load`)
Material tabs (ریت, اینٹ, بجری, پرانا مال). Bricks: quality (اول, دوم, کنکر) and mark (NSR, 105, HZR ... from settings). Bajri: size (زیرو, آدھا, پونا, 3/8). Vehicle type chips (ٹریکٹر سنگل, ڈبلہ, ڈبل, زرنگ). Loads stepper, rate pill from the rate list, big total (editable), note, customer (کھاتہ/نقد + chips). Button `لوڈ محفوظ کریں`; toast `لوڈ جنرل بک میں محفوظ ہو گیا`.

## 18 Material purchases (`18_material_purchases`)
Subtitle `اڈے کے لیے خریدا گیا مال — فوری ادائیگی`. Material tabs; brick quality + mark; bajri size; vehicle type (ڈمپر, ٹریکٹر سنگل, ڈبلہ, ڈبل); loads stepper; rate pill; big amount `خریداری کی رقم`; date `13/12/2026`; note/supplier; paid-by tiles with `بعد میں`. Terracotta button `خریداری محفوظ کریں`.

## 19 Rate list (`19_rate_list`)
Search + filters (سب, میٹریل, گاڑیاں, خدمات). Groups: `میٹریل اور ٹریکٹر لوڈز`, `ڈمپر اور زرنگ`, `خدمات`. Row: icon, title, subtitle, rate. Tap row -> bottom sheet with a number field and `اپ ڈیٹ کریں`, toast `ریٹ اپ ڈیٹ ہو گیا`. Owner only. Values in the design are samples; seed with legacy rates from business rules.

## 20 More & reports (`20_more_reports`)
Top: business name, title, cloud-check icon (sync/backup status). Dark card `کل نقد تحویل` with date and two balances (مالک کیش, سید احمد). Tiles `رپورٹس اور بیک اپ`: روزانہ رپورٹ, ماہانہ (current month), CSV بیک اپ, دن بند کریں (WhatsApp). List `اڈہ اور رسائی`: ریٹ لسٹ اور پیمانے -> 19, گاڑیاں اور ڈرائیورز -> 25, اینٹ بھٹہ مارکے -> 25, لاگ آؤٹ (confirm dialog first).

## 21 Bulk diesel (`21_diesel_bulk_purchase`)
Dark strip `اڈہ ٹینک اسٹاک` (see PENDING in business rules) and `آخری خریداری روپے 290/لیٹر`. Pump/supplier chips (شیل پمپ کوئٹہ, پی ایس او اسٹیشن, اٹک فیول; from DB, editable). Litres stepper (step 100) + chips 100/200/300/500, rate per litre input, big total, note `پمپ پرچی / نوٹ`, date, paid-by tiles. Button `ڈیزل خریداری محفوظ کریں`.

## 22 Detailed reports (`22_detailed_reports`)
Period chips (آج, اس ہفتے, دسمبر 2026, مکمل). Dark hero `خالص آمدنی` with `کل آمد` and `کل خرچ و خریداری`. `کھاتہ وار تفصیل` 4 tiles (ڈمپر کھاتہ, جنرل بک, خدمات آمدن, خریداری و ڈیزل) with counts and totals. `نقد تحویل مطابقت` card. Button `مکمل رپورٹ CSV تیار کریں` -> writes CSV and opens the share sheet.

## 23 Add dumper trip (`23_add_dumper_trip`)
Top `نیا ڈمپر چکر`, subtitle `10 ویلر ڈمپر ڈیلیوری · سید احمد`. Material tabs; bajri size chips (پونا, آدھا, زیرو, خاکہ, 3/8); brick quality (اول, دوم, کنکر); load type chips (فل ڈمپر لوڈ, ہاف لوڈ, صرف کرایہ) which change the rate pill; trips stepper; big total (= trips x rate, editable); note `پمپ / سائٹ نوٹ`; customer (کھاتہ/نقد + chips). Button `ڈمپر چکر محفوظ کریں`, toast `ڈمپر چکر محفوظ ہو گیا`. Cash sale increases the driver's cash.

## 24 Projects & deals (`24_projects_deals`)
Dark hero `فعال پروجیکٹس منافع` with `کل سائٹ بلنگ` and `براہِ راست خرچ`. Filter chips (سب, فعال, مکمل). Cards: project name, subtitle, status chip, three stats (آمد, خرچ, منافع; loss shown in terracotta). Bottom: field `نئے پروجیکٹ کا نام` + `شامل کریں`, toast `نیا پروجیکٹ شامل ہو گیا`.

## 25 Vehicles, brick marks, access (`25_yard_settings`)
`گاڑیاں اور ڈرائیورز` (10 ویلر ڈمپر - سید احمد, ٹریکٹر سنگل/ڈبلہ/ڈبل, زرنگ لوڈر, each with active chip), `اینٹ بھٹہ مارکے` (toggle chips HZR NSR 105 102 101, add new mark field + `شامل`), `کیش کھاتے اور صارف رسائی` (مالک کیش = admin full access; سید احمد = ڈرائیور with Dumper Book, receiving and handover). Button `سیٹنگز محفوظ کریں`, toast `سیٹنگز محفوظ ہو گئیں`. Owner only.

## Not part of the app
Screenshots #26 and #27 that came with the design zip (a game UI) were unrelated and are NOT included.
