# FLUTTER SPECS: CUSTOMER BOOK, CUSTOMER DETAIL & KHATA HISTORY

Use this document **together with** `FLUTTER_CONVERSION_GUIDE_AND_CHECKLIST.md` + each screen's HTML and screenshot.
- **Root `Scaffold`:** Strictly `TextDirection.ltr`.
- **Customer names, project/site names (`کار: گلبرگ پلازہ`), products (`ریت`, `باجری`, `کرش`, `مٹی`), and ledger entries:** **100% URDU ONLY** (NEVER translate to English).

---

## 1. Customer Book (`screens/customer-book/CustomerBook.html`)

- **Header (`#141A26`, rounded-b `24px`):**
  - Left: `40x40` circular `arrowLeft` back button.
  - Center: `"Customers"` (`18px ExtraBold` white) + `"کسٹمرز"` (`12px Bold` `#F79E1B`, `TextDirection.rtl`).
  - Right: `40x40` notification bell with `#F79E1B` dot.
- **Search & Filter Section:**
  - Search input (`#FFFFFF`, `16px` radius, `#EAE6DC` border, `clay` shadow): left `magnifyingGlass` icon, placeholder `"Search customer... / کسٹمر تلاش کریں"`.
  - Horizontal filter pills: `All` (active `#141A26` bg, white text), `قرضدار`, `ختم`, `محفوظ` (inactive `#FFFFFF` bg, `#525862` text, `TextDirection.rtl`).
- **Customer List Section:**
  - Header row: Left `"Customer List"`, Right `"کسٹمرز فہرست"` (`TextDirection.rtl`).
  - Single white `16px` `clay` card:
    - Sub-header row: Left `"Active Projects"`, Right `"فعال پروجیکٹس"` (`TextDirection.rtl`).
    - Customer rows (`Row`, LTR):
      - Left: `36x36` circular user avatar (`#B53B1A`, `#252A34`, `#8F5900` for qarzdar; `#15803D` for settled) + **Urdu-only customer name** (`حاجی اکبر`, `النور بلڈرز`, `طارق محمود`, `TextDirection.rtl`).
      - Right (`Column`, `CrossAxisAlignment.end`): Balance (`Rs. 142,000` in `#B53B1A` or `Rs. 0` in `#15803D`, `tabularFigures`) + Urdu status (`قرضدار` or `حساب ختم`, `TextDirection.rtl`).
- **Floating Action Button (above Bottom Nav, bottom-right):**
  - `56x56` circular `#141A26` button with `#F79E1B` `userPlus` icon and `clayNavy` shadow.
- **Bottom Nav:** Standard 4-tab LTR bar.

---

## 2. Customer Detail (`screens/customer-detail/CustomerDetail.html`)

- **Header (`#141A26`, rounded-b `24px`):**
  - Left: `40x40` circular `arrowLeft` back button.
  - Center (`Expanded`): **Urdu-only customer name** (`حاجی اکبر`, `20px ExtraBold` white, `TextDirection.rtl`).
  - Right: Row of 3 `36x36` circular `white/10%` buttons: `pencilSimple` (white), `whatsappLogo` (`#4ADE80`), `phone` (white).
- **Hero Customer Balance Card (`24px` radius, `TextDirection.rtl`):**
  - Gradient: `AppColors.customerCardGradient` (`#B53B1A` -> `#922B10` -> `#6B1C08`), white text.
  - Line 1: `"کار: گلبرگ پلازہ"` (`16px Bold` `white/95%`, smaller than balance line below).
  - Line 2 (`Row`, space-between): Balance `"30,000 قرضدار"` (`24px ExtraBold`, `tabularFigures`) + `36x36` circular Eye Toggle button (`black/25%` bg) aligned on this line (`•••••• قرضدار` when hidden).
  - Bottom row (`borderTop: white/15%`): `"1 مہینے کا بل باقی"` + `"آخری ادائیگی: 09 دسمبر"`.
- **Action Bento Grid (2 Columns, `spacing: 12`):**
  1. `Receive Payment` / `پیسہ وصول` (transparent wallet + green incoming badge SVG).
  2. `Generate Bill` / `بل بنائیں` (transparent invoice + gold stamp SVG).
