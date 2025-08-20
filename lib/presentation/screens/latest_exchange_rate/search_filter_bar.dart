import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../utils/constants.dart';

class SearchFilterBar extends StatefulWidget {
  final void Function(String query, FilterOption filter) onSearchChanged;

  const SearchFilterBar({required this.onSearchChanged, super.key});

  @override
  State<SearchFilterBar> createState() => _SearchFilterBarState();
}

class _SearchFilterBarState extends State<SearchFilterBar> {
  final TextEditingController _searchController = TextEditingController();
  FilterOption _selectedFilter = FilterOption.none;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(12.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            key: Key(WidgetKey.searchCurrency),
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search currency...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            onChanged: (String value) =>
                widget.onSearchChanged(value, _selectedFilter),
          ),
          SizedBox(height: 8.h),
          DropdownButtonFormField<FilterOption>(
            value: _selectedFilter,
            items: FilterOption.values.map((FilterOption option) {
              return DropdownMenuItem<FilterOption>(
                value: option,
                child: Text(option.name),
              );
            }).toList(),
            onChanged: (FilterOption? value) {
              setState(() => _selectedFilter = value!);
              widget.onSearchChanged(_searchController.text, _selectedFilter);
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
