# Smart AI Expense Tracker

متتبع مصروفات محلي أولاً، يدعم العربية والإنجليزية، ويستخدم Firebase AI Logic للمساعدة في إدخال المصروفات من الجمل والإيصالات.

## Requirements

- Flutter stable and Dart 3.13 or newer.
- Android Studio / Android SDK for Android builds.
- A Firebase project configured for Firebase AI Logic (Gemini).

## Run

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

For Android, add your Firebase Android app configuration at
`android/app/google-services.json` (ignored by Git), then run the app again.
Firebase AI Logic uses Firebase App Check when configured in the Firebase
project; no API key is stored in this repository or shipped by the app.

Run static checks and tests with:

```sh
flutter analyze
flutter test
```

## Expense capture

- **Sentence:** Arabic-Indic digits are normalized, then the sentence and
  device date are sent to Firebase AI Logic. The JSON schema supports multiple
  expenses; each result is reviewed before saving.
- **Receipt:** the image is copied into app support storage after decode and
  re-encode, which strips EXIF/location metadata. ML Kit Latin OCR runs on
  device. Short, mostly Arabic, or total-less OCR is routed as an image to
  Gemini; otherwise the OCR text is structured. ML Kit does not recognize
  Arabic script.
- **Offline:** receipt images remain local and become pending drafts that can
  be completed manually or retried when online.

AI prompts live in `lib/features/ai/prompts/`. AI-generated values are
validated in Dart, retried once on malformed data, and always shown in an
editable review form. LYD values are stored as integer millidirhams (1000 per
dinar). Timestamps are persisted in UTC.

The app does not perform currency conversion. Monthly summaries, charts, and
budget progress include transactions matching the currently selected currency;
the transaction list retains each expense's original currency.

## Local data and privacy

Drift/SQLite stores transactions, category data, budgets, app settings, and
cached coach reports. Camera/gallery selection only starts after the user
chooses receipt capture. Receipt photos and transaction details stay on-device;
the coach receives only aggregate totals, category totals, budget limits, and
top merchants (never receipt images or notes). Export is user-initiated CSV.

Configure App Check in Firebase before distributing a production build. Do not
commit Firebase configuration files or any API keys.
