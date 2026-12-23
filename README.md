# Customer Directory App

A Flutter application to browse, search, and view customer details using the [DummyJSON Users API](https://dummyjson.com/docs/users).

## Features

- Customer list with photos, names, email, and company.
- Pagination (20 customers per page).
- Search with 400ms debounce.
- Customer detail screen with phone, address, company, and job title.
- Pull-to-refresh.
- Loading, empty, error, and retry states.
- Offline caching using SharedPreferences.
- Light and dark themes.
- Responsive layout for mobile and wider screens.

## Technologies Used

- Flutter & Dart
- BLoC & Cubit (`flutter_bloc`)
- REST API (`http`)
- SharedPreferences
- bloc_test & flutter_test

## State Management

Uses BLoC for customer listing, pagination, search, and refresh. Cubit manages customer details and theme switching.

BLoC keeps business logic separate from the UI and makes the application easier to maintain and test.

## Project Structure

```text
lib/
├── core/
├── features/
│   └── customers/
│       ├── domain/
│       ├── data/
│       └── presentation/
└── main.dart

test/
```

## Getting Started

Clone the repository and install dependencies:

```bash
git clone https://github.com/SafreenaMisriya/Customer-Directory-App.git
cd customer_directory
flutter pub get
flutter run
```

## Build APK

```bash
flutter build apk --release
```

## Testing

Run all tests:

```bash
flutter test
```

Tests cover customer model mapping, BLoC operations, pagination, search, offline handling, and widget functionality.