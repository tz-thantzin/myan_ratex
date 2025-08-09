import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../utils/utils.dart';
import '../blocs/exchange_rate_bloc.dart';

class LatestExchangeRateView extends StatelessWidget {
  const LatestExchangeRateView({super.key});

  Future<void> _refresh(BuildContext context) async {
    context.read<ExchangeRateBloc>().add(LastestExchangeRateRequested());
    await Future<void>.delayed(const Duration(seconds: 1));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CBM Forex Rates',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.indigo,
      ),
      body: BlocBuilder<ExchangeRateBloc, ExchangeRateState>(
        builder: (BuildContext context, ExchangeRateState state) {
          if (state is ExchangeRateLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is LastestExchangeRateLoaded) {
            final List<MapEntry<String, String>> rates = state
                .forex
                .rates
                .entries
                .toList();
            return _buildRatesList(context, rates);
          } else if (state is ExchangeRateError) {
            return Center(
              child: Text(
                'Error: ${state.message}',
                style: TextStyle(color: Colors.indigo, fontSize: 16.sp),
              ),
            );
          }
          return Center(
            child: Text(
              'Tap the button to load exchange rates',
              style: TextStyle(fontSize: 16.sp),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRatesList(
    BuildContext context,
    List<MapEntry<String, String>> rates,
  ) {
    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: ListView.builder(
        padding: EdgeInsets.all(12.r),
        itemCount: rates.length,
        itemBuilder: (BuildContext context, int index) {
          final String currencyCode = rates[index].key;
          final String rate = rates[index].value;
          final String displayedRate = formatRate(currencyCode, rate);
          return _buildRateCard(currencyCode, displayedRate);
        },
      ),
    );
  }

  Widget _buildRateCard(String currencyCode, String displayedRate) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 6.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
      elevation: 3,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 20.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              currencyCode,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
            Text(
              displayedRate,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
