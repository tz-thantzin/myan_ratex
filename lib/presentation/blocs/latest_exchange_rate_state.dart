part of 'latest_exchange_rate_bloc.dart';

sealed class LatestExchangeRateState {
  const LatestExchangeRateState();
}

class LatestExchangeRateInitial extends LatestExchangeRateState {}

class LatestExchangeRateLoading extends LatestExchangeRateState {}

class LatestExchangeRateLoaded extends LatestExchangeRateState {
  final Forex forex;
  final Map<String, String> filteredRates;

  LatestExchangeRateLoaded({required this.forex, required this.filteredRates});

  LatestExchangeRateLoaded copyWith({
    Forex? forex,
    Map<String, String>? filteredRates,
  }) {
    return LatestExchangeRateLoaded(
      forex: forex ?? this.forex,
      filteredRates: filteredRates ?? this.filteredRates,
    );
  }
}

class LatestExchangeRateError extends LatestExchangeRateState {
  final String message;
  LatestExchangeRateError(this.message);
}
