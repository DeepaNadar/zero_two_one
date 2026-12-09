import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

class NumericKeypad extends StatelessWidget {
  const NumericKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
  });

  final ValueChanged<int>? onDigit;
  final VoidCallback? onBackspace;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.titleLarge?.merge(AppTypography.financial);
    Widget digit(int value) => Expanded(
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          padding: EdgeInsets.zero,
        ),
        onPressed: onDigit == null ? null : () => onDigit!(value),
        child: Text('$value', style: style),
      ),
    );

    return Column(
      children: [
        for (var row = 0; row < 3; row++) ...[
          Row(
            children: [
              digit(row * 3 + 1),
              const SizedBox(width: AppSpacing.sm),
              digit(row * 3 + 2),
              const SizedBox(width: AppSpacing.sm),
              digit(row * 3 + 3),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        Row(
          children: [
            const Spacer(),
            const SizedBox(width: AppSpacing.sm),
            digit(0),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: IconButton(
                onPressed: onBackspace,
                tooltip: 'Delete digit',
                color: AppColors.textPrimary,
                icon: const Icon(Icons.backspace_outlined),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
