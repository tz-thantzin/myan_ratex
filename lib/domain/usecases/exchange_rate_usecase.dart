import '../entities/forex.dart';
import '../repositories/exchange_rate_repository.dart';

class LatestExchangeRateUseCase {
  final ExchangeRateRepository repository;

  LatestExchangeRateUseCase(this.repository);

  Future<Forex> getLatestRates() => repository.getLatestRates();
  void dispose() => repository.getLatestRates();
}
