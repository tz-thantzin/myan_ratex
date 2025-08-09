import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../utils/constants.dart';
import '../models/forex_model.dart';

class FetchLastestExchangeFailure implements Exception {}

class ExchangeRateDatasource {
  ExchangeRateDatasource({http.Client? httpClient})
    : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  Future<ForexModel> fetchLatestExchangeRate() async {
    final String uri = _getUri(apiPath: ApiPath.latest, queryParameter: '');
    final Uri latestExchangeRateRequested = Uri.parse(uri);

    final http.Response latestExchangeRateResponse = await _httpClient.get(
      latestExchangeRateRequested,
    );

    if (latestExchangeRateResponse.statusCode != 200) {
      throw FetchLastestExchangeFailure();
    }

    final dynamic responseJson = jsonDecode(latestExchangeRateResponse.body);
    final ForexModel forex = ForexModel.fromJson(responseJson);
    return forex;
  }

  String _getUri({required ApiPath apiPath, required String queryParameter}) {
    String uri = BaseApi.baseUrl;
    uri += apiPath.path;
    if (queryParameter.isNotEmpty) {
      uri += '/$queryParameter';
    }

    return uri;
  }

  /// Closes the underlying http client.
  void close() {
    _httpClient.close();
  }
}
