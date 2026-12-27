# Smart AI Expense Tracker

A local-first, bilingual expense tracking application built with Flutter. Record expenses using natural language or receipt images, organize budgets, monitor spending, and get AI-assisted financial insights.

The application supports Arabic and English, with a focus on privacy, offline data storage, and AI-assisted expense management.

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.13%2B-02569B?logo=flutter" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-3.13%2B-0175C2?logo=dart" alt="Dart">
  <img src="https://img.shields.io/badge/Firebase-AI%20Logic-FFCA28?logo=firebase" alt="Firebase">
  <img src="https://img.shields.io/badge/Database-SQLite-003B57?logo=sqlite" alt="SQLite">
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?logo=android" alt="Android">
</p>

## Overview

Smart AI Expense Tracker combines traditional expense management with AI-powered data extraction.

Instead of entering every transaction manually, users can describe expenses in natural language or scan receipts. The application extracts relevant information, validates AI-generated data, and presents it for review before saving.

The application follows a local-first architecture. Transaction data, budgets, categories, and application settings are stored locally using SQLite.

## Screenshots

| Home | Transactions | Insights |
|---|---|---|
| <img src="assets/Screenshot_2026-12-27-01-14-26-722_edu.university.smart_ai_expense_tracker.jpg" alt="Home screen" width="180"> | <img src="assets/Screenshot_2026-12-27-01-14-31-193_edu.university.smart_ai_expense_tracker.jpg" alt="Transactions screen" width="180"> | <img src="assets/Screenshot_2026-12-27-01-14-35-252_edu.university.smart_ai_expense_tracker.jpg" alt="Insights screen" width="180"> |
| Budgets | Settings | |
| <img src="assets/Screenshot_2026-12-27-01-14-38-002_edu.university.smart_ai_expense_tracker.jpg" alt="Budgets screen" width="180"> | <img src="assets/Screenshot_2026-12-27-01-14-40-806_edu.university.smart_ai_expense_tracker.jpg" alt="Settings screen" width="180"> | |

## Features

### AI-Powered Expense Entry

- Natural language expense extraction using Firebase AI Logic and Gemini.
- Support for Arabic and English expense descriptions.
- Arabic-Indic digit normalization.
- Extraction of multiple expenses from a single sentence.
- Structured JSON responses validated in Dart.
- Editable review forms before saving transactions.
- Automatic retry for malformed AI responses.

### Receipt Scanning and OCR

- Capture receipts using the camera or select images from the gallery.
- On-device text recognition using Google ML Kit.
- Automatic extraction and structuring of receipt information.
- Gemini image analysis when OCR results are insufficient.
- Support for receipts with Arabic content through AI image processing.
- Image re-encoding to remove EXIF and location metadata before local storage or AI processing.

Note: ML Kit Latin text recognition does not recognize Arabic script. Receipts with mostly Arabic text are routed to Gemini for image-based extraction.

### Expense Management

- Transaction tracking and categorization.
- Monthly spending summaries.
- Interactive charts and spending analytics.
- Budget creation and progress monitoring.
- Merchant-based expense insights.
- Support for multiple currencies.
- CSV transaction export.

### AI Financial Coach

- AI-assisted spending insights.
- Budget-aware financial analysis.
- Category-level spending summaries.
- Merchant spending analysis.
- Cached coaching reports.

The financial coach receives aggregate financial information rather than receipt images or transaction notes.

### Offline-First Experience

- Local SQLite database powered by Drift.
- Receipt images stored locally.
- Pending receipt drafts when offline.
- Manual completion of pending transactions.
- Retry processing when connectivity returns.
- Local access to previously saved transactions and budgets.

### Localization

- Arabic and English interfaces.
- Arabic-Indic digit normalization.
- Localized date and number formatting.
- Local currency support, including LYD.

## Technology Stack

