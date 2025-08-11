import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../utils/constants.dart';
import '../../../utils/utils.dart';
import '../../blocs/latest_exchange_rate_bloc.dart';
import 'search_filter_bar.dart';

class LatestExchangeRateView extends StatelessWidget {
  const LatestExchangeRateView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<LatestExchangeRateBloc, LatestExchangeRateState>(
        builder: (BuildContext context, LatestExchangeRateState state) {
          List<MapEntry<String, String>> rates = <MapEntry<String, String>>[];
          String formattedDate = '';

          if (state is LatestExchangeRateLoaded) {
            rates = state.filteredRates.entries.toList();
            formattedDate = formatTimestamp(state.forex.timestamp);
          }

          return CustomScrollView(
            slivers: <Widget>[
              SliverAppBar(
                title: const Text(
                  'CBM Forex Rates',
                  style: TextStyle(color: Colors.white),
                ),
                floating: true,
                snap: true,
                backgroundColor: Colors.indigo,
                bottom: PreferredSize(
                  preferredSize: Size.fromHeight(120.h),
                  child: SearchFilterBar(
                    onSearchChanged: (String query, FilterOption filter) {
                      context.read<LatestExchangeRateBloc>().add(
                        FilterExchangeRates(query, filter),
                      );
                    },
                  ),
                ),
              ),

              if (state is LatestExchangeRateLoaded)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(12.r),
                    child: Text(
                      'Rates as of: $formattedDate',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.indigo,
                      ),
                    ),
                  ),
                ),

              if (state is LatestExchangeRateLoading)
                SliverFillRemaining(
                  child: const Center(child: CircularProgressIndicator()),
                )
              else if (state is LatestExchangeRateLoaded) ...<Widget>[
                if (rates.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Text(
                        'No results found',
                        style: TextStyle(fontSize: 16.sp),
                      ),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate((
                      BuildContext context,
                      int index,
                    ) {
                      final String currencyCode = rates[index].key;
                      final String rate = rates[index].value;
                      final String displayedRate = formatRate(
                        currencyCode,
                        rate,
                      );
                      return _buildRateCard(currencyCode, displayedRate);
                    }, childCount: rates.length),
                  ),
              ] else if (state is LatestExchangeRateError)
                SliverFillRemaining(
                  child: Center(
                    child: Text(
                      'Error: ${state.message}',
                      style: TextStyle(color: Colors.red, fontSize: 16.sp),
                    ),
                  ),
                )
              else
                SliverFillRemaining(
                  child: const Center(child: Text('No information to show')),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRateCard(String currencyCode, String displayedRate) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 6.h, horizontal: 12.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
      elevation: 3,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 20.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              currencyCode,
              key: Key('currency_code_$currencyCode'),
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
            Text(
              displayedRate,
              key: Key('currency_rate_$currencyCode'),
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
