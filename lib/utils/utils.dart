import 'package:intl/intl.dart';

import 'constants.dart';

String formatRate(String currencyCode, String rate) {
  double rateValue = double.tryParse(rate) ?? 0;
  if (Constants.divideBy100Currencies.contains(currencyCode)) {
    rateValue /= 100;
  }
  return rateValue.toStringAsFixed(2);
}

String formatTimestamp(String timestamp) {
  try {
    final int millisecond = int.parse(timestamp);
    final DateTime dt = DateTime.fromMillisecondsSinceEpoch(millisecond * 1000);
    return DateFormat('dd/MM/yyyy').format(dt);
  } catch (e) {
    return timestamp;
  }
}
