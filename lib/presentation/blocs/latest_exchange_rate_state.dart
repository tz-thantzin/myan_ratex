part of 'latest_exchange_rate_bloc.dart';

sealed class LatestExchangeRateState {
  const LatestExchangeRateState();
}

class LatestExchangeRateInitial extends LatestExchangeRateState {}

class LatestExchangeRateLoading extends LatestExchangeRateState {}

class LatestExchangeRateLoaded extends LatestExchangeRateState {
  final Forex forex;
  final Map<String, String> filteredRates;
  final bool isSearching;
  final FilterOption selectedFilter;
  LatestExchangeRateLoaded({
    required this.forex,
    required this.filteredRates,
    this.isSearching = false,
    this.selectedFilter = FilterOption.none,
  });

  LatestExchangeRateLoaded copyWith({
    Forex? forex,
    Map<String, String>? filteredRates,
    bool? isSearching,
    FilterOption? selectedFilter,
  }) {
    return LatestExchangeRateLoaded(
      forex: forex ?? this.forex,
      filteredRates: filteredRates ?? this.filteredRates,
      isSearching: isSearching ?? this.isSearching,
      selectedFilter: selectedFilter ?? this.selectedFilter,
    );
  }
}

class LatestExchangeRateError extends LatestExchangeRateState {
  final String message;
  LatestExchangeRateError(this.message);
}
