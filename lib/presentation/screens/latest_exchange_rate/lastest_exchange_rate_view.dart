import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../utils/constants.dart';
import '../../../utils/utils.dart';
import '../../blocs/latest_exchange_rate_bloc.dart';

class LatestExchangeRateView extends StatelessWidget {
  const LatestExchangeRateView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController searchController = TextEditingController();
    FilterOption selectedFilter = FilterOption.none;

    void _applyFilter() {
      context.read<LatestExchangeRateBloc>().add(
        FilterExchangeRates(searchController.text, selectedFilter),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CBM Forex Rates',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.indigo,
      ),
      body: BlocBuilder<LatestExchangeRateBloc, LatestExchangeRateState>(
        builder: (BuildContext context, LatestExchangeRateState state) {
          if (state is LatestExchangeRateLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is LatestExchangeRateLoaded) {
            final List<MapEntry<String, String>> rates = state
                .filteredRates
                .entries
                .toList();
            final String formattedDate = formatTimestamp(state.forex.timestamp);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  child: Text(
                    'Rates as of: $formattedDate',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.indigo,
                    ),
                  ),
                ),
                // Search bar
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 4.h,
                  ),
                  child: TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: 'Search currency...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    onChanged: (_) => _applyFilter(),
                  ),
                ),
                // Filter dropdown
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 4.h,
                  ),
                  child: DropdownButtonFormField<FilterOption>(
                    value: selectedFilter,
                    items: <DropdownMenuItem<FilterOption>>[
                      DropdownMenuItem<FilterOption>(
                        value: FilterOption.none,
                        child: Text(
                          FilterOption.none.name,
                          style: TextStyle(fontSize: 16.sp),
                        ),
                      ),
                      DropdownMenuItem<FilterOption>(
                        value: FilterOption.alphabetical,
                        child: Text(
                          FilterOption.alphabetical.name,
                          style: TextStyle(fontSize: 16.sp),
                        ),
                      ),
                      DropdownMenuItem<FilterOption>(
                        value: FilterOption.highestRate,
                        child: Text(
                          FilterOption.highestRate.name,
                          style: TextStyle(fontSize: 16.sp),
                        ),
                      ),
                      DropdownMenuItem<FilterOption>(
                        value: FilterOption.lowestRate,
                        child: Text(
                          FilterOption.lowestRate.name,
                          style: TextStyle(fontSize: 16.sp),
                        ),
                      ),
                    ],
                    onChanged: (FilterOption? value) {
                      selectedFilter = value!;
                      _applyFilter();
                    },
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ),
                Expanded(child: _buildRatesList(context, rates)),
              ],
            );
          } else if (state is LatestExchangeRateError) {
            return Center(
              child: Text(
                'Error: ${state.message}',
                style: TextStyle(color: Colors.indigo, fontSize: 16.sp),
              ),
            );
          }
          return const Center(child: Text('No information to show'));
        },
      ),
    );
  }

  Widget _buildRatesList(
    BuildContext context,
    List<MapEntry<String, String>> rates,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<LatestExchangeRateBloc>().add(FetchLastestExchangeRate());
      },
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
