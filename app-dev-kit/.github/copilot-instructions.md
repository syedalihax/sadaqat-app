# Copilot Instructions (approved Stitch UI)

## Source of truth
1. Owner's latest request.
2. `design/BRAND_KIT.md`.
3. The latest approved Stitch HTML and screenshot in `design/`.
4. `docs/01_BUSINESS_RULES.md`, `docs/04_SCREEN_SPECS.md`, `docs/07_SUPABASE_AND_AUTH.md`.
5. Repository-root `flutter_conversion_guide_pixel_perfect_checklist.md` and `flutter_specs_customer_book_customer_detail_khata_history.md` for Customer screens.

Before UI work read `AGENTS.md`, the pixel-perfect conversion guide, the customer screen spec where applicable, and the target screen HTML/reference.

## Mandatory direction and layout
- The app shell is strictly `TextDirection.ltr`.
- Use `TextDirection.rtl` only for individual Urdu text widgets.
- Headers: left back/user button, centered English title plus Urdu subtitle, right bell/action.
- Bottom navigation is LTR: Home, Handover, Payment, More.
- Ledger rows are icon/title/subtitle left and amount right. Do not add middle-dot separators.
- Inputs use left-aligned LTR text with leading icons.

## Design system
- Warm paper `#F4F1EA`; cards `#FFFFFF`; soft surfaces `#EAE6DC`.
- Navy `#141A26`, navy-mid `#1E2430`, gold `#E6A832/#F79E1B`, terracotta `#B53B1A`.
- Hero cards use 24px radii; action tiles and inputs use 16px radii.
- Use soft clay shadows, never default purple/blue seed themes or flat Material AppBars.
- Use Plus Jakarta Sans for English/currency, Noto Sans Arabic for Urdu, JetBrains Mono for reference IDs.
- Active bottom navigation uses gold text/icon only, with no indicator pill.

## Engineering rules
- Keep Supabase RLS, PostgreSQL numeric, Dart Decimal, and auth behavior intact.
- Never use `double` for money.
- Run `flutter analyze`, the focused tests, and a release build for UI changes.
- Verify at 390px width and on the connected Android device where possible.
- Commit finished UI work in English and keep `CHANGELOG.md`/`DECISIONS_LOG.md` updated.
