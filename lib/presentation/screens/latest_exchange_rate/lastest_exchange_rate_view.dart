import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../utils/app_colors.dart';
import '../../../utils/constants.dart';
import '../../../utils/text_styles.dart';
import '../../../utils/utils.dart';
import '../../blocs/latest_exchange_rate_bloc.dart';
import '../../widgets/rate_card.dart';
import '../../widgets/rate_loading.dart';
import 'filter_view.dart';

class LatestExchangeRateView extends StatefulWidget {
  const LatestExchangeRateView({Key? key}) : super(key: key);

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
      listener: (_, LatestExchangeRateState state) {
        if (state is LatestExchangeRateLoaded) {
          state.isSearching
              ? _animController.forward()
              : _animController.reverse();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: _AppBarTitle(
            bloc: bloc,
            slideIn: _slideIn,
            searchController: _searchController,
          ),
          backgroundColor: AppColors.indigo,
          centerTitle: false,
          actions: <Widget>[
            IconButton(
              icon: const Icon(
                Icons.filter_list_outlined,
                color: AppColors.white,
              ),
              onPressed: () => openFilterMenu(context, _searchController.text),
            ),
            IconButton(
              icon: Icon(
                bloc.state is LatestExchangeRateLoaded &&
                        (bloc.state as LatestExchangeRateLoaded).isSearching
                    ? Icons.close
                    : Icons.search,
                color: AppColors.white,
              ),
              onPressed: () => bloc.add(ToggleSearch()),
            ),
          ],
        ),
        body: BlocBuilder<LatestExchangeRateBloc, LatestExchangeRateState>(
          builder: (_, LatestExchangeRateState state) {
            if (state is LatestExchangeRateLoading) {
              return const _LoadingView();
            } else if (state is LatestExchangeRateError) {
              return const _ErrorView();
            } else if (state is LatestExchangeRateLoaded) {
              return _RatesListView(state: state);
            } else {
              return const _EmptyView();
            }
          },
        ),
      ),
    );
  }
}

// AppBar title with search field
class _AppBarTitle extends StatelessWidget {
  const _AppBarTitle({
    required this.bloc,
    required this.slideIn,
    required this.searchController,
  });

  final LatestExchangeRateBloc bloc;
  final Animation<Offset> slideIn;
  final TextEditingController searchController;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<LatestExchangeRateBloc, LatestExchangeRateState, bool>(
      selector: (LatestExchangeRateState state) =>
          state is LatestExchangeRateLoaded && state.isSearching,
      builder: (BuildContext context, bool isSearching) {
        final FilterOption filter = bloc.state is LatestExchangeRateLoaded
            ? (bloc.state as LatestExchangeRateLoaded).selectedFilter
            : FilterOption.none;
        return Stack(
          children: <Widget>[
            Opacity(
              opacity: 0.8,
              child: Text(
                'CBM Forex Rates',
                style: AppTextStyles.appTitle.copyWith(color: AppColors.white),
              ),
            ),
            if (isSearching)
              SlideTransition(
                position: slideIn,
                child: Center(
                  child: SizedBox(
                    height: 36.h,
                    child: TextField(
                      key: const Key(WidgetKey.searchCurrency),
                      controller: searchController,
                      textAlignVertical: TextAlignVertical.center,
                      style: TextStyle(
                        color: AppColors.grey1200,
                        fontSize: 14.sp,
                      ),
                      decoration: InputDecoration(
                        isDense: true,

                        suffixIcon: IconButton(
                          onPressed: () {
                            searchController.clear();

                            bloc.add(FilterExchangeRates('', filter));
                          },
                          padding: EdgeInsets.zero,
                          constraints: BoxConstraints(
                            minWidth: 32.r,
                            minHeight: 32.r,
                          ),
                          icon: Icon(
                            Icons.delete_forever_outlined,
                            size: 20.r,
                            color: AppColors.grey400,
                          ),
                        ),

                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 0,
                        ),

                        hintText: 'Search currency',
                        hintStyle: TextStyle(
                          color: AppColors.black1000,
                          fontSize: 14.sp,
                        ),
                        filled: true,
                        fillColor: AppColors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (String value) {
                        bloc.add(FilterExchangeRates(value, filter));
                      },
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// Loading view
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CyclingCurrencyArc());
  }
}

// Error view
class _ErrorView extends StatelessWidget {
  const _ErrorView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'System Error\nPlease Try Again Later',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.red, fontSize: 16.sp),
      ),
    );
  }
}

// Empty fallback view
class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('No information to show'));
  }
}

// Main list view for loaded state
class _RatesListView extends StatelessWidget {
  const _RatesListView({required this.state});

  final LatestExchangeRateLoaded state;

  @override
  Widget build(BuildContext context) {
    final String formattedDate = formatTimestamp(state.forex.timestamp);
    final List<MapEntry<String, String>> rates = state.filteredRates.entries
        .toList();

    if (rates.isEmpty) {
      return const _EmptyView();
    }

    return Column(
      children: <Widget>[
        if (formattedDate.isNotEmpty)
          Padding(
            padding: EdgeInsets.all(12.r),
            child: Text(
              'Rates as of: $formattedDate',
              style: AppTextStyles.dateLabel,
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(vertical: 4.h),
            itemCount: rates.length,
            itemBuilder: (_, int index) {
              final MapEntry<String, String> entry = rates[index];
              final String displayed = formatRate(entry.key, entry.value);
              return RateCard(currency: entry.key, rate: displayed);
            },
          ),
        ),
      ],
    );
  }
}
