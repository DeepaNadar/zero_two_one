import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class QuoteListHeader extends StatelessWidget {
  const QuoteListHeader({
    super.key,
    this.trailingWidth = 0,
    this.leadingLabel = 'Symbol',
    this.valueLabel = 'LTP / Day change',
  });

  final double trailingWidth;
  final String leadingLabel;
  final String valueLabel;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.background,
      border: Border(bottom: BorderSide(color: AppColors.divider)),
    ),
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md + trailingWidth,
        AppSpacing.sm,
      ),
      child: DefaultTextStyle(
        style: Theme.of(context).textTheme.labelMedium!.copyWith(
          color: AppColors.textSecondaryOnBackground,
        ),
        child: Row(
          children: [
            Expanded(child: Text(leadingLabel)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(valueLabel, textAlign: TextAlign.end)),
          ],
        ),
      ),
    ),
  );
}
