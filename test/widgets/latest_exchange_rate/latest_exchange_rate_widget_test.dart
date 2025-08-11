import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:myan_ratex/data/models/forex_model.dart';
import 'package:myan_ratex/presentation/blocs/latest_exchange_rate_bloc.dart';
import 'package:myan_ratex/presentation/screens/latest_exchange_rate/lastest_exchange_rate_view.dart';
import 'package:myan_ratex/utils/constants.dart';

/// Mock Bloc to simulate bloc behavior in tests
class MockLatestExchangeRateBloc extends Mock
    implements LatestExchangeRateBloc {}

void main() {
  late MockLatestExchangeRateBloc mockBloc;

  setUp(() {
    mockBloc = MockLatestExchangeRateBloc();
  });

  /// Helper to build the widget tree for testing, injecting the mockBloc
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
      designSize: const Size(360, 690),
      builder: (BuildContext context, _) => MaterialApp(
        home: BlocProvider<LatestExchangeRateBloc>.value(
          value: mockBloc,
          child: const LatestExchangeRateView(),
        ),
      ),
    );
  }

  group('LatestExchangeRateView Widget Tests', () {
    testWidgets(
      'displays loading indicator when state is LatestExchangeRateLoading',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _buildTestableWidget(LatestExchangeRateLoading()),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );

    testWidgets('displays loaded data when state is LatestExchangeRateLoaded', (
      WidgetTester tester,
    ) async {
      final Map<String, String> rates = <String, String>{
        'USD': '2100',
        'EUR': '2200',
      };

      await tester.pumpWidget(
        _buildTestableWidget(
          LatestExchangeRateLoaded(
            forex: ForexModel(
              timestamp: DateTime.now().millisecondsSinceEpoch.toString(),
              rates: rates,
            ),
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

    testWidgets(
      'displays error message when state is LatestExchangeRateError',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _buildTestableWidget(LatestExchangeRateError('Something went wrong')),
        );

        expect(
          find.textContaining('Error: Something went wrong'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'displays default message when state is LatestExchangeRateInitial',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _buildTestableWidget(LatestExchangeRateInitial()),
        );

        expect(find.text('No information to show'), findsOneWidget);
      },
    );

    group('Search & Filter', () {
      // Sample forex rates to be used in filtering tests
      final Map<String, String> rates = <String, String>{
        'USD': '2100',
        'EUR': '2200',
        'JPY': '15',
      };

      testWidgets('filters rates when only USD is returned', (
        WidgetTester tester,
      ) async {
        // Render widget with all rates initially
        await tester.pumpWidget(
          _buildTestableWidget(
            LatestExchangeRateLoaded(
              forex: ForexModel(timestamp: '123', rates: rates),
              filteredRates: rates,
            ),
          ),
        );

        // Verify all rates are displayed
        expect(find.text('USD'), findsOneWidget);
        expect(find.text('EUR'), findsOneWidget);
        expect(find.text('JPY'), findsOneWidget);

        // Clear previous widget tree to avoid state retention issues
        await tester.pumpWidget(Container());

        // Render widget with filtered rates (only USD)
        await tester.pumpWidget(
          _buildTestableWidget(
            LatestExchangeRateLoaded(
              forex: ForexModel(timestamp: '123', rates: rates),
              filteredRates: <String, String>{'USD': '2100'},
            ),
          ),
        );

        // Simulate typing "usd" in search box
        await tester.enterText(
          find.byKey(Key(WidgetKey.searchCurrency)),
          'usd',
        );

        // Wait for debounce/delays in UI to complete
        await tester.pump(Duration(milliseconds: 500));
        await tester.pump();

        // Verify only USD is displayed after filtering
        expect(find.text('USD'), findsOneWidget);
        expect(find.text('EUR'), findsNothing);
        expect(find.text('JPY'), findsNothing);
      });

      testWidgets('filters rates when search is empty', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          _buildTestableWidget(
            LatestExchangeRateLoaded(
              forex: ForexModel(timestamp: '123', rates: rates),
              filteredRates: rates,
            ),
          ),
        );

        // Simulate typing 'usd' first (just to check input controller)
        await tester.enterText(
          find.byKey(Key(WidgetKey.searchCurrency)),
          'usd',
        );
        await tester.pumpAndSettle();

        final TextField textField = tester.widget<TextField>(
          find.byKey(Key(WidgetKey.searchCurrency)),
        );
        final TextEditingController? controller = textField.controller;

        // Confirm input text is 'usd'
        expect(controller?.text ?? '', 'usd');

        // Now clear search box
        await tester.enterText(find.byKey(Key(WidgetKey.searchCurrency)), '');
        await tester.pumpAndSettle();

        // Should show all rates after clearing search
        expect(find.text('USD'), findsOneWidget);
        expect(find.text('EUR'), findsOneWidget);
        expect(find.text('JPY'), findsOneWidget);
      });

      testWidgets('filters rates case-insensitively', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          _buildTestableWidget(
            LatestExchangeRateLoaded(
              forex: ForexModel(timestamp: '123', rates: rates),
              filteredRates: <String, String>{'EUR': '2500'},
            ),
          ),
        );

        // Type 'eur' lowercase to test case-insensitive filtering
        await tester.enterText(
          find.byKey(Key(WidgetKey.searchCurrency)),
          'eur',
        );
        await tester.pumpAndSettle();

        final TextField textField = tester.widget<TextField>(
          find.byKey(Key(WidgetKey.searchCurrency)),
        );
        final TextEditingController? controller = textField.controller;

        expect(controller?.text ?? '', 'eur');
        expect(find.text('USD'), findsNothing);
        expect(find.text('EUR'), findsOneWidget);
        expect(find.text('JPY'), findsNothing);
      });

      testWidgets('filters rates with partial match', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          _buildTestableWidget(
            LatestExchangeRateLoaded(
              forex: ForexModel(timestamp: '123', rates: rates),
              filteredRates: <String, String>{'USD': '2200'},
            ),
          ),
        );

        // Partial search term 'us' should still match 'USD'
        await tester.enterText(find.byKey(Key(WidgetKey.searchCurrency)), 'us');
        await tester.pumpAndSettle();

        final TextField textField = tester.widget<TextField>(
          find.byKey(Key(WidgetKey.searchCurrency)),
        );
        final TextEditingController? controller = textField.controller;

        expect(controller?.text ?? '', 'us');
        expect(find.text('USD'), findsOneWidget);
        expect(find.text('EUR'), findsNothing);
        expect(find.text('JPY'), findsNothing);
      });

      testWidgets('filters rates when only JPY is returned', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          _buildTestableWidget(
            LatestExchangeRateLoaded(
              forex: ForexModel(timestamp: '123', rates: rates),
              filteredRates: <String, String>{'JPY': '15'},
            ),
          ),
        );
        await tester.pump();

        expect(find.text('JPY'), findsOneWidget);
        expect(find.text('USD'), findsNothing);
        expect(find.text('EUR'), findsNothing);
      });

      testWidgets('shows no results when filteredRates is empty', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          _buildTestableWidget(
            LatestExchangeRateLoaded(
              forex: ForexModel(timestamp: '123', rates: rates),
              filteredRates: <String, String>{},
            ),
          ),
        );
        await tester.pump();

        expect(find.textContaining('No results found'), findsOneWidget);
      });
    });
  });
}
