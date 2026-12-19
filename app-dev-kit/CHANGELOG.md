# Changelog
## 0.2.2+5 (testing)
- Added edit-customer loading, not-found, and retry states; added progress and failure feedback while generating and sharing customer bill PDFs.
- Replaced the old RTL/global theme rules with the approved Stitch design system: strict app-shell LTR, exact palette, clay decorations, Google fonts, and seed-free theme.
- Added Android Back handling so pushed routes and non-home screens navigate back inside the app instead of exiting; the Home route remains open.
- Added a native Android back-press callback so the app cannot exit through the system Back gesture and routes inside the app instead.
- Added the configured Google Web OAuth Client ID and prepared live Google sign-in testing on Android.
- Fixed Google sign-in initialization retries and added a clear setup-state message while Google OAuth and the Supabase provider remain unconfigured.
- Fixed release authentication configuration by rebuilding with `env.json`; login and password-reset now receive real Supabase configuration and show backend error details.
- Added approved-member verification after email and Google sign-in so unapproved accounts are signed out.
- Updated the login screen to the owner's latest navy-and-amber reference.
- Redesigned the login screen to match the supplied bilingual reference and routed password-reset email links back into the app.
- Redesigned the Urdu RTL login screen to match the approved clay-style reference.
- Added native Google Sign-In with Supabase ID-token exchange; it uses `GOOGLE_WEB_CLIENT_ID` from `env.json`.
- Reworked Home to match the approved dashboard: removed the owner-cash/outstanding cards and added books, operations, vehicle counts, and recent entries.
- Rebuilt Home to match the owner's latest Stitch reference with a navy cash card, illustrated book/action tiles, expandable live recent entries, and a four-item bilingual bottom navigation.
- Redesigned Dumper Book to match the latest Stitch reference with live driver cash, today's load/spend totals, illustrated actions, and Urdu-first live records.
- Redesigned General Book to match the latest Stitch reference with a deep emerald summary card, Urdu actions, live daily work totals, and Urdu-first records.
- Redesigned Customers to match the latest Stitch reference with the navy header, search/filter controls, active customer list, Urdu labels, and new-customer action.
- Promoted the V2 Flutter app to the repository root, removed the retired V1 tree and duplicate design-kit copy, and organized the brand kit and current Home reference under `design/`.

## 0.2.1+4 (testing)
- Added a source-level gap report for the new approved Urdu RTL kit and the existing V2 app.
- Moved pushed screens outside the five-tab shell so flow pages no longer render the bottom navigation.
- Fixed the Home quick action that pointed to the unregistered `/ledger` route.
- Added Urdu-only ARB localization scaffolding; localized login, tab labels, More, and logout prompt, and wired Supabase password-reset email.
- Localized key Home dashboard labels and applied shared Urdu money formatting to Home, customer balances/history, cash handover, and business books.
- Localized common Dumper and General Book controls and date displays.
- Added Urdu money/date/time formatter tests; `flutter analyze`, all 12 tests, and the debug APK build pass.
- Built APK `0.2.1+4` with the existing test signing certificate and deployed it to the public Vercel download page; the live APK checksum matches the local release build.

## 0.2.0+3 (testing)

- Completed Phase 16 date-filtered operations history for purchases, diesel, and expenses, with custodian and vehicle details.
- Completed Phase 17 service entry and register with confirmed service categories, customer/vehicle/project links, manual totals, dates, and notes.
- Completed Phase 18 project tracking. Linked deliveries, services, and direct expenses feed database-calculated project summaries; recorded net is clearly distinguished from cash profit.
- Completed Phase 19 paired cash handover history and data-backed shareable receipts, explicitly classified as internal transfers.
- Completed Phase 20 payment receipts with saved payment details, actual cash custodian for cash receipts, current customer balance labeling, and share action.
- Added the project tracking database migration and included delivery project links in CSV backups.
- Advanced the Android app version to 0.2.0+3 for the next testing release.
- Built and verified the signed APK, package/version, and INTERNET permission; deployed it through Vercel. The production download matches the local APK checksum.
- Applied the new approved Urdu RTL kit to the V2 app: replaced superseded design/docs, preserved the existing Flutter source and release history, and retained prior V2 decisions for reconciliation.

