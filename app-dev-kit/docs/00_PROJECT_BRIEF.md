# Project Brief

## What
An Urdu RTL Android app that replaces paper notebooks, customer registers and bill books for **صداقت میٹریل سپلائرز**, a family construction-material supply business in Quetta, Balochistan, Pakistan.

## Users
3 to 10 family members on Android phones, mostly non-technical, reading Urdu. Big buttons, big numbers, minimum typing, chips and steppers instead of keyboards.
- Syed Muhammed: business owner (father).
- Syed Ahmed: driver of the 10-wheeler dumper (uncle) and a cash custodian.
- Syed Ali: builder of the app, also a user.

## Core idea (from the designs)
The app is organised as **books (کھاتے)**:
- **Dumper Book (ڈمپر کھاتہ):** dumper trips, driver cash, dumper expenses, cash handover.
- **General Book (جنرل کھاتہ):** tractor and zarang loads, services, expenses, cash handover.
- **Customer Book (کسٹمر کھاتہ):** customer/site accounts, balances, history, receive payment, bills.
- Plus: material purchases, bulk diesel, expenses, rate list, projects & deals, reports, vehicles and brick marks settings.
Navigation: Home, Dumper, General, Customers, More (5-tab bottom bar).

## Platform
- Android only. Local APK builds with Android Studio on the owner's laptop.
- Backend: Supabase (Postgres, Auth, RLS). Supabase CLI and Supabase MCP are installed and logged in. Other CLIs on the laptop (Vercel, Render, MongoDB) are NOT used here.

## Out of scope
- Importing old paper registers (digital records start in 2027).
- Vehicle-wise diesel / mileage tracking.
- Supplier credit/payables (suppliers are paid immediately).
- Automatic reminders for all customers.

## Language
Urdu only, RTL. Numbers are written with Latin digits (0-9) in Indian digit grouping (e.g. 1,42,000), exactly as in the designs. See `docs/03_LOCALIZATION_URDU_RTL.md`.
