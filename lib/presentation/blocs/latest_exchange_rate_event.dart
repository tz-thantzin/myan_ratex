part of 'latest_exchange_rate_bloc.dart';

sealed class LatestExchangeRateEvent {
  const LatestExchangeRateEvent();
}

final class FetchLastestExchangeRate extends LatestExchangeRateEvent {
  const FetchLastestExchangeRate();
}

final class FilterExchangeRates extends LatestExchangeRateEvent {
  final String query;
  final FilterOption filterOption;
  const FilterExchangeRates(this.query, this.filterOption);
}

final class ToggleSearch extends LatestExchangeRateEvent {}
