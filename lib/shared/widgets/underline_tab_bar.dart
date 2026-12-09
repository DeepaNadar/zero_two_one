import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class UnderlineTabBar extends StatelessWidget {
  const UnderlineTabBar({
    super.key,
    required this.labels,
    this.scrollable = false,
  });

  final List<String> labels;
  final bool scrollable;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    child: TabBar(
      isScrollable: scrollable,
      tabAlignment: scrollable ? TabAlignment.start : TabAlignment.fill,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      dividerColor: AppColors.divider,
      labelColor: AppColors.accent,
      unselectedLabelColor: AppColors.textSecondary,
      indicatorColor: AppColors.accent,
      tabs: [for (final label in labels) Tab(text: label)],
    ),
  );
}
