# Design Index (Google Stitch screens)

Naming: `NN_screen-name.png` in `screenshots/` and `NN_screen-name.html` in `html/`. Both use the same NN and name.

| NN | Screen name | What it does | Phase | Navigates to | Notes |
|----|-------------|--------------|-------|--------------|-------|
| 01 | login | Email/password login | 2 Shell and auth | 02_home | Supabase Auth; no public signup |
| 02 | home | Daily totals, cash balances, quick actions and latest entries | 3 Home | 03-05, 09, 15, 19, 20 | Main dashboard |
| 03 | dumper_book | Syed Ahmed dumper trips and totals | 12 Dumper and General books | 24 | Combined customer/dumper view |
| 04 | general_book | Owner/general account trips, services and records | 12 Dumper and General books | 17 | General vehicle ledger |
| 05 | customer_book | Customer search, outstanding balances and customer selection | 4 Customers | 06_customer_detail | Includes add customer action |
| 06 | customer_detail | Customer history, billed, paid and outstanding | 4 Customers | 07_customer_bill, 09_receive_payment | Haji Akbar is sample only |
| 07 | customer_bill | Customer PDF bill preview | 6 Payments and bills | 08_bill_complete | Date range and saved signature |
| 08 | bill_complete | Bill saved/ready confirmation | 6 Payments and bills | 07_customer_bill | Share, WhatsApp and PDF actions |
| 09 | receive_payment_step_1 | Select a customer and payment method | 6 Payments and bills | 10_receive_payment_step_2 | Three-step flow |
| 10 | receive_payment_step_2 | Enter payment amount and date | 6 Payments and bills | 11_receive_payment_step_3 | Custodian/routing shown in design |
| 11 | receive_payment_step_3 | Review and confirm payment | 6 Payments and bills | 12_payment_complete | Confirmation before save |
| 12 | payment_complete | Payment saved confirmation | 6 Payments and bills | 05_customer_book | Receipt actions |
| 13 | cash_handover | Transfer cash between Owner/Business and Syed Ahmed | 7 Cash custody | 14_cash_handover_complete | Internal transfer, not income |
| 14 | cash_handover_complete | Handover transfer confirmation | 7 Cash custody | 13_cash_handover | Receipt and print/share |
| 15 | services | Transport, loading, demolition and other service entry | 9 Services and projects | 23 | Project linkage optional |
| 16 | expenses | Labour, repairs, tyres, hired machinery and salary expenses | 8 Purchases, diesel, expenses | 13_cash_handover | Cash custodian optional |
| 17 | add_tractor_load | Step-by-step tractor load/delivery entry | 5 Deliveries | 02_home | Loads, item, quantity, customer, vehicle, rate |
| 18 | material_purchases | Immediate supplier material purchases | 8 Purchases, diesel, expenses | 21_diesel_bulk_purchase | No supplier payable |
| 19 | rate_list | Editable prefill rates for items, units and services | 5 Deliveries | 17_add_tractor_load | Never changes old stored rates |
| 20 | more_reports | Reports, backup, CSV and app access options | 14 Detailed reports / 15 Full CSV backup | 22_detailed_reports | Hub for report features |
| 21 | diesel_bulk_purchase | Bulk diesel litres, rate, total and saving | 8 Purchases, diesel, expenses | 18_material_purchases | No vehicle mileage tracking |
| 22 | detailed_reports | Monthly summary, account detail and cash reconciliation | 14 Detailed reports | 20_more_reports | Period/date filter |
| 23 | projects | Project/deal income and direct-cost overview | 9 Services and projects | 15_services | Profit/loss may be negative |
| 24 | add_dumper_trip | Dumper trip delivery, transport or hired work entry | 5 Deliveries | 03_dumper_book | Trip purpose must be explicit |
| 25 | yard_settings | Vehicles, drivers, brick marks, cash accounts and access | 13 Yard reference settings | 02_home | Cash-account and access controls remain pending |

## Global design notes
- Style: flat + claymorphism bento cards + selected neumorphic payment cards
- Base mobile viewport: 390 px
- Currency: `Rs. 1,45,000` style grouping
- Language: English labels with Roman-Urdu-friendly terms from the designs
- App name/logo text is placeholder; use `kAppName`
