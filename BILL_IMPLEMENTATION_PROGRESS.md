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
- [x] Limit each bill page to at most 15 delivery rows.
- [x] Generate one bill page for every 15 records: 25 = 2 pages, 40 = 3 pages, 60 = 4 pages.
- [x] Export the bill as JPG/JPEG images instead of PDF.
- [ ] Preserve all totals and remaining balance calculations while paginating continuation bills.
- [x] Add the old-balance option and period presets to Customer Bill.
- [x] Improve Bill Complete with the Stitch success card and summary.
- [x] Use skeleton loading in the bill details and share button.

## Rules

- App shell remains left-to-right; Urdu text uses RTL individually.
- Money calculations must use `Decimal`, never `double`.
- Each bill image contains at most 15 printed record lines.
- A 16th record moves to the next bill image automatically.
- Bill details and totals must remain consistent in preview, saved record, and shared JPG output.

## Verification

- [x] `flutter analyze`
- [x] Existing Flutter test suite: 23 tests passed
- [ ] Android 390px layout visual check
- [ ] 15-row boundary test
- [ ] 16-row continuation test
- [x] Add continuation pages when records exceed 15.
- [ ] Add 25-row, 40-row, and 60-row boundary widget tests.
- [x] Release APK build
