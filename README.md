# Marriage Planner 💍

A simple, offline wedding management application built with Flutter. Marriage Planner helps users organize wedding expenses, manage invitation members, track tasks and generate expense reports — all in one place.

## ✨ Features

### 1. Expense Management
- Add, edit and delete wedding expenses.
- Organize expenses using categories.
- View total expenses.
- Sort expenses by date and amount.
- Seven default expense categories:
  - Venue
  - Catering
  - Clothing
  - Jewelry
  - Photography
  - Decoration
  - Miscellaneous

### 2. Invitation Management
- Add, edit and delete invitation members.
- Store member name, address, mobile number and district.
- Search members by name.
- Track invitation status:
  - Given
  - Not Given
- Filter members based on invitation status.

### 3. To-Do Management
- Create, edit and delete tasks.
- Separate Pending and Completed tasks.
- Mark tasks as completed or move them back to pending.

### 4. Dashboard
- View total wedding expenses.
- Expand category-wise expense summaries.
- View invitation statistics.
- Navigate to relevant sections.

### 5. Reports
- View total expenses.
- View category-wise expense reports.
- View invitation status summaries.

### 6. Settings
- Light Mode
- Dark Mode
- System Default theme
- Local data backup and restore.

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform UI development |
| Dart | Programming language |
| Riverpod | State management |
| Drift | SQLite database management |
| SQLite | Local data storage |
| GoRouter | Application navigation |
| Material 3 | UI design |
| intl | Date and currency formatting |

## 🏗️ Architecture

The application follows a feature-first architecture with separate layers for:

- Presentation
- Business Logic
- Data
- Repositories
- Providers

This keeps the code organized and makes future maintenance easier.

## 🔒 Data Storage and Privacy

- Completely offline application.
- No backend or cloud database.
- No online authentication.
- Wedding information is stored locally using SQLite.
- Supports local data backup and restoration.

## 🚀 Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Android device or emulator

## 📁 Project Structure

```text
marriageplanner/
├── android/
├── assets/
├── lib/
├── test/
├── openspec/
├── pubspec.yaml
├── pubspec.lock
├── analysis_options.yaml
└── README.md
```

## 📌 Project Goals

Marriage Planner aims to provide a simple and convenient way to organize wedding-related activities without requiring an internet connection or complicated management tools.

---

**Built with Flutter ❤️**
