# Existing V2 App: Gap Report

Audit date: 2026-12-15
Scope: compare the current Flutter app and checked-in Supabase migrations with the active 25-screen Urdu RTL kit. This is a source review, not a visual device review or a live-database security audit.

## Summary

The existing V2 is a functional, data-backed foundation, but it is **not yet aligned with the newly approved kit**. The highest-impact gaps are:

1. **Flow navigation (fixed during this audit):** the prior router nested every authenticated route in the five-tab `ShellRoute`. Only the five approved tab pages now use that shell; pushed forms, receipts, settings, and reports are standalone routes without the tab bar.
2. **UI language/design:** many visible labels are still English or Roman Urdu, and screens use Material icons/default components instead of the approved Urdu-only, Phosphor, clay/Bento design. Urdu ARB scaffolding covers login, navigation, More, and key Home labels; shared Urdu money/date/time formatting is implemented, but most feature screens remain untranslated.
3. **Auth and access:** login has email/password only; Google sign-in, forgot-password, profile allowlist/role loading, and role-based route/access restrictions are absent.
4. **Incomplete flows:** payment collection is one combined form rather than three steps; bill creation exports a PDF without saving a bill record or showing the approved bill/receipt screens; there is no distinct Dumper Trip entry screen.
5. **Foundation/security checks:** no ARB localization catalogue or configured Urdu delegates, required bundled fonts/assets, or Phosphor package; checked-in RLS policies allow all authenticated users rather than only approved members. Live Supabase policies were not queried in this audit.

## Per-screen status

“Data-backed” means the current screen/repository reads or writes real Supabase records; it does not mean the page matches the approved design.

| Screen | Current implementation / route | Data and concrete gaps |
|---|---|---|
| 01 Login | Exists at `/login`. | Supabase email/password and password-reset email are supported; no Google button or approved-profile check/error. Visual style differs from screenshot. |
| 02 Home | Exists at `/home`. | Reads database dashboard and entries. Key labels and amounts are localized/formatted; layout includes an outstanding card not in the approved design and omits the design’s hide toggle, exact book/quick-action tiles, and vehicle counts. |
| 03 Dumper Book | Exists at `/dumper`. | Shared book screen reads records and date ranges. Urdu titles, common controls, dates, and currency are localized; record descriptions remain partly English. No hide-amount toggle or design-specific dumper actions. “New delivery” uses the generic delivery form, not a dumper-trip flow. |
| 04 General Book | Exists at `/general`. | Shared book screen reads records and date ranges. Urdu titles, common controls, dates, and currency are localized; record descriptions remain partly English. No hide-amount toggle and the actions/layout do not match the design. |
| 05 Customer Book | Exists at `/customers`. | Search, debt/settled filters, customer records and archive are present. English/Roman Urdu; no payment button, active/completed-project filter/grouping, or approved card treatment. |
| 06 Customer Detail | Exists at `/customers/:id`. | Reads database balance and ledger; payment and bill actions exist. Urdu money formatting is applied, but labels remain English; missing period/date-range and entry-type filters, phone action, hide toggle, and designed monthly grouping. |
| 07 Customer Bill | Exists at `/bills/:id`. | Reads deliveries/payments and shares a generated PDF. It does not show the approved bill preview, old-balance toggle, bill number/snapshot record, bill totals/signature image, or save-as-image action; labels/content are English. |
| 08 Bill Complete | **No dedicated route/page.** | The PDF share action returns without a saved bill record or completion receipt. |
| 09 Select Customer | Only embedded in `/payments/new`. | Customer dropdown exists, but no dedicated step, search/recent payment list, outstanding values, radio-selection design, or Urdu empty state. |
| 10 Enter Amount | Only embedded in `/payments/new`. | Amount/date fields exist. No separate next-step screen, fill-outstanding chip, note expander, or approved large amount treatment. |
| 11 Confirm Payment | Only embedded in `/payments/new`. | Method and cash-account controls exist, but there is no confirmation/review step, receiver chips, remaining-balance preview, or three-step indicator. |
| 12 Payment Complete | Exists at `/payments/complete/:id`. | Fetches saved receipt/current balance and shares text. English/`Rs.`; receipt number/format and layout are not the approved Urdu receipt design. |
| 13 Cash Handover | Exists at `/cash`. | Uses a database transfer operation. Amounts use Urdu currency formatting; labels remain English. Lacks fixed direction tiles, before/after preview, amount chips, date selection, and Urdu layout. |
| 14 Handover Complete | Exists at `/cash/complete/:id`. | Fetches and shares transfer data. English/`Rs.`; lacks designed receipt code, before/after balances, and return/new-transfer actions. |
| 15 Services | Exists inside `/services` (combined with Projects). | Saves real service records. English labels; service options do not match the four designed categories, and the form lacks hours/rate, editable total controls, labour/rental cost, cash/credit selection, and designed customer chips. |
| 16 Expenses | Exists as a tab in `/operations`. | Saves real expenses via RPC. English labels; category/date/note/paid-by experience differs from design. No quick amount chips or visible post-payment cash balance; the UI groups purchases and diesel with expenses. |
| 17 Tractor/Zarang Load | Generic form at `/deliveries/new`. | Saves deliveries and prefills rates. It is not the material/vehicle-step design and uses generic English dropdowns; total editing, note, sale-type/customer chips, size choices, and rate-pill presentation are missing. |
| 18 Material Purchase | Exists as a tab in `/operations`. | Saves purchases. Generic English supplier/material/quantity fields; no material/quality/mark/vehicle selectors, date design, paid-by non-cash option, or balance-after tile. |
| 19 Rate List | Exists at `/deliveries/rates`. | Reads/updates rates. English labels; no search/category filters/grouped design, and owner-only authorization is not enforced in the visible route/UI. |
| 20 More & Reports | Exists at `/more`. | Links to several functions, but is a generic English button list. Missing designed cash summary, Urdu report/backup tiles, close-day action, Projects entry, and design styling. |
| 21 Bulk Diesel | Exists as a tab in `/operations`. | Saves basic diesel records. No tank/last-purchase summary, pump choices, reference-price savings, litre chips/stepper, or operation-specific date/paid-by layout. |
| 22 Detailed Reports | Exists at `/reports`. | Reads database report RPC and shares CSV; correctly separates billed, paid, and current cash in copy. English labels/layout; period chips and book-specific cards do not match the design. |
| 23 Add Dumper Trip | **No distinct screen or route.** | The shared `/deliveries/new` form is used instead. It does not provide dumper load types, trip count, dumper rate selection, or the designed dumper cash-sale behavior. |
| 24 Projects & Deals | Project form/list exists in `/services`; detail at `/projects/:id`. | Existing project summary/detail reads linked records. No dedicated More entry/approved summary page or active/completed filters. Keep figures labelled recorded net, not cash profit. |
| 25 Yard Settings | Exists at `/yard-settings`. | Vehicle/brick-mark reads and updates are data-backed. English labels; no designed account/access section or visible owner guard. Access controls remain subject to the new allowlist/role requirements. |

