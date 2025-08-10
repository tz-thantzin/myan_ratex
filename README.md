# CBM Forex Rates Flutter App

A Flutter app displaying the latest foreign exchange rates from the Central Bank of Myanmar (CBM) API, built with clean architecture principles and BLoC state management.

---

## Features

- Fetches real-time forex exchange rates from the CBM API.
- Automatically divides rates by 100 for specific currencies (e.g. JPY, KHR).
- Formats exchange rates with two decimal places.
- Pull-to-refresh functionality for seamless data update.
- Error handling with user-friendly messages.
- Responsive UI using `flutter_screenutil`.
- Clean separation of concerns using BLoC architecture.

---

## Screenshots

## Splash Screen
<img src="assets/screenshots/splash_screen.png" alt="Splash Screen" width="400" />

---

## Rates List
<img src="assets/screenshots/home_screen.png"  alt="Showing Currency list" width="400"/>

## Search
<img src="assets/screenshots/search.png"  alt="Showing search result" width="400"/>

## Sorting Filter
<img src="assets/screenshots/sorting_filter_result.png"  alt="Showing sorting filter result" width="400"/>

## Getting Started

### Prerequisites

- Flutter SDK 3.0 or higher
- Dart 3.0 or higher
- Android Studio / VS Code or your preferred IDE
- Internet connection

### Installation

1. Clone the repository:
```bash
$ git clone https://github.com/tz-thantzin/myan_ratex.git
$ cd cbm_forex_rates
```

2. Install dependencies:
```bash
$ flutter pub get
```

3. Run the app:
```bash
$ flutter run
```
