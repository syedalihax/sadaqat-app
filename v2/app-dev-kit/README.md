# Sadaqat App (V2)

Flutter and Supabase Android app for Sadaqat Material Suppliers.

## Project layout

- `lib/`: Flutter application source.
- `supabase/migrations/`: database migrations; never edit a migration that has already been applied.
- `design/html/` and `design/screenshots/`: the 25 approved Urdu RTL screen references.
- `docs/`: active project, business, design, localization, and implementation guidance.
- `AGENTS.md` and `.github/copilot-instructions.md`: required instructions for coding agents.

Start with [README_URDU.md](README_URDU.md) for the kit workflow. Keep local credentials in the ignored `env.json`; use `env.example.json` only as a template.

## Checks

Run these from this directory:

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --debug --dart-define-from-file=env.json
```
