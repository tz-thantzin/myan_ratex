import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../utils/app_colors.dart';
import '../../../utils/constants.dart';
import '../../blocs/latest_exchange_rate_bloc.dart';

const Map<FilterOption, IconData> _optionIcons = {
  FilterOption.none: Icons.clear,
  FilterOption.alphabetical: Icons.sort_by_alpha,
  FilterOption.highestRate: Icons.trending_up,
  FilterOption.lowestRate: Icons.trending_down,
};

const Map<FilterOption, String> _optionLabels = {
  FilterOption.none: 'None',
  FilterOption.alphabetical: 'Alphabetical',
  FilterOption.highestRate: 'Highest Rate',
  FilterOption.lowestRate: 'Lowest Rate',
};

Future<void> openFilterMenu(BuildContext context, String query) async {
  final LatestExchangeRateBloc bloc = context.read<LatestExchangeRateBloc>();

  final FilterOption? chosen = await showModalBottomSheet<FilterOption>(
    context: context,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
    ),
    builder: (BuildContext context) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: FilterOption.values.map((opt) {
              return ListTile(
                leading: Icon(_optionIcons[opt], color: AppColors.indigo),
                title: Text(
                  _optionLabels[opt]!,
                  style: TextStyle(fontSize: 18.sp),
                ),
                onTap: () => Navigator.of(context).pop(opt),
                contentPadding: EdgeInsets.zero,
              );
            }).toList(),
          ),
        ),
      );
    },
  );

  if (chosen != null) {
    bloc.add(FilterExchangeRates(query, chosen));
  }
}
