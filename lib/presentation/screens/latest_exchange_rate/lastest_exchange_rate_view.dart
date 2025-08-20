import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../utils/app_colors.dart';
import '../../../utils/constants.dart';
import '../../../utils/text_styles.dart';
import '../../../utils/utils.dart';
import '../../blocs/latest_exchange_rate_bloc.dart';
import '../../widgets/rate_card.dart';
import 'search_filter_bar.dart';

class LatestExchangeRateView extends StatelessWidget {
  const LatestExchangeRateView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final LatestExchangeRateBloc bloc = context.read<LatestExchangeRateBloc>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'CBM Forex Rates',
          style: AppTextStyles.appTitle.copyWith(color: AppColors.white),
        ),
        backgroundColor: AppColors.indigo,
        centerTitle: true,
      ),
      body: CustomScrollView(
        slivers: <Widget>[
          SliverPersistentHeader(
            delegate: SearchHeaderSliver(
              onSearchChanged: (String query, FilterOption filterOption) =>
                  bloc.add(FilterExchangeRates(query, filterOption)),
            ),
          ),

          // Only rebuild date label when timestamp changes
          BlocSelector<LatestExchangeRateBloc, LatestExchangeRateState, String>(
            selector: (LatestExchangeRateState state) =>
                state is LatestExchangeRateLoaded
                ? formatTimestamp(state.forex.timestamp)
                : '',
            builder: (_, String formattedDate) {
              return formattedDate.isEmpty
                  ? const SliverToBoxAdapter(child: SizedBox.shrink())
                  : RateResultDate(formattedDate);
            },
          ),

          // Map each state to its sliver
          BlocBuilder<LatestExchangeRateBloc, LatestExchangeRateState>(
            builder: (BuildContext context, LatestExchangeRateState state) {
              if (state is LatestExchangeRateLoading) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (state is LatestExchangeRateError) {
                return SliverFillRemaining(
                  child: Center(
                    child: Text(
                      'System Error\nPlease Try Again Later',
                      style: TextStyle(color: Colors.red, fontSize: 16.sp),
                    ),
                  ),
                );
              }

              if (state is LatestExchangeRateLoaded) {
                final List<MapEntry<String, String>> rates = state
                    .filteredRates
                    .entries
                    .toList();
                if (rates.isEmpty) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Text(
                        'No information to show',
                        style: TextStyle(fontSize: 16.sp),
                      ),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate((
                    BuildContext context,
                    int index,
                  ) {
                    final MapEntry<String, String> entry = rates[index];
                    final String displayed = formatRate(entry.key, entry.value);
                    return RateCard(currency: entry.key, rate: displayed);
                  }, childCount: rates.length),
                );
              }

              return const SliverFillRemaining(
                child: Center(child: Text('No information to show')),
              );
            },
          ),
        ],
      ),
    );
  }
}

class SearchHeaderSliver extends SliverPersistentHeaderDelegate {
  final void Function(String, FilterOption) onSearchChanged;

  SearchHeaderSliver({required this.onSearchChanged});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    return Container(
      color: AppColors.indigo,
      child: SearchFilterBar(onSearchChanged: onSearchChanged),
    );
  }

  @override
  double get maxExtent => 156.h;

  @override
  double get minExtent => 0;

  @override
  bool shouldRebuild(covariant SearchHeaderSliver old) => false;
}

class RateResultDate extends StatelessWidget {
  final String formattedDate;
  const RateResultDate(this.formattedDate, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.all(12.r),
        child: Text(
          'Rates as of: $formattedDate',
          style: AppTextStyles.dateLabel,
        ),
      ),
    );
  }
}
