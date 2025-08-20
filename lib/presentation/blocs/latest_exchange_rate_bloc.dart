import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/forex.dart';
import '../../domain/usecases/exchange_rate_usecase.dart';
import '../../utils/constants.dart';

part 'latest_exchange_rate_event.dart';
part 'latest_exchange_rate_state.dart';

class LatestExchangeRateBloc
    extends Bloc<LatestExchangeRateEvent, LatestExchangeRateState> {
  final LatestExchangeRateUseCase _latestExchangeRateUseCase;
  Map<String, String> _allRates = <String, String>{};

  LatestExchangeRateBloc({
    required LatestExchangeRateUseCase latestExchangeRateUseCase,
  }) : _latestExchangeRateUseCase = latestExchangeRateUseCase,
       super(LatestExchangeRateInitial()) {
    on<FetchLastestExchangeRate>(_onFetchLatestExchangeRate);
    on<FilterExchangeRates>(_onFilterExchangeRates);
    on<ToggleSearch>(_onToggleSearch);
  }

  Future<void> _onFetchLatestExchangeRate(
    FetchLastestExchangeRate event,
    Emitter<LatestExchangeRateState> emit,
  ) async {
    emit(LatestExchangeRateLoading());
    try {
      final Forex forex = await _latestExchangeRateUseCase.getLatestRates();
      _allRates = <String, String>{...forex.rates}; // Clone to avoid mutation
      emit(LatestExchangeRateLoaded(forex: forex, filteredRates: _allRates));
    } catch (e) {
      emit(LatestExchangeRateError(e.toString()));
    }
  }

  void _onFilterExchangeRates(
    FilterExchangeRates event,
    Emitter<LatestExchangeRateState> emit,
  ) {
    if (state is LatestExchangeRateLoaded) {
      final LatestExchangeRateLoaded currentState =
          state as LatestExchangeRateLoaded;
      final String query = event.query.toLowerCase();

      // Search
      List<MapEntry<String, String>> filtered = _allRates.entries
          .where(
            (MapEntry<String, String> entry) =>
                entry.key.toLowerCase().contains(query) ||
                entry.value.toLowerCase().contains(query),
          )
          .toList();

      // Filter
      switch (event.filterOption) {
        case FilterOption.alphabetical:
          filtered.sort(
            (MapEntry<String, String> a, MapEntry<String, String> b) =>
                a.key.compareTo(b.key),
          );
          break;
        case FilterOption.highestRate:
          filtered.sort(
            (MapEntry<String, String> a, MapEntry<String, String> b) =>
                double.parse(b.value).compareTo(double.parse(a.value)),
          );
          break;
        case FilterOption.lowestRate:
          filtered.sort(
            (MapEntry<String, String> a, MapEntry<String, String> b) =>
                double.parse(a.value).compareTo(double.parse(b.value)),
          );
          break;
        case FilterOption.none:
          break;
      }

      // Emit updated state with filtered list
      emit(
        currentState.copyWith(
          filteredRates: Map<String, String>.fromEntries(filtered),
          selectedFilter: event.filterOption,
        ),
      );
    }
  }

  void _onToggleSearch(
    ToggleSearch event,
    Emitter<LatestExchangeRateState> emit,
  ) {
    final LatestExchangeRateState current = state;
    if (current is LatestExchangeRateLoaded) {
      emit(current.copyWith(isSearching: !current.isSearching));
    }
  }
}
