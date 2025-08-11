// search_filter_bar_test.dart
//
// This widget test covers the SearchFilterBar widget.
// It checks:
// 1. Search text input triggers callback with correct parameters.
// 2. Filter dropdown selection triggers callback with correct parameters.
// 3. Both search + filter combined update the callback.
// 4. UI elements render correctly.

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myan_ratex/presentation/screens/latest_exchange_rate/search_filter_bar.dart';
import 'package:myan_ratex/utils/constants.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SearchFilterBar Widget Tests', () {
    late String receivedQuery;
    late FilterOption receivedFilter;

    Widget createTestWidget() {
      return ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (_, __) {
          return MaterialApp(
            home: Scaffold(
              body: SearchFilterBar(
                onSearchChanged: (String query, FilterOption filter) {
                  receivedQuery = query;
                  receivedFilter = filter;
                },
              ),
            ),
          );
        },
      );
    }

    setUp(() {
      receivedQuery = '';
      receivedFilter = FilterOption.none;
    });

    testWidgets(
      '1. Search text input should trigger callback with correct query and default filter',
      (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Type into the search field
        await tester.enterText(
          find.byKey(Key(WidgetKey.searchCurrency)),
          'USD',
        );
        await tester.pumpAndSettle();

        // Verify callback received correct values
        expect(receivedQuery, equals('USD'));
        expect(receivedFilter, equals(FilterOption.none));
      },
    );

    testWidgets(
      '2. Selecting a filter should trigger callback with current query and new filter',
      (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Open the dropdown
        await tester.tap(find.byType(DropdownButtonFormField<FilterOption>));
        await tester.pumpAndSettle();

        // Select the "alphabetical" filter
        await tester.tap(find.text(FilterOption.alphabetical.name).last);
        await tester.pumpAndSettle();

        // Verify callback received correct values
        expect(receivedQuery, equals(''));
        expect(receivedFilter, equals(FilterOption.alphabetical));
      },
    );

    testWidgets(
      '3. Typing search and then selecting filter should trigger callback with combined values',
      (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Type into the search field
        await tester.enterText(
          find.byKey(Key(WidgetKey.searchCurrency)),
          'JPY',
        );
        await tester.pumpAndSettle();

        // Select the "highest" filter
        await tester.tap(find.byType(DropdownButtonFormField<FilterOption>));
        await tester.pumpAndSettle();
        await tester.tap(find.text(FilterOption.highestRate.name).last);
        await tester.pumpAndSettle();

        // Verify that the latest callback has both query and filter
        expect(receivedQuery, equals('JPY'));
        expect(receivedFilter, equals(FilterOption.highestRate));
      },
    );

    testWidgets(
      '4. UI elements should be present: TextField and DropdownButtonFormField',
      (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Verify the search input exists
        expect(find.byKey(Key(WidgetKey.searchCurrency)), findsOneWidget);

        // Verify the dropdown exists
        expect(
          find.byType(DropdownButtonFormField<FilterOption>),
          findsOneWidget,
        );

        // Verify that all filter options appear when dropdown is opened
        await tester.tap(find.byType(DropdownButtonFormField<FilterOption>));
        await tester.pumpAndSettle();

        for (final FilterOption option in FilterOption.values) {
          expect(find.text(option.name), findsWidgets);
        }
      },
    );
  });
}