| Component | Technology |
|---|---|
| Mobile framework | Flutter |
| Programming language | Dart |
| State management | Riverpod |
| Navigation | GoRouter |
| Local database | Drift / SQLite |
| AI integration | Firebase AI Logic (Gemini) |
| Receipt OCR | Google ML Kit |
| Backend services | Firebase |
| Application security | Firebase App Check |
| Charts | fl_chart |
| Image processing | Dart image |
| Data export | CSV |
| Testing | Flutter Test, Mocktail |

## Architecture and Data Handling

The application separates local expense management from AI-assisted processing.

### Expense Capture Workflow

1. The user enters an expense description or selects a receipt.
2. The application prepares the input for processing.
3. Firebase AI Logic extracts structured expense information.
4. Dart validates the generated response.
5. The user reviews and edits the extracted information.
6. Approved transactions are saved to the local database.

### Receipt Processing

Receipt processing follows two paths:

- OCR-based extraction: ML Kit recognizes Latin text on the device. The extracted text is sent to Gemini for structuring when the OCR result is sufficient.
- AI image extraction: Short, mostly Arabic, or total-less OCR results are routed to Gemini with the receipt image.

Receipt images are decoded and re-encoded before storage. This removes EXIF and location metadata.

### Data Storage

Drift and SQLite manage:

- Transactions
- Categories
- Budgets
- Application settings
- Cached AI coach reports

Receipt images remain in application support storage.

### Currency Handling

- No automatic currency conversion.
- Each transaction retains its original currency.
- Monthly summaries, charts, and budget progress use transactions matching the selected currency.
- LYD amounts are stored as integer millidirhams, with 1,000 millidirhams representing one dinar.
- Timestamps are persisted in UTC.

## Privacy and Security

Privacy is a core design consideration.

- Financial records are stored locally.
- Receipt images remain on the device unless sent for AI-based receipt extraction.
- Receipt images are re-encoded to remove EXIF and location metadata.
- The AI financial coach receives aggregate totals, category totals, budget limits, and top merchants.
- Transaction notes and receipt images are not shared with the financial coach.
- CSV exports require an explicit user action.
- No API key is stored in the repository or shipped by the application.

Firebase App Check should be configured before distributing production builds.

## Requirements

Before running the project, install:

- [Flutter](https://docs.flutter.dev/get-started/install) stable with Dart 3.13 or newer.
- [Android Studio](https://developer.android.com/studio) and Android SDK.
- A Firebase project configured for Firebase AI Logic.
- A configured Firebase Android application.

## Getting Started

### 1. Clone the Repository

```bash
git clone https://github.com/ferasshita/Flutter-OCR-recipt-reader.git

cd Flutter-OCR-recipt-reader
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Generate Required Files

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 4. Configure Firebase

Create a Firebase project and register an Android application.

Download the Firebase configuration file and place it at:

```text
android/app/google-services.json
```

This file is excluded from Git.

Configure Firebase AI Logic and Gemini in your Firebase project. Configure Firebase App Check according to your deployment requirements.

### 5. Run the Application

```bash
flutter run
```

## Development and Testing

Run static analysis:

```bash
flutter analyze
```

Run automated tests:

```bash
flutter test
```

Regenerate code after changing database models or generated data classes:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Project Structure

```text
lib/
├── features/
│   └── ai/
│       └── prompts/
├── ...
└── main.dart

android/
test/
assets/
```

AI prompts are maintained separately under:

```text
lib/features/ai/prompts/
```

## Contributing

Contributions, suggestions, and bug reports are welcome.

1. Fork the repository.
2. Create a feature branch.
3. Implement your changes.
4. Run `flutter analyze` and `flutter test`.
5. Submit a pull request with a description of your changes.

For significant changes, open an issue first to discuss the proposed implementation.

## Author

Feras Shita

- GitHub: [@ferasshita](https://github.com/ferasshita)

 Moad Algritly

- GitHub: [@MoadAlgritly](https://github.com/MoadAlgritly)

---

Built with Flutter, Dart, Firebase AI Logic, and a local-first approach to personal finance.
