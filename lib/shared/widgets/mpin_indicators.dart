import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

class MpinIndicators extends StatelessWidget {
  const MpinIndicators({super.key, required this.entered});

  final int entered;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$entered of ${AppConstants.mpinLength} MPIN digits entered',
    liveRegion: true,
    child: Wrap(
      alignment: WrapAlignment.center,
      spacing: 20,
      children: [
        for (var i = 0; i < AppConstants.mpinLength; i++)
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < entered ? AppColors.textPrimary : Colors.transparent,
              border: Border.all(color: AppColors.textPrimary, width: 1.5),
            ),
          ),
      ],
    ),
  );
}
