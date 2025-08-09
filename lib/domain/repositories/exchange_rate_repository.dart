import '../entities/forex.dart';

abstract class ExchangeRateRepository {
  Future<Forex> getLatestRates();
  void dispose();
}
