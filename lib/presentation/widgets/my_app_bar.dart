import 'package:flutter/material.dart';

import '../../utils/text_styles.dart';
import '../../utils/themes.dart';

class MyAppBar extends StatelessWidget {
  const MyAppBar(this.title, {Key? key}) : super(key: key);
  final String title;
  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      title: Text(title, style: AppTextStyles.appTitle),
      pinned: true,
      backgroundColor: AppColors.indigo,
    );
  }
}
