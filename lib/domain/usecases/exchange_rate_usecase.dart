import '../entities/forex.dart';
import '../repositories/exchange_rate_repository.dart';

class ExchangeRateUseCase {
  final ExchangeRateRepository repository;

  ExchangeRateUseCase(this.repository);

  Future<Forex> getLatestRates() => repository.getLatestRates();
  void dispose() => repository.getLatestRates();
}
