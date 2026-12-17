# Bilingual UI and Urdu / RTL Localization Guide

## Setup
- `MaterialApp.router(locale: Locale('ur'), supportedLocales: [Locale('ur')], localizationsDelegates: [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate, AppLocalizations.delegate])`.
- Whole app is RTL (`Directionality` follows the `ur` locale). Use `EdgeInsetsDirectional`, `AlignmentDirectional`, `start/end` instead of left/right everywhere.
- Follow `design/BRAND_KIT.md`: pair English system labels with Urdu, while customer names, material descriptions, and ledger-entry rows remain Urdu-only. Keep reusable Urdu strings in `lib/l10n/app_ur.arb` (use `flutter gen-l10n`) and preserve hard-coded English only where the approved bilingual screen explicitly calls for it.
- Keyboard: Urdu/English keyboard is the user's choice; text fields use `textDirection: TextDirection.rtl` except email, phone, numbers (LTR).

## Numbers, money, dates (as in the designs)
- Digits are Latin (0-9), never Arabic-Indic.
- Indian grouping: `NumberFormat.decimalPattern('en_IN')` -> 1,42,000 and 2,66,000. Follow each screen's currency style. Dense ledger rows omit currency words and put the direction before the amount (`↑ 28,000`, `+15,000`, `-12,000`, `⇄ 30,000`).
- Date: `ہفتہ، 12 دسمبر 2026` (weekday، day month year). Short: `12 دسمبر`. Time: `11:40 صبح` / `01:10 دوپہر` (صبح before 12:00, دوپہر 12:00-15:59, شام 16:00-18:59, رات after).
- Urdu months: جنوری، فروری، مارچ، اپریل، مئی، جون، جولائی، اگست، ستمبر، اکتوبر، نومبر، دسمبر. Weekdays (Mon..Sun): پیر، منگل، بدھ، جمعرات، جمعہ، ہفتہ، اتوار.
- Date inputs in forms show `12/12/2026` (dd/MM/yyyy).
- The "today" date in designs (12 Dec 2026) is only a sample. Always use the device date.

## RTL details
- Back button in top bars is `caret-right` (arrow points right = back in RTL). "Forward/next" arrows are `arrow-left`. Keep exactly as in the HTML; do NOT flip with `matchTextDirection`.
- Home bottom nav follows the approved LTR visual order: Home, Handover, Payment, More, each with its Urdu label. Other book screens are reached from Home tiles.
- Horizontal scrollers and chip rows start from the right.
- Ledger-entry text is Urdu-only, with no timestamps or middle-dot separators. Other mixed text must render correctly; check customer names, Latin brick marks, and numeric rates visually.
- Avatars show two initials from the Urdu name (e.g. "ح ا" for حاجی اکبر).

## Text catalogue
Use the strings from the 25 HTML files as the source. Group keys by screen (`login_title`, `home_cash_today`, ...). Reuse keys for repeated labels (سب، تاریخ، محفوظ کریں، نوٹ).