## Cross-cutting findings

### Critical / high

- **Pushed pages inherit tabs (fixed):** `lib/app/router.dart` now keeps only Home, Dumper, General, Customers, and More in the shell; customer forms/details, payments, bills, handovers, operations, services/projects, reports, settings, and backup are standalone routes. The home quick action formerly targeting the unregistered `/ledger` now goes to General.
- **Allowlist and roles:** current `AuthRepository` checks only Supabase session state. No `profiles`/`is_member()` implementation is present in the checked-in V2 migrations found by the audit. Policies in the home migration use `TO authenticated USING (true)`/`WITH CHECK (true)` for several tables. This is not the approved-member allowlist. Verify live policies before any permission migration; do not broaden them.
- **Google login and access checks:** password reset is implemented, but Google sign-in and approved-profile/role enforcement are absent.
- **No dedicated bill persistence:** current bill action builds and shares a PDF from live rows; it does not create an HB-numbered immutable bill snapshot or completion record.
- **Money typing:** database uses `numeric`, and some code uses `Decimal`, but operations inputs and RPC arguments also use Dart `num`/`num.tryParse`, contrary to the Decimal-only money rule.

### High

- `lib/l10n/app_ur.arb`, generated localization setup, and Urdu delegates are now in place. Login, bottom navigation, More, logout prompt, key Home labels, and common business-book controls use localized Urdu; most other feature labels remain hard-coded English/Roman Urdu.
- Shared Urdu currency/date/time formatters are tested and used on Home, customer list/detail, cash handover, and business books. `Rs.` remains in other feature screens and receipts.
- `pubspec.yaml` does not declare `phosphor_flutter`, `google_sign_in`, or `flutter_localizations`; required Noto Sans Arabic/Plus Jakarta Sans font assets and Google SVG are absent from the app assets.
- `AppShell` uses Material `NavigationBar` with English labels. Bottom navigation should exist only on the five approved tab screens.
- No debug design gallery or shared implementations for the full approved component set (hero hide toggle, flow top bar, amount chips, payment tiles, receipt/bill layouts, etc.).
- Screen contents and entry points do not consistently follow the newly numbered designs: 23 is Dumper Trip and 24 is Projects & Deals.
- Several service/purchase/expense flows are combined into generic tabs instead of the screen-specific flows. Data saves exist but design-required inputs and feedback are incomplete.

### Verification / environment

- Latest verification from the Flutter app root: `flutter analyze` passed, all 12 tests passed, and APK `0.2.1+4` built successfully. The public Vercel download was fetched and its SHA-256 matched the local APK; no Android device/emulator is connected for visual installation testing.
- Flutter reports Windows, Chrome, and Edge devices only; no Android device/emulator is connected. Android command-line tools are missing and Android licenses are not confirmed, so device visual comparison/release verification was not performed.
- Supabase migrations are present locally, but this pass did not connect to/query the live project. RLS notes above refer only to checked-in migration SQL.
- The worktree already contained extensive user/uncommitted changes before this audit. A broad safety snapshot commit was intentionally not made to avoid committing unrelated existing work. No applied migrations or live data were changed.

## Recommended implementation order

1. Finish Urdu ARB localization and shared money formatting across remaining feature screens; add bundled fonts and reusable design tokens/components.
2. Add approved-member profile/role enforcement and Google/reset auth, with additive migrations only after live schema/data are checked.
3. Build the three-step payment flow, bill record/preview/completion, and dedicated dumper-trip flow.
4. Align each remaining screen to its HTML/screenshot, then verify at 360/390/412 px and font scale 1.3 when an Android device is available.
