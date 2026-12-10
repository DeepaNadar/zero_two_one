import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

class WatchlistDragHandle extends StatelessWidget {
  const WatchlistDragHandle({
    super.key,
    required this.index,
    required this.label,
  });

  final int index;
  final String label;

  @override
  Widget build(BuildContext context) => ReorderableDragStartListener(
    index: index,
    child: Tooltip(
      message: label,
      child: const SizedBox.square(
        dimension: AppSpacing.tapTarget,
        child: Icon(
          Icons.drag_indicator,
          color: AppColors.textSecondary,
          size: 20,
        ),
      ),
    ),
  );
}
