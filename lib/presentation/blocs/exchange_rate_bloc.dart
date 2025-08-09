import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/forex.dart';
import '../../domain/usecases/exchange_rate_usecase.dart';

part 'exchange_rate_event.dart';
part 'exchange_rate_state.dart';

class ExchangeRateBloc extends Bloc<ExchangeRateEvent, ExchangeRateState> {
  final ExchangeRateUseCase _exchangeRateUseCase;

  ExchangeRateBloc({required ExchangeRateUseCase exchangeRateUseCase})
    : _exchangeRateUseCase = exchangeRateUseCase,
      super(ExchangeRateInitial()) {
    on<LastestExchangeRateRequested>(_onLastestExchangeRateRequested);
  }

  Future<void> _onLastestExchangeRateRequested(
    LastestExchangeRateRequested event,
    Emitter<ExchangeRateState> emit,
  ) async {
    emit(ExchangeRateLoading());
    try {
      final Forex forex = await _exchangeRateUseCase.getLatestRates();
      emit(LastestExchangeRateLoaded(forex));
    } catch (e) {
      emit(ExchangeRateError(e.toString()));
    }
  }
}
