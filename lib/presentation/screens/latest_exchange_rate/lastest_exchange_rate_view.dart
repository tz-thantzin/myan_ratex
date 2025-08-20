import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../utils/app_colors.dart';
import '../../../utils/constants.dart';
import '../../../utils/text_styles.dart';
import '../../../utils/utils.dart';
import '../../blocs/latest_exchange_rate_bloc.dart';
import '../../widgets/rate_card.dart';
import 'filter_view.dart';

class LatestExchangeRateView extends StatefulWidget {
  const LatestExchangeRateView({super.key});

  @override
  State<LatestExchangeRateView> createState() => _LatestExchangeRateViewState();
}

class _LatestExchangeRateViewState extends State<LatestExchangeRateView>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late final AnimationController _animController;
  late final Animation<Offset> _slideIn;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideIn = Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _animController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LatestExchangeRateBloc bloc = context.read<LatestExchangeRateBloc>();

    return BlocListener<LatestExchangeRateBloc, LatestExchangeRateState>(
      listener: (BuildContext context, LatestExchangeRateState state) {
        if (state is LatestExchangeRateLoaded) {
          if (state.isSearching) {
            _animController.forward();
          } else {
            _animController.reverse();
          }
        }
      },
      child: BlocBuilder<LatestExchangeRateBloc, LatestExchangeRateState>(
        builder: (BuildContext context, LatestExchangeRateState state) {
          final bool isSearching = state is LatestExchangeRateLoaded
              ? state.isSearching
              : false;
          final FilterOption filterOption = state is LatestExchangeRateLoaded
              ? state.selectedFilter
              : FilterOption.none;

          return Scaffold(
            appBar: AppBar(
              title: Stack(
                children: <Widget>[
                  Visibility(
                    visible: !isSearching,
                    child: Text(
                      'CBM Forex Rates',
                      style: AppTextStyles.appTitle.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),

                  Visibility(
                    visible: isSearching,
                    child: SlideTransition(
                      position: _slideIn,
                      child: Center(
                        child: SizedBox(
                          height: 36.h,
                          child: TextField(
                            key: Key(WidgetKey.searchCurrency),
                            controller: _searchController,
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 14.sp,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 8.h,
                              ),
                              hintText: 'Search currency',
                              hintStyle: TextStyle(
                                color: Colors.black38,
                                fontSize: 14.sp,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            onChanged: (String value) => bloc.add(
                              FilterExchangeRates(value, filterOption),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                IconButton(
                  onPressed: () =>
                      openFilterMenu(context, _searchController.text),
                  icon: Icon(Icons.filter_list_outlined, color: Colors.white),
                ),
                IconButton(
                  icon: Icon(
                    isSearching ? Icons.close : Icons.search,
                    color: Colors.white,
                  ),
                  onPressed: () => bloc.add(ToggleSearch()),
                ),
              ],
              backgroundColor: AppColors.indigo,
              centerTitle: true,
            ),
            body: CustomScrollView(
              slivers: <Widget>[
                // Only rebuild date label when timestamp changes
                BlocSelector<
                  LatestExchangeRateBloc,
                  LatestExchangeRateState,
                  String
                >(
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
                  builder:
                      (BuildContext context, LatestExchangeRateState state) {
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
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 16.sp,
                                ),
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
                              final MapEntry<String, String> entry =
                                  rates[index];
                              final String displayed = formatRate(
                                entry.key,
                                entry.value,
                              );
                              return RateCard(
                                currency: entry.key,
                                rate: displayed,
                              );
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
        },
      ),
    );
  }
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
