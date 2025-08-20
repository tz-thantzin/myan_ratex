import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../utils/text_styles.dart';

class RateCard extends StatelessWidget {
  final String currency;
  final String rate;

  const RateCard({required this.currency, required this.rate, Key? key})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 6.h, horizontal: 12.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 20.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Row(
              children: [
                CountryFlag.fromCurrencyCode(
                  currency,
                  shape: const RoundedRectangle(2),
                  width: 30.w,
                  // maintain 3:2 aspect ratio
                  height: 30.w / (3 / 2),
                ),
                SizedBox(width: 8.w),
                Text(currency, style: AppTextStyles.currencyCode),
              ],
            ),
            Text(rate, style: AppTextStyles.currencyValue),
          ],
        ),
      ),
    );
  }
}
