# ARCHITECTURE

Read PRD.md first. Do not add technology that is not listed here without the owner's approval.

## 1. Stack (version 1)

| Layer | Choice |
|---|---|
| Mobile app | Flutter (Dart), Android only |
| Backend | Supabase (managed backend: PostgreSQL, Auth, auto API, Row Level Security) |
| Database | Supabase PostgreSQL only. No MongoDB. |
| Auth | Supabase Auth, email + password, public signup disabled |
| Hosting | Supabase cloud (free plan). No separate server. |
| Source control | GitHub |

```
Flutter app  ->  Supabase (Auth + Database + RLS rules)
```

There is NO Node.js/Express server in version 1. The app talks directly to Supabase using the `supabase_flutter` package and the public `anon` key. Security comes from Row Level Security (RLS) in the database.

### When a Node/Express server may be added later
Only if a requirement cannot be done in the app or Supabase Edge Functions, for example: a secret API key must be hidden, a scheduled job is needed, or a third-party service needs server-side calls. If added: Node.js + TypeScript only, deployed on Render, with a /health route. The owner decides.

## 2. Flutter packages (approved list)

- `supabase_flutter` (backend)
- `flutter_riverpod` (state management)
- `go_router` (navigation)
- `intl` (dates and currency formatting)
- `decimal` (money math, never use `double` for money)
- `pdf` and `printing` (bills, Milestone 2)
- `share_plus` (WhatsApp/share, Milestone 2)

Anything else needs approval.

## 3. Folder structure (feature-first)

```
lib/
  main.dart
  app/            # app widget, router, theme
  core/           # shared code: supabase client, money utils, date utils, errors, widgets
  features/
    auth/         # login screen, auth state
    customers/    # list, add/edit, customer account (ledger)
    deliveries/   # delivery entry and list
    payments/     # Milestone 2
    bills/        # Milestone 2 (PDF + share)
    reports/      # Milestone 3
test/
  core/           # money and date unit tests
  features/
supabase/
  migrations/     # SQL files (see DATABASE.md)
```

Each feature folder has: `data/` (Supabase calls and models), `providers/` (Riverpod), `ui/` (screens and widgets).

## 4. Money rules

- Database: `numeric(14,2)`.
- Dart: use the `decimal` package. Parse values with `Decimal.parse(value.toString())`.
- Totals, balances and bill amounts must come from one tested function in `core/` (do not duplicate the math in screens).
- Customer balance = total billed - total paid, computed by the database view `customer_balances`.
- Display whole-rupee amounts without `.00`; keep up to two decimals when non-zero. The Brick Rate List always displays two decimal places.

## 5. Security rules

- Only the `anon` key may be in the app. NEVER put `service_role` key, database password or access tokens in code or git.
- Keys are passed with `--dart-define` or a local `.env` file that is in `.gitignore`.
- RLS must be enabled on every table. Logged-out users can read nothing.
- Public signup is disabled in Supabase Auth settings.
- Deleting is allowed only for role `owner`. Normal "delete" in the UI is a soft delete (`deleted_at`).

## 6. Offline

- The customer list and delivery-entry options are cached on the phone after a successful fetch. Offline use shows the saved copy and its last update time; cached balances are hidden. The customer screen has a refresh button to fetch both datasets again.
- New deliveries and payments can be queued on the phone and sent when internet returns. Customer account history and balances remain online-only.
- If no saved copy exists and there is no internet, show a clear message instead of loading indefinitely. Do not lose what the user typed.
- No complex sync or conflict merging unless the owner approves.

## 7. Errors and UX

- Every network call must handle failure and show a short, simple message.
- Show loading states. Never show a blank screen.
- Large touch targets, large text, minimum typing (pickers and defaults instead of typing).

## 8. Backups

- Supabase free plan may not include automatic backups. Milestone 3 adds CSV export. Until then, the owner exports data from the Supabase dashboard weekly.
