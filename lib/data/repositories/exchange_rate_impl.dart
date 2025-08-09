import '../../domain/repositories/exchange_rate_repository.dart';
import '../data_sources/exchange_rate_datasource.dart';
import '../models/forex_model.dart';

class ExchangeRateImpl implements ExchangeRateRepository {
  final ExchangeRateDatasource exchangeRateDatasource;

  ExchangeRateImpl(this.exchangeRateDatasource);

  @override
  Future<ForexModel> getLatestRates() =>
      exchangeRateDatasource.fetchLatestExchangeRate();

  @override
  void dispose() => exchangeRateDatasource.close();
}
