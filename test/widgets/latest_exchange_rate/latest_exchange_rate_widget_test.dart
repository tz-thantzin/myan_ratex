import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:myan_ratex/domain/entities/forex.dart';
import 'package:myan_ratex/presentation/blocs/latest_exchange_rate_bloc.dart';
import 'package:myan_ratex/presentation/screens/latest_exchange_rate/lastest_exchange_rate_view.dart';
import 'package:myan_ratex/presentation/widgets/rate_loading.dart';
import 'package:myan_ratex/utils/constants.dart';

class MockLatestExchangeRateBloc extends Mock
    implements LatestExchangeRateBloc {}

void main() {
  late MockLatestExchangeRateBloc mockBloc;

  setUp(() {
    mockBloc = MockLatestExchangeRateBloc();
    when(
      () => mockBloc.stream,
    ).thenAnswer((_) => const Stream<LatestExchangeRateState>.empty());
    registerFallbackValue(const FetchLastestExchangeRate());
  });

  Widget _buildTestableWidget(
    LatestExchangeRateState initialState, {
    List<LatestExchangeRateState>? emittedStates,
  }) {
    when(() => mockBloc.state).thenReturn(initialState);
    whenListen(
      mockBloc,
      Stream<LatestExchangeRateState>.fromIterable(
        emittedStates ?? <LatestExchangeRateState>[initialState],
      ),
      initialState: initialState,
    );

    return ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (BuildContext context, _) => MaterialApp(
        home: BlocProvider<LatestExchangeRateBloc>.value(
          value: mockBloc,
          child: const LatestExchangeRateView(),
        ),
      ),
    );
  }

  group('LatestExchangeRateView Widget Tests', () {
    testWidgets('displays loading indicator', (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildTestableWidget(LatestExchangeRateLoading()),
      );
      expect(find.byType(CyclingCurrencyArc), findsOneWidget);
    });

    testWidgets('displays loaded data', (WidgetTester tester) async {
      final Map<String, String> rates = <String, String>{
        'USD': '2100',
        'EUR': '2200',
      };
      await tester.pumpWidget(
        _buildTestableWidget(
          LatestExchangeRateLoaded(
            forex: Forex(timestamp: '123', rates: rates),
            filteredRates: rates,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('CBM Forex Rates'), findsOneWidget);
      expect(find.textContaining('Rates as of:'), findsOneWidget);
      expect(find.text('USD'), findsOneWidget);
      expect(find.text('EUR'), findsOneWidget);
    });

    testWidgets('displays error message', (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildTestableWidget(
          LatestExchangeRateError('System Error\nPlease Try Again Later'),
        ),
      );
      expect(find.textContaining('System Error'), findsOneWidget);
    });

    testWidgets('displays empty fallback', (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildTestableWidget(LatestExchangeRateInitial()),
      );
      expect(find.text('No information to show'), findsOneWidget);
    });

    group('Search & Filter', () {
      final Map<String, String> rates = <String, String>{
        'USD': '2100',
        'EUR': '2200',
        'JPY': '15',
      };

      testWidgets('filters rates to USD only', (WidgetTester tester) async {
        final Map<String, String> rates = <String, String>{
          'USD': '2100',
          'EUR': '2200',
          'JPY': '15',
        };

        await tester.pumpWidget(
          _buildTestableWidget(
            LatestExchangeRateLoaded(
              forex: Forex(timestamp: '123', rates: rates),
              filteredRates: <String, String>{'USD': '2100'},
              isSearching: true,
            ),
          ),
        );

        await tester.pump();
        await tester.enterText(
          find.byKey(const Key(WidgetKey.searchCurrency)),
          'usd',
        );

        await tester.pumpAndSettle();
        expect(find.text('USD'), findsOneWidget);
        expect(find.text('EUR'), findsNothing); // This should now pass
        expect(find.text('JPY'), findsNothing);
      });

      testWidgets('clears search and shows all rates', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          _buildTestableWidget(
            LatestExchangeRateLoaded(
              forex: Forex(timestamp: '123', rates: rates),
              filteredRates: rates,
              isSearching: true,
            ),
          ),
        );
        await tester.enterText(
          find.byKey(const Key(WidgetKey.searchCurrency)),
          'usd',
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key(WidgetKey.searchCurrency)),
          '',
        );
        await tester.pumpAndSettle();
        expect(find.text('USD'), findsOneWidget);
        expect(find.text('EUR'), findsOneWidget);
        expect(find.text('JPY'), findsOneWidget);
      });

      testWidgets('filters case-insensitively', (WidgetTester tester) async {
        await tester.pumpWidget(
          _buildTestableWidget(
            LatestExchangeRateLoaded(
              forex: Forex(timestamp: '123', rates: rates),
              filteredRates: <String, String>{'EUR': '2200'},
              isSearching: true,
            ),
          ),
        );
        await tester.enterText(
          find.byKey(const Key(WidgetKey.searchCurrency)),
          'eur',
        );
        await tester.pumpAndSettle();
        expect(find.text('EUR'), findsOneWidget);
        expect(find.text('USD'), findsNothing);
        expect(find.text('JPY'), findsNothing);
      });

      testWidgets('filters with partial match', (WidgetTester tester) async {
        await tester.pumpWidget(
          _buildTestableWidget(
            LatestExchangeRateLoaded(
              forex: Forex(timestamp: '123', rates: rates),
              filteredRates: <String, String>{'USD': '2100'},
              isSearching: true,
            ),
          ),
        );
        await tester.enterText(
          find.byKey(const Key(WidgetKey.searchCurrency)),
          'us',
        );
        await tester.pumpAndSettle();
        expect(find.text('USD'), findsOneWidget);
        expect(find.text('EUR'), findsNothing);
        expect(find.text('JPY'), findsNothing);
      });

      testWidgets('filters to JPY only', (WidgetTester tester) async {
        await tester.pumpWidget(
          _buildTestableWidget(
            LatestExchangeRateLoaded(
              forex: Forex(timestamp: '123', rates: rates),
              filteredRates: <String, String>{'JPY': '15'},
              isSearching: true,
            ),
          ),
        );

        await tester.pumpAndSettle();
        expect(find.text('JPY'), findsOneWidget);
        expect(find.text('USD'), findsNothing);
        expect(find.text('EUR'), findsNothing);
      });

      testWidgets('shows empty view when no results', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          _buildTestableWidget(
            LatestExchangeRateLoaded(
              forex: Forex(timestamp: '123', rates: rates),
              filteredRates: <String, String>{},
              isSearching: true,
            ),
          ),
        );

        await tester.pumpAndSettle();
        expect(find.text('No information to show'), findsOneWidget);
      });
    });
  });
}
