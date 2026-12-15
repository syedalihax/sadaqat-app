# Design Rules: pixel-faithful implementation of the Stitch designs

## Inputs (in `design/`)
- `design/screenshots/NN_name.png`: final look of each screen (visual truth).
- `design/html/NN_name.html`: the Stitch HTML/CSS for the same screen (numeric truth: hex colors, font family/size/weight, paddings, margins, radius, shadows, gaps, icon sizes).
- `design/DESIGN_INDEX.md`: list of all screens, navigation flow and notes.
- `design/icons/`: custom SVG icons if provided.

## Procedure for every screen
1. Open the screenshot and the HTML of the screen. Read the index notes.
2. If it is the first screen: extract design tokens from ALL html files into `lib/core/theme/` (colors, text styles, spacing scale, radius, shadows, durations) as one `AppTheme` + `ThemeExtension`. Never hard-code colors or sizes inside screens.
3. Build reusable widgets in `lib/core/widgets/` for repeated components (cards, buttons, chips, list tiles, bottom nav, dialogs, bottom sheets, inputs). Reuse them across screens.
4. Build the screen so it matches the screenshot at 390 px logical width first, then check 360 px and 412 px widths do not overflow.
5. Compare your result with the screenshot (see `docs/04_AUTONOMOUS_LOOP.md`), list every visible difference, fix them, repeat up to 3 rounds.
6. Wire real data and navigation only after the visuals match.

## Fidelity rules
- Match: colors, gradients/shadows (soft clay-like shadows and inner highlights if the design has them), corner radius, borders, font family, weight, size, line height, letter spacing, paddings, gaps, icon size, tile sizes in bento grids, bottom bar height, FAB position.
- Fonts: use the exact font family from the HTML. Prefer bundling font files in `assets/fonts/` (works offline); the `google_fonts` package is acceptable if bundling is not possible.
- Do NOT switch to default Material widgets styling. Customize or build custom widgets so the look matches. Disable default Material ripple colors/elevation tints when they change the look.
- Keep real mobile behavior: separate routes per screen, bottom navigation shell, back button, system back, keyboard-safe forms, scrollable content, pull to refresh where it makes sense. It must NOT feel like a single-page web app.
- Every list/screen needs loading, empty, error and success states. If the design lacks one, derive it from the same style and log it in DECISIONS_LOG.md.
- Large touch targets (min 48 dp). Large readable numbers. Currency format `Rs. 1,45,000` style grouping as shown in the design.

## Placeholder content
Names, balances, dates, brand name/logo text in designs are samples. Never use them as real data or seed data. Brand name = `kAppName`.

## Icons
- Stitch icons are placeholders. Use ONE icon family across the app: `phosphor_flutter` (duotone or fill style, pick the one that matches the design) unless `design/icons/` provides custom SVGs.
- Business icons (ret/sand, int/brick, bajri/gravel, tractor, dumper, kachra, bulldozer) should use custom SVGs from `design/icons/` when present (`flutter_svg`). If not present, create simple SVGs in the same stroke width/style as the chosen family and put them in `assets/icons/`.
- Never mix several icon families.

## If a design is missing
If a needed screen/state is not in `design/`, build it using the existing tokens and widgets, keep it simple, log it in DECISIONS_LOG.md, and mention it in the report. Do not stop work for it.
