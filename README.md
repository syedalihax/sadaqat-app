# sadaqat_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Run with Supabase

Get the project URL and the public `anon` key from the Supabase dashboard. Do
not use the `service_role` key.

Run the app from PowerShell, replacing the example values:

```powershell
flutter run `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY `
  "--dart-define=BILL_SHOP_NAME=YOUR_SHOP_NAME" `
  "--dart-define=BILL_CONTACT_ONE_NAME=CONTACT_ONE_NAME" `
  "--dart-define=BILL_CONTACT_ONE_PHONE=CONTACT_ONE_PHONE" `
  "--dart-define=BILL_CONTACT_TWO_NAME=CONTACT_TWO_NAME" `
  "--dart-define=BILL_CONTACT_TWO_PHONE=CONTACT_TWO_PHONE"
```

Build a debug APK with the same required settings:

```powershell
flutter build apk --debug `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY `
  "--dart-define=BILL_SHOP_NAME=YOUR_SHOP_NAME" `
  "--dart-define=BILL_CONTACT_ONE_NAME=CONTACT_ONE_NAME" `
  "--dart-define=BILL_CONTACT_ONE_PHONE=CONTACT_ONE_PHONE" `
  "--dart-define=BILL_CONTACT_TWO_NAME=CONTACT_TWO_NAME" `
  "--dart-define=BILL_CONTACT_TWO_PHONE=CONTACT_TWO_PHONE"
```

The connection screen checks the `profiles` endpoint without reading any rows.
The `.env` file is ignored by Git; the app currently reads its settings from
`--dart-define`. Bill contact values are included in generated PDFs, so provide
them at build time and do not commit personal phone numbers to the repository.

## Sign in

Use the email and password created for your account in the Supabase dashboard.
Public signup is disabled. The app keeps the session on the device until you
log out.

## CSV backup

From the customer list, open **CSV backup** and choose **Export and share CSVs**.
The app prepares separate, timestamped CSV files for profiles, customers,
vehicles, items, item prices, brick marks, deliveries, and payments. Inactive
rows and soft-deleted deliveries and payments are included. The export does not
include login credentials or the derived `customer_balances` view.

The files contain private customer and business information. Choose a trusted
place in Android's share sheet and keep the backup secure.

## Offline deliveries and payments

When a delivery or payment cannot reach Supabase because the connection is
temporarily unavailable, the app saves it in its private storage on the phone.
It is not in the online account yet, and customer balances update only after it
syncs. Open the customer list while online, or reopen the app, and choose
**Sync now** if entries are still waiting.

Pending entries sync only when the same account that saved them is signed in.
Do not uninstall the app or clear its data before the entries sync; phone-only
entries are not included in the CSV backup.

## APK download page

The public download page is https://sadaqat-app-download.vercel.app/ and its
static source is in `download-site/`. After building a configured release APK,
place it there as `app.apk` and deploy the folder with
`vercel --cwd download-site --prod`. The page links directly to that file.
Anyone with the URL can download the APK. Build-time Supabase and bill settings
must be supplied locally; never commit the APK's local build settings or
private contact details. The current Android release uses the project's debug
signing configuration and is intended for direct family installation, not
Google Play distribution.
Keep `android.permission.INTERNET` in the main Android manifest so release
builds can connect to Supabase.

Use [family-phone-test-checklist.pdf](./family-phone-test-checklist.pdf) to
record family testing on Android phones.