- **Recent Khata Section (`Records & Date` / `کھاتہ و تاریخ`):**
  - Filter pills: `All`, `لوڈز`, `وصول شدہ`.
  - White `24px` `clay` card with `1px` `#EAE6DC` dividers showing **max 5 recent entries** by default (`2 ڈمپر باجری`, `نقد وصولی`, `1 ٹریکٹر ریت`, `3 ڈمپر ریت`, `ایزی پیسہ ٹرانسفر`).
  - Bottom `"View All / سب دیکھیں"` button (`#FFFFFF`, `16px` radius, `clay` shadow, caret down/up) — tapping navigates to **Customer Khata History** (or expands).
- **Bottom Nav:** Standard 4-tab LTR bar.

---

## 3. Customer Khata History (`screens/customer-khata-history/CustomerKhataHistory.html`)

- **Header (`#141A26`, rounded-b `24px`):**
  - Left: `40x40` circular `arrowLeft` back button.
  - Center: `"حاجی اکبر"` (`19px ExtraBold` white) + `"کار: گلبرگ پلازہ"` (`12px SemiBold` `white/75%`, `TextDirection.rtl`).
  - Right: Invisible `40x40` spacer (NO calendar icon in header).
- **Month Selector & Horizontal Swipe Bar (`#FFFFFF`, `16px` radius, `clay` shadow):**
  - Left `<` (`caretLeft`) + Center clickable `"دسمبر 2026"` pill (NO down arrow next to month text) + Right `>` (`caretRight`).
  - Tapping center pill opens **Month Picker Bottom Sheet** (`#month-picker-sheet`): future month `جنوری 2027` is locked (`🔒 مقفل`), available months (`دسمبر 2026`, `نومبر 2026`, `اکتوبر 2026`) show record counts.
  - Support horizontal swipe (`GestureDetector` / `PageView`) on the ledger list to switch between months.
- **3-Column Monthly Summary Strip (`TextDirection.rtl`, `spacing: 10`):**
  1. `کل لوڈز`: `1,68,000` (`#1F2329`)
  2. `وصول شدہ`: `1,38,000` (`#15803D`, **NO `+` sign**)
  3. `بقایا`: `30,000` (`#B53B1A`)
- **Filter & Count Row (`Row`, LTR):**
  - Left: `All`, `لوڈز`, `وصول شدہ` filter pills.
  - Right: `"15/20 Records"` (`11px Bold`, `#525862`, `TextDirection.ltr`, `tabularFigures`).
- **Paginated Records List (`24px` white `clay` card, `1px` `#EAE6DC` dividers):**
  - Fetch/display **15 records per batch**.
  - **Row Layout (`Row`, LTR):**
    - Left: Vehicle/type-specific transparent icon (`34x34`) + Urdu title (`2 ڈمپر باجری`, `1 ٹریکٹر باجری`, `2 گھنٹے بلڈوزر`, `نقد وصولی`, `ایزی پیسہ ٹرانسفر`) + Urdu date/sub (`17 دسمبر، 10:15 صبح`).
      - **Icon mapping:** Dumper load -> Dumper SVG; Tractor load -> `PhosphorIconsDuotone.tractor` (`#8F5900`); Bulldozer -> Bulldozer SVG; Cash -> Cash note SVG; EasyPaisa -> `PhosphorIconsDuotone.deviceMobile` (`#15803D`).
    - Right: Amount ONLY (`28,000` in `#1F2329` for loads; `45,000` in `#15803D` for payments). **NO `روپے` word, NO `+` sign, NO right caret arrow.**
  - **Bottom Load-More Button:** `"5 More ↓"` (`TextDirection.ltr`, English + `arrowDown` icon) when more records remain; otherwise `"اس مہینے کے تمام ریکارڈز مکمل ہو گئے..."`.
- **Record Detail Bottom Sheet (on row tap):**
  - Shows icon, Urdu title (`2 ڈمپر باجری`), date/time, `"کل رقم"` box, `"کار / پروجیکٹ"` (`گلبرگ پلازہ`), `"گاڑی / ڈمپر نمبر"` (`LES-4821` in `JetBrains Mono`), `"ڈرائیور"` / `"وصول کنندہ"`, `"ریٹ اور مقدار"` / `"حوالہ / رسید"`, and `"بند کریں"` `#141A26` button.
- **Bottom Nav:** Standard 4-tab LTR bar.
