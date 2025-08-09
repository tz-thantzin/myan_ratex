part of 'exchange_rate_bloc.dart';

sealed class ExchangeRateEvent {
  const ExchangeRateEvent();
}

final class LastestExchangeRateRequested extends ExchangeRateEvent {
  const LastestExchangeRateRequested();
}
