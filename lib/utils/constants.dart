class Constants {
  static final Set<String> divideBy100Currencies = <String>{
    'JPY',
    'KHR',
    'IDR',
    'KRW',
    'LAK',
    'VND',
  };
  //
  // static const Map<String, String> currencyToCountryCode = <String, String>{
  //   'USD': 'us', // United States
  //   'HKD': 'hk', // Hong Kong
  //   'BRL': 'br', // Brazil
  //   'RSD': 'rs', // Serbia
  //   'MYR': 'my', // Malaysia
  //   'CAD': 'ca', // Canada
  //   'GBP': 'gb', // United Kingdom
  //   'ILS': 'il', // Israel
  //   'SEK': 'se', // Sweden
  //   'NOK': 'no', // Norway
  //   'DKK': 'dk', // Denmark
  //   'AUD': 'au', // Australia
  //   'RUB': 'ru', // Russia
  //   'KWD': 'kw', // Kuwait
  //   'EUR': 'eu', // European Union (use eu or specific countries if needed)
  //   'INR': 'in', // India
  //   'BND': 'bn', // Brunei
  //   'ZAR': 'za', // South Africa
  //   'NPR': 'np', // Nepal
  //   'CNY': 'cn', // China
  //   'CHF': 'ch', // Switzerland
  //   'KES': 'ke', // Kenya
  //   'THB': 'th', // Thailand
  //   'PKR': 'pk', // Pakistan
  //   'EGP': 'eg', // Egypt
  //   'BDT': 'bd', // Bangladesh
  //   'SAR': 'sa', // Saudi Arabia
  //   'LAK': 'la', // Laos
  //   'KHR': 'kh', // Cambodia
  //   'SGD': 'sg', // Singapore
  //   'IDR': 'id', // Indonesia
  //   'LKR': 'lk', // Sri Lanka
  //   'NZD': 'nz', // New Zealand
  //   'CZK': 'cz', // Czech Republic
  //   'JPY': 'jp', // Japan
  //   'PHP': 'ph', // Philippines
  //   'KRW': 'kr', // South Korea
  //   'VND': 'vn', // Vietnam
  // };
}

class BaseApi {
  static const String baseUrl = 'https://forex.cbm.gov.mm/api/';
}

enum ApiPath { latest }

extension ApiPathExtension on ApiPath {
  String get path {
    switch (this) {
      case ApiPath.latest:
        return 'latest';
    }
  }
}

// None, Alphabetical, Highest Rate, Lowest Rate
enum FilterOption { none, alphabetical, highestRate, lowestRate }

extension FilterOptionExtension on FilterOption {
  String get name {
    switch (this) {
      case FilterOption.none:
        return 'None';
      case FilterOption.alphabetical:
        return 'Alphabetical';
      case FilterOption.highestRate:
        return 'Highest Rate';
      case FilterOption.lowestRate:
        return 'Lowest Rate';
    }
  }
}

class WidgetKey {
  static const String searchCurrency = 'search_currency';
}
