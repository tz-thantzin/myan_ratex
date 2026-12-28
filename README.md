# Myanmar Exchange Rates

A Flutter app that shows the daily exchange rates of the Myanmar Kyat. The rates come from the public API of the [Central Bank of Myanmar](https://forex.cbm.gov.mm). It is built with [BLoC](https://bloclibrary.dev) and separate data, domain and presentation layers.

| Rates | Search | Sort |
| --- | --- | --- |
| <img src="assets/screenshots/home_screen.png" alt="List of exchange rates" width="240" /> | <img src="assets/screenshots/search.png" alt="Search results" width="240" /> | <img src="assets/screenshots/sorting_filter.png" alt="Sort options" width="240" /> |

## Features

- Latest rates for all currencies the central bank publishes
- Search by currency code or rate
- Sort by name, highest rate or lowest rate
- Pull to refresh

The central bank publishes the rates of JPY, KHR, IDR, KRW, LAK and VND for 100 units. The app divides them by 100, so every rate is for one unit.

## Getting started

You need a current version of Flutter.

```bash
git clone https://github.com/tz-thantzin/myan_ratex.git
cd myan_ratex
flutter pub get
flutter run
```

The API needs no key.

## Project structure

```text
lib
├── data               API requests, models and repository implementation
├── domain             Entities, repository interface and use case
├── presentation       BLoC, screens and widgets
└── utils              Constants, colors and formatting
```

## Tests

```bash
flutter analyze
flutter test
```

The tests replace the network with fake responses, so they run offline.

## Related

- [m-ratex-ios](https://github.com/tz-thantzin/m-ratex-ios): a native iOS app for the same rates

## Support

If this project helps you, you can [buy me a coffee](https://buymeacoffee.com/devthantziq) to support my work.
