# Bloomie — Make Your Money Bloom 🌸

Bloomie is a budget planner and expense tracker for students, built with **Flutter** for ITCS259.
All data is stored on the device in a local **SQLite** database (`sqflite`). There is no backend server.

## Features

| # | Feature | File |
|---|---|---|
| F1 | Add / edit / delete income and expense transactions | `lib/pages/transaction_form_page.dart` |
| F2 | Manage categories (12 default categories) | `lib/pages/categories_page.dart`, `category_form_page.dart` |
| F3 | Dashboard: balance, income, expense, recent transactions | `lib/pages/home_page.dart` |
| F4 | Transaction history with search and filter | `lib/pages/history_page.dart` |
| F5 | Monthly budget planning | `lib/pages/budget_page.dart` |
| F6 | Statistics charts (`fl_chart`) | `lib/pages/stats_page.dart` |
| F7 | Savings goals | `lib/pages/goals_page.dart`, `goal_form_page.dart` |
| F8 | Budget notifications at 80% and 100% | `lib/notifications.dart` |

## Tech Stack

- Flutter 3.47 / Dart 3.13
- `sqflite` (SQLite on the device), plus `sqflite_common_ffi_web` so the app also runs in Chrome
- `fl_chart`: charts
- `flutter_local_notifications`: budget alerts
- `intl`: date and money formatting (฿)

## Requirements

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.47 or newer (Dart 3.13 or newer)
- One of these:
  - **Google Chrome**, to run as a web app (easiest, no emulator needed)
  - **Android Studio** with an Android emulator, or an Android phone with USB debugging on

Check your setup with:

```bash
flutter doctor
```

## Installation

1. Get the project, either by unzipping the submitted folder or by cloning it:

   ```bash
   git clone https://github.com/cepopf/Expense-Tracker_mobile-app.git
   cd Expense-Tracker_mobile-app/bloomie
   ```

2. Install the packages:

   ```bash
   flutter pub get
   ```

3. Web only: the files `web/sqflite_sw.js` and `web/sqlite3.wasm` are already included.
   If they are missing, create them again with:

   ```bash
   dart run sqflite_common_ffi_web:setup
   ```

## Running the App

### Option A: Chrome (recommended for a quick test)

```bash
flutter run -d web-server --web-port=5555
```

Then open <http://localhost:5555> in your normal Chrome.
Data is kept between runs. (`flutter run -d chrome` also works, but it uses a temporary
Chrome profile, so data is often lost when the app restarts.)

To reset the database in Chrome: press F12 → Application → Storage → **Clear site data**.

> Notifications (F8) do not work on the web. Test them on Android.

### Option B: Android emulator or phone

```bash
flutter devices
flutter run -d <device-id>
```

The database is created automatically the first time the app opens.

## Database

- File: `bloomie.db` (version 1), created in `openBloomieDatabase()` in `lib/main.dart`
- Tables: `categories`, `transactions`, `budgets`, `savings_goals`
- The full SQL schema and the 12 default categories are in [`database/schema.sql`](database/schema.sql).
  The app runs the same SQL on first launch, so you do not need to run this file yourself.
- More detail: [`DB_GUIDE.md`](DB_GUIDE.md)

## Running Tests

Database tests run on a computer, with no emulator or Chrome needed:

```bash
flutter test
```

## Project Structure

```
bloomie/
├── lib/
│   ├── main.dart              # app start, database setup, colors, formatting helpers
│   ├── notifications.dart     # budget notifications
│   ├── pages/                 # one file per screen
│   └── widgets/               # shared widgets (transaction_tile.dart)
├── database/schema.sql        # SQL schema + default data
├── test/database_test.dart    # database tests
├── web/                       # web files (includes sqflite_sw.js, sqlite3.wasm)
├── android/ ios/ ...          # platform folders made by Flutter
├── docs/adr/                  # design decision records (ADR 0001–0016)
├── DB_GUIDE.md                # database guide
└── TASKS.md                   # task list and progress
```

## Documentation

- [`docs/adr/`](docs/adr/README.md): why each design decision was made
- [`TASKS.md`](TASKS.md): task list and progress
