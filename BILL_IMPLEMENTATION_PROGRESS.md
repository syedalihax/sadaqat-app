# Bill Implementation Progress

## Status

- Focus: Customer Bill and Bill Complete screens only
- Stitch project: `Digital Bahi Khata App`
- Stitch screens: `Customer Bill — Claymorphism & Bento`, `Bill Complete — Claymorphism & Bento`
- Source spec: `app-dev-kit/docs/04_SCREEN_SPECS.md`, sections 07 and 08

## Completed

- Identified the approved Stitch project and both bill screens.
- Reviewed the current Flutter implementation of `CustomerBillScreen`.
- Reviewed the current Flutter implementation of `BillCompleteScreen`.
- Confirmed that the current bill PDF originally loaded all delivery and payment rows without a per-bill 15-record limit.
- Added the bill PDF boundary to show at most 15 delivery rows and explicitly mark continuation records.
- Added the Stitch-aligned Customer Bill preview with period controls, old-balance switch, bill sheet, and share action.
- Reviewed the Bill Complete implementation; it already uses the Stitch success card and summary structure.

## In Progress

- [x] Build a Stitch-aligned bill preview with customer, period, bill number, and record table.
- [x] Limit each bill to at most 15 delivery rows.
- [ ] Preserve all totals and remaining balance calculations while paginating continuation bills.
- [x] Add the old-balance option and period presets to Customer Bill.
- [x] Improve Bill Complete with the Stitch success card and summary.
- [ ] Update bill sharing to use the image/PDF format approved in the design.

## Rules

- App shell remains left-to-right; Urdu text uses RTL individually.
- Money calculations must use `Decimal`, never `double`.
- One bill contains at most 15 printed record lines.
- A 16th record must move to a continuation bill or remain outside the first bill with an explicit continuation indicator.
- Bill details and totals must remain consistent in preview, saved record, PDF, and shared output.

## Verification

- [x] `flutter analyze`
- [ ] Focused bill widget tests
- [ ] Android 390px layout check
- [ ] 15-row boundary test
- [ ] 16-row continuation test
- [ ] Add a continuation page when records exceed 15 instead of the current continuation warning.
- [ ] Release build
