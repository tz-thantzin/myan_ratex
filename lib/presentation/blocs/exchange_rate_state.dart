part of 'exchange_rate_bloc.dart';

sealed class ExchangeRateState {
  const ExchangeRateState();
}

class ExchangeRateInitial extends ExchangeRateState {}

class ExchangeRateLoading extends ExchangeRateState {}

class LastestExchangeRateLoaded extends ExchangeRateState {
  final Forex forex;

  LastestExchangeRateLoaded(this.forex);
}

class ExchangeRateError extends ExchangeRateState {
  final String message;

  ExchangeRateError(this.message);
}
