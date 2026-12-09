import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class MpinIndicators extends StatelessWidget {
  const MpinIndicators({super.key, required this.entered});

  final int entered;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$entered of ${AppConstants.mpinLength} MPIN digits entered',
    liveRegion: true,
    child: Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.sm,
      children: [
        for (var i = 0; i < AppConstants.mpinLength; i++)
          Container(
            width: 36,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(
                color: i <= entered ? AppColors.accent : AppColors.divider,
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: i < entered
                ? const Icon(Icons.circle, color: AppColors.accent, size: 8)
                : null,
          ),
      ],
    ),
  );
}
