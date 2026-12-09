import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/indian_formatters.dart';
import '../../../stores/portfolio/holding_store.dart';
import 'portfolio_totals.dart';

class HoldingRow extends StatelessWidget {
  const HoldingRow({super.key, required this.holding});

  final HoldingStore holding;

  @override
  Widget build(BuildContext context) => Observer(
    builder: (context) {
      final theme = Theme.of(context).textTheme;
      final pnl = holding.unrealizedPnlPaise;
      final color = pnlColor(pnl);
      final numbers = theme.bodySmall?.merge(AppTypography.financial);
      final currentValue = IndianFormatters.currency(holding.currentValuePaise);
      return Material(
        color: AppColors.surface,
        child: Column(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
              ),
              title: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(holding.symbol, style: theme.titleMedium),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Current value',
                          textAlign: TextAlign.end,
                          style: theme.bodySmall,
                        ),
                        Text(
                          currentValue,
                          textAlign: TextAlign.end,
                          style: theme.titleMedium?.merge(
                            AppTypography.financial,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              subtitle: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${holding.quantity} shares', style: numbers),
                        Text(
                          'Avg ${IndianFormatters.currency(holding.averageCostPaise)}',
                          style: numbers,
                        ),
                        Text(
                          'LTP ${IndianFormatters.currency(holding.quote.ltpPaise)}',
                          style: numbers,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Unrealized P&L',
                          textAlign: TextAlign.end,
                          style: theme.bodySmall,
                        ),
                        Text(
                          IndianFormatters.currency(
                            pnl,
                            showPositiveSign: true,
                          ),
                          textAlign: TextAlign.end,
                          style: numbers?.copyWith(color: color),
                        ),
                        Text(
                          IndianFormatters.percentage(
                            holding.unrealizedPnlPercent,
                            showPositiveSign: true,
                          ),
                          textAlign: TextAlign.end,
                          style: numbers?.copyWith(color: color),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              onTap: () => Get.toNamed<void>(
                AppRoutes.orderTicket,
                arguments: holding.symbol,
              ),
            ),
            const Divider(indent: AppSpacing.md, endIndent: AppSpacing.md),
          ],
        ),
      );
    },
  );
}
