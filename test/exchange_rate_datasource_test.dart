import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:myan_ratex/data/data_sources/exchange_rate_datasource.dart';
import 'package:myan_ratex/data/models/forex_model.dart';

class MockHttpClient extends Mock implements http.Client {}

class FakeUri extends Fake implements Uri {}

void main() {
  late ExchangeRateDatasource datasource;
  late MockHttpClient mockHttpClient;

  setUpAll(() {
    registerFallbackValue(FakeUri()); // ✅ Register Uri fallback
  });

  setUp(() {
    mockHttpClient = MockHttpClient();
    datasource = ExchangeRateDatasource(httpClient: mockHttpClient);
  });

  group('fetchLatestExchangeRate', () {
    test('accepts a timestamp that is a number', () async {
      when(() => mockHttpClient.get(any())).thenAnswer(
        (_) async => http.Response(
          '{"info": "Central Bank of Myanmar", "timestamp": 1798099200, '
          '"rates": {"USD": "2100.00"}}',
          200,
        ),
      );

      final ForexModel result = await datasource.fetchLatestExchangeRate();

      expect(result.timestamp, '1798099200');
      expect(result.rates['USD'], '2100.00');
    });

    test('requests the latest rates over HTTPS', () async {
      when(() => mockHttpClient.get(any())).thenAnswer(
        (_) async => http.Response(
          '{"description": "", "rates": {}, "timestamp": "0"}',
          200,
        ),
      );

      await datasource.fetchLatestExchangeRate();

      verify(
        () => mockHttpClient.get(
          Uri.parse('https://forex.cbm.gov.mm/api/latest'),
        ),
      ).called(1);
    });

    test('returns ForexModel when response is 200', () async {
      final Map<String, Object> mockResponse = <String, Object>{
        'description': 'Central Bank of Myanmar',
        'rates': <String, String>{'USD': '2100.0'},
        'timestamp': '1651111111',
      };

      when(
        () => mockHttpClient.get(any()),
      ).thenAnswer((_) async => http.Response(jsonEncode(mockResponse), 200));

      final ForexModel result = await datasource.fetchLatestExchangeRate();

      expect(result, isA<ForexModel>());
      expect(result.rates['USD'], '2100.0');
    });

    test(
      'throws FetchLastestExchangeFailure when status code != 200',
      () async {
        when(
          () => mockHttpClient.get(any()),
        ).thenAnswer((_) async => http.Response('Error', 500));

        expect(
          () => datasource.fetchLatestExchangeRate(),
          throwsA(isA<FetchLastestExchangeFailure>()),
        );
      },
    );
  });
}
