import 'constants.dart';

String formatRate(String currencyCode, String rate) {
  double rateValue = double.tryParse(rate) ?? 0;
  if (Constants.divideBy100Currencies.contains(currencyCode)) {
    rateValue /= 100;
  }
  return rateValue.toStringAsFixed(2);
}
