# Decisions Log

Agents append here: `- YYYY-MM-DD: decision / assumption / conflict (reason)`.

## Progress
- [ ] R0-R1 Audit and gap report (existing app)
- [ ] Phase 0 Setup
- [ ] Phase 1 Foundation (Urdu RTL, theme, shell)
- [ ] Phase 2 Auth (email + Google)
- [ ] Phase 3 Database baseline
- [ ] Phase 4 Home and books
- [ ] Phase 5 Sales entries
- [ ] Phase 6 Customers, payments, bills
- [ ] Phase 7 Cash custody
- [ ] Phase 8 Purchases, diesel, expenses
- [ ] Phase 9 Rates, projects, settings, reports
- [ ] Phase 10 Polish and release

## Existing V2 implementation status
The following work was completed before the new kit was applied. These checkmarks describe the existing V2 implementation, not verification against the new design kit:
- [x] V2 Phases 0-11: setup, design foundation, auth, home, customers, deliveries, payments/bills, cash custody, operations, services/projects, reports/backup, and release polish.
- [x] V2 Phases 12-15: Dumper/General books, yard reference settings, detailed reports, and full CSV backup.
- [x] V2 Phases 16-20: operations history, services register, project tracking, cash handover history/receipts, and payment receipts.
- Existing V2 release: `0.2.0+3`; signed APK and download checksum were previously verified. No Android device was attached for physical installation testing.
- The Phase 18 project-tracking migration was previously applied to the linked Supabase project when the relevant business tables were empty. Do not reapply or edit that applied migration; add a new migration for future schema changes.

## Decisions and assumptions (pre-filled by the kit author)
- Stack: Flutter (Android), Supabase direct, Riverpod, go_router, Decimal, Phosphor icons, Urdu RTL.
- Receiver سید احمد -> driver cash account; سید محمد and سید علی -> owner cash account (assumption).
- General Book cash sales -> owner cash account (assumption).
- Syed Muhammed and Syed Ali have owner-level access; Syed Ahmed is driver-level (assumption from screen 25).
- Entry point for Projects & Deals (24) not drawn: add a row in More (screen 20) styled like the others.
- Report "income" shows billed totals until the owner defines it.
- Tank stock litres (screen 21): see business rules PENDING.

## Existing implementation conflicts to reconcile
- The new kit's screen numbering is authoritative: screen 23 is Add Dumper Trip and screen 24 is Projects & Deals. The previous V2 design set used the reverse numbering; it has been replaced. Recheck routes and UI against the new HTML/screenshots rather than relying on old screen numbers.
- The current V2 implementation previously removed `phosphor_flutter` due a reported incompatibility with its Flutter 3.50 SDK and used Material icon placeholders. The new kit requires Phosphor icons; verify current compatibility before changing the dependency or replacing icons.
- The current V2 login is email/password only; Google sign-in from the new kit remains to be implemented and configured.
- The existing V2 UI still contains English/Roman Urdu labels in places, while the new kit requires Urdu-only RTL. The new kit's R0-R1 audit and subsequent conformance work remain pending; do not treat the older V2 completion marks as proof of this requirement.
- The previous V2 implementation left role/access controls pending. The new kit's access rules and assumptions now take precedence; review them against the current RLS before changing permissions.
- Project summaries in the existing V2 implementation use linked deliveries and services as recorded/billed income minus linked expenses. Label this as recorded net, not cash profit, and do not include the unused `project_costs` table to avoid double counting.

## Audit
- 2026-12-16: Updated login screen to the owner's newest navy-and-amber design reference.
- 2026-12-16: Followed the owner's newest bilingual login screenshot over the older Urdu-only screen-01 kit and routed Supabase password recovery to an in-app password update page.
- 2026-12-15: Completed the source-level R1 gap audit in `docs/GAP_REPORT.md`. The existing worktree was already dirty with substantial changes; no broad safety snapshot commit was made to avoid committing unrelated work. The live Supabase schema/policies were not queried, and no database changes were made.
- 2026-12-15: Kept only the five approved tabs inside the app shell; pushed flow screens now render without bottom navigation. Replaced the home quick action's broken `/ledger` target with the General Book route.
- 2026-12-15: Started the new Urdu localization foundation with generated Urdu-only ARB resources and Material delegates. Login, bottom navigation, More, and logout prompt now use Urdu strings; remaining screens still require localization.
- 2026-12-15: Finished the Home screen's key Urdu labels and money/date formatting; applied shared Urdu currency formatting to customer balances/history, cash handover, and business books. Added formatter coverage for Indian grouping, negative/fractional values, Urdu dates, and time-period boundaries. Analyze, tests, and the debug APK build pass.
- 2026-12-15: Localized common Dumper/General Book controls, statuses, and dates; remaining record descriptions and other feature labels still require Urdu localization.
- 2026-12-15: Prepared test release `0.2.1+4`, retaining the existing APK signing certificate for in-place upgrades. Deployed the release to the public Vercel download page and verified the downloaded APK checksum matches the local build.
- 2026-12-17: Published test release `0.2.2+5` to the public Vercel download page and verified the anonymous APK download checksum against the local release build. The local `env.json` has no `GOOGLE_WEB_CLIENT_ID`, so Google sign-in reports that it is not configured.
- 2026-12-18: Redesigned the General Book and Customers screens against their latest Stitch references; kept live repository data and actions intact.
- 2026-12-18: Fixed auth diagnostics and added approved-profile enforcement after email/Google sign-in. Verified the live project has 3 auth users and 3 profiles (1 owner, 2 staff); Google provider remains disabled until the owner supplies Google OAuth setup.
- 2026-12-18: Added Google sign-in initialization retry recovery and clearer missing-OAuth setup messaging. Live Supabase reports Google disabled and env.json has no Google Web Client ID. Android package: com.sadaqat.sadaqat_app; debug/release SHA-1: 24:64:98:5F:B5:B2:06:4B:53:41:29:AE:ED:DD:38:58:4F:5B:91:FF.
- 2026-12-18: Replaced the old global RTL and Material seed theme with the approved Stitch reset: strict app-shell LTR, exact palette, clay decorations, Google fonts, and shared repository instructions.
- 2026-12-18: Android system Back is intercepted by Flutter PopScope and MainActivity; inner routes return in-app and Home remains open.
- 2026-12-18: Recreated Login from the provided Stitch HTML and screenshot with exact 56px brand mark, 48px inputs/buttons, 24px clay card, warm paper spacing, and strict LTR layout.
- 2026-12-18: Recreated Home from the supplied Stitch HTML and screenshot: fixed Syed Ali header, 3-column Books, 2x2 taller Operations grid, navy hero card, and divided today's entries.
- 2026-12-18: Recreated Dumper/General Book header structures with left back, centered bilingual title, and right notification bell.
- 2026-12-18: Rebuilt Customer Book, Customer Detail, and Khata History against the supplied customer references; entry records now carry occurredAt for month/filter/history use.
- 2026-12-18: Urduized live items to ریت، بجری، اینٹ، پرانا، کچرا; added new migration for fresh databases.
- 2026-12-18: Increased header back-arrow visibility and separated Customer balance/status from the eye toggle.

## Needs owner confirmation (agents add items here)
