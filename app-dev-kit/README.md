# Sadaqat Material Suppliers App

Flutter and Supabase Android app for Sadaqat Material Suppliers.

## Project layout

- `design/BRAND_KIT.md`: owner-provided global brand and content rules.
- `design/html/02_home_claymorphism_bento.html`: latest Home dashboard reference.
- `design/html/03_dumper_book_claymorphism_bento.html`: latest Dumper Book reference.
- `lib/`: Flutter application source.
- `supabase/migrations/`: database migrations; never edit a migration that has already been applied.
- `design/html/` and `design/screenshots/`: the 25 approved Urdu RTL screen references.
- `docs/`: active project, business, design, localization, and implementation guidance.
- `AGENTS.md` and `.github/copilot-instructions.md`: required instructions for coding agents.

Start with [README_URDU.md](README_URDU.md) for the kit workflow. Keep local credentials in the ignored `env.json`; use `env.example.json` only as a template.

## Checks

Run these from the `app-dev-kit/` project directory:

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --debug --dart-define-from-file=env.json
```
