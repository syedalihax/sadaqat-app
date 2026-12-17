# Design Index

Global visual and content standards: `design/BRAND_KIT.md`.

The original 25-screen kit is in `design/html/NN_name.html` (structure, text, Tailwind tokens, JS behavior) and `design/screenshots/NN_name.png` (final look). Details per screen: `docs/04_SCREEN_SPECS.md`. The latest Home dashboard reference is `design/html/02_home_claymorphism_bento.html` and supersedes the older `02_home.html`. The latest Dumper Book reference is `design/html/03_dumper_book_claymorphism_bento.html` and supersedes the older `03_dumper_book.html`. Global brand and content rules are in `design/BRAND_KIT.md`. Icons: `design/ICON_MAP.md`. Extra asset: `design/assets/syed_ahmed_signature.jpg` (signature on the bill).

The HTML loads Tailwind, Google Fonts and Phosphor icons from CDNs: that is only for the preview. In Flutter, bundle fonts and use `phosphor_flutter`.
All names, balances and dates in these files are SAMPLE data.

| NN | File name | Screen (Urdu) | Build phase | Type | Navigates to |
|----|-----------|---------------|-------------|------|--------------|
| 01 | 01_login | لاگ ان (ای میل + گوگل) | 2 | — | 02 Home |
| 02 | 02_home | ہوم ڈیش بورڈ | 4 | tab | 03, 04, 05, 21, 18, 16, 19 |
| 03 | 03_dumper_book | ڈمپر کھاتہ | 4 | tab | 23, 16, 13 |
| 04 | 04_general_book | جنرل کھاتہ | 4 | tab | 17, 13, 15, 16 |
| 05 | 05_customer_book | کسٹمر کھاتہ (فہرست) | 6 | tab | 06, 09 |
| 06 | 06_customer_detail | کسٹمر تفصیل اور کھاتہ تاریخ | 6 | pushed | 09, 07 |
| 07 | 07_customer_bill | ڈیجیٹل بل | 6 | pushed | 08 |
| 08 | 08_bill_complete | بل مکمل | 6 | pushed | 06, 07 |
| 09 | 09_receive_payment_1_customer | رقم وصولی: کسٹمر منتخب کریں | 6 | pushed | 10 |
| 10 | 10_receive_payment_2_amount | رقم وصولی: رقم درج کریں | 6 | pushed | 11 |
| 11 | 11_receive_payment_3_confirm | رقم وصولی: تصدیق | 6 | pushed | 12 |
| 12 | 12_payment_complete | رقم وصول ہو گئی (رسید) | 6 | pushed | 06, 09 |
| 13 | 13_cash_handover | کیش ہینڈ اوور | 7 | pushed | 14 |
| 14 | 14_cash_handover_complete | ہینڈ اوور رسید | 7 | pushed | 04, 13 |
| 15 | 15_services | خدمات | 5 | pushed | 04 |
| 16 | 16_expenses | اخراجات | 8 | pushed | 03/04 |
| 17 | 17_add_tractor_zarang_load | نیا لوڈ (ٹریکٹر / زرنگ) | 5 | pushed | 04 |
| 18 | 18_material_purchases | میٹریل خریداری | 8 | pushed | 02 |
| 19 | 19_rate_list | ریٹ لسٹ | 9 | pushed | 02/20 |
| 20 | 20_more_reports | مزید اور رپورٹس | 9 | tab | 19, 25, 22, login |
| 21 | 21_diesel_bulk_purchase | تھوک ڈیزل خریداری | 8 | pushed | 02 |
| 22 | 22_detailed_reports | تفصیلی رپورٹس | 9 | pushed | 20 |
| 23 | 23_add_dumper_trip | نیا ڈمپر چکر | 5 | pushed | 03 |
| 24 | 24_projects_deals | پروجیکٹس اور ڈیلز | 9 | pushed | 20 (entry point not drawn) |
| 25 | 25_yard_settings | گاڑیاں اور بھٹہ مارکے (سیٹنگز) | 9 | pushed | 20 |

Phase numbers refer to `docs/05_BUILD_PLAN.md`. Type: tab = bottom-nav tab, pushed = flow screen without bottom nav.

## Global design notes
- Follow `design/BRAND_KIT.md` for current palette, typography, bilingual system labels, pure-Urdu ledger rows, and spacing.
- Older screen files may use superseded tokens; use the owner's latest screen-specific design where provided.
