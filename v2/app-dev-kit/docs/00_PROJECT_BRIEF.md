# Project Brief

## What
An Android app that replaces paper notebooks, customer registers and bill books for a family construction-material supply business in Quetta, Balochistan, Pakistan.

## Who uses it
3 to 10 family members on Android phones, mostly non-technical. Large readable buttons and numbers, minimum typing, fast common actions. Owner/builder: Syed Ali. Owner of business: Syed Muhammed. Driver and cash custodian: Syed Ahmed.

## Problem
One customer's account takes 10-15 minutes today because the same data is written in several books. Goal: enter each real-world event once; customer balance, bill and reports appear in seconds.

## Platform
- Android only. Local APK builds with Android Studio on the owner's laptop.
- Backend: Supabase (Postgres, Auth, RLS). Supabase CLI and Supabase MCP are installed and logged in on the laptop.
- Other CLIs (Vercel, Render, MongoDB) exist on the laptop but are NOT used by this project.

## Out of scope (do not build)
- Importing old paper registers (digital records start in 2027).
- Vehicle-wise diesel / mileage tracking.
- Stock/inventory tracking of sand and gravel.
- Supplier credit / payables (suppliers are paid immediately).
- Automatic reminders for all customers.

## Language of the app UI
English labels with Roman-Urdu-friendly terms where the design uses them (e.g. Ret, Int, Bajri, Khata). Follow the design text exactly.

## Design
30 Google Stitch screens are provided in `design/`. See `design/DESIGN_INDEX.md`.
