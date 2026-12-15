# Decisions Log

Agents append here. Format: `- YYYY-MM-DD: decision / assumption / conflict (reason)`.

## Progress
- [x] Phase 0 Setup
- [x] Phase 1 Design system
- [x] Phase 2 Shell and auth
- [x] Phase 3 Home
- [x] Phase 4 Customers
- [x] Phase 5 Deliveries
- [x] Phase 6 Payments and bills
- [x] Phase 7 Cash custody
- [x] Phase 8 Purchases, diesel, expenses
- [x] Phase 9 Services and projects
- [x] Phase 10 Reports and backup
- [x] Phase 11 Polish and release
- [x] Phase 12 Dumper and General books
- [x] Phase 13 Yard reference settings
- [x] Phase 14 Detailed reports
- [x] Phase 15 Full CSV backup

## Decisions and assumptions
- Stack: Flutter (Android), Supabase direct, Riverpod, go_router, Decimal.
- 2026-12-15: Initialized V2 under `v2/app-dev-kit` and renamed 25 screenshot/HTML pairs with matching numbered names.
- 2026-12-15: Phase 0 setup completed. Flutter SDK was located at `C:\src\flutter`; the linked Supabase project is `wvjywzzywmvwlwtikqrs`.
- 2026-12-15: Phase 2 QA auth user created in the linked project. `phosphor_flutter` was removed because it is incompatible with the installed Flutter 3.50 SDK; Material icon placeholders are used consistently until a compatible icon package or assets are chosen.
- 2026-12-15: Phase 11 uses a separate atomic payment-and-cash RPC so cash receipts post to exactly one selected custodian while non-cash payments leave cash balances unchanged.
- 2026-12-15: Business dates begin in 2027; date selection defaults and bounds clamp to that start date when the device clock is earlier.
- 2026-12-15: Stages 12–15 complete the remaining book, settings, reporting, and backup designs. Keep account totals database-calculated, and keep billed, paid, and cash-custody figures separate.
- 2026-12-15: Defer the full dumper trip-purpose workflow because transport/service/hired-work entries do not yet have confirmed payment, cash-custody, or customer-balance behavior.
- 2026-12-15: Yard settings will manage vehicles and brick marks only. Keep the two confirmed cash accounts fixed and do not implement user-role/access controls until permissions are confirmed.
- 2026-12-15: Published V2 testing APK 0.2.0+2 after verifying its signature, package ID, version, INTERNET permission, and production checksum. No Android device was attached to ADB, so physical installation testing remains pending.

## Needs owner confirmation (PENDING items hit during development)
