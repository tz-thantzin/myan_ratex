class BaseApi {
  static const String baseUrl = 'http://forex.cbm.gov.mm/api/';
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