## 0.2.0+2 (testing)

- Completed Phase 12 Dumper and General books with date filters, customer/service records, and custodian-specific cash activity.
- Completed Phase 13 yard settings for vehicle activation and normalized custom brick marks; cash-account and user-access settings remain unchanged.
- Completed Phase 14 detailed reports with a security-invoker database RPC, vehicle/operation breakdowns, and separate billed, paid, and current-cash figures.
- Completed Phase 15 paginated CSV backup for all 18 app-owned tables, including inactive and soft-deleted records.
- Added the Android INTERNET permission required by Supabase and advanced the app version to 0.2.0+2.
- Built and verified the release APK, then published it to the existing V2 download page. The production download checksum matches the local APK.

## 0.1.0+1 (previous testing build)

- Organized the V2 design kit and numbered all 25 screenshots and HTML files.
- Initialized the Flutter Android project and added the approved dependencies.
- Completed Phase 0 setup checks: Flutter analyze passes, widget test passes, and debug APK builds.
- Completed Phase 1 design system with shared clay colors, theme, card/button/widgets and a debug-only design gallery.
- Completed Phase 2 shell and auth: Supabase email/password login, session redirects, bottom navigation routes, and confirmed logout.
- Completed Phase 3 home dashboard: real database summary RPC, two cash account balances, today's entries, quick actions, loading/error/empty states, and refresh.
- Completed Phase 4 customers: add/edit customer, searchable/debt/settled list, account history, soft archive with restore, and Decimal-safe balances.
- Completed Phase 5 deliveries: reference-data seed, step-style delivery entry, active delivery book, soft-delete, and editable rate list.
- Completed Phase 6 payments and bills: allocation RPC payment entry, completion screen, date-range customer PDF generation, and share action.
- Completed Phase 7 cash custody: exactly two accounts, atomic owner-to-driver transfer RPC, balances, and handover UI.
- Completed Phase 8 operations: purchase, diesel, and expense tables with atomic cash-ledger RPCs and entry UI.
- Completed Phase 9 services and projects: service/project tables, RLS, and entry UI.
- Completed Phase 10 reports and backup: date-range delivery report RPC view and CSV share screen.
- Completed Phase 11 polish and release: zero-issue analyze, seven tests passing, and 54.9 MB release APK build.
- Fixed report JSON field mapping, clamped date pickers to the 2027 data start, added item/unit rate prefill and customer pickup, and linked cash payments atomically to the selected custodian.
- Moved the V1 download-page design into `v2/download-site` and published the V2 testing APK at the existing Vercel download URL.
- Executed the approved four-document Stitch reset: strict LTR app shell, exact palette/typography/decorations, and rebuilt repository instruction files.
- Recreated the Login screen again from the exact provided Stitch HTML/screenshot: 56px brand mark, 48px fields/buttons, 24px clay card, warm paper spacing, and strict LTR layout.
- Recreated Home from the supplied Stitch reference: fixed Syed Ali header, 3-column Books, taller 2x2 operations grid, navy hero, and live divided entries.
- Recreated Dumper and General Book headers against the approved reference: left back button, centered bilingual title, and right notification bell.
- Rebuilt Customer Book, Customer Detail, and dedicated Khata History/record detail with the new Stitch customer specifications.
- Urduized live product/service names and improved Customer balance spacing plus header back-arrow visibility.
- Made header back and notification icons explicitly white with stronger circular contrast on Customer, Dumper, and General Book pages.
- Added one reusable StitchHeader component and adopted it across Home, Dumper, General, Customer, Detail, and Khata headers.
