import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/indian_formatters.dart';
import '../../../shared/widgets/quote_observer.dart';
import '../../../stores/portfolio/holding_store.dart';
import 'portfolio_totals.dart';

class HoldingRow extends StatelessWidget {
  const HoldingRow({super.key, required this.holding});

  final HoldingStore holding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final numbers = theme.bodySmall?.merge(AppTypography.financial);
    return Material(
      color: AppColors.surface,
      child: Column(
        children: [
          InkWell(
            onTap: () => Get.toNamed<void>(
              AppRoutes.orderTicket,
              arguments: holding.symbol,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(holding.symbol, style: theme.titleMedium),
                        QuoteObserver(
                          builder: (context) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${holding.quantity} shares',
                                style: numbers,
                              ),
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
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: QuoteObserver(
                      builder: (context) {
                        final pnl = holding.unrealizedPnlPaise;
                        final pnlStyle = numbers?.copyWith(
                          color: pnlColor(pnl),
                        );
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Current value',
                              textAlign: TextAlign.end,
                              style: theme.bodySmall,
                            ),
                            Text(
                              IndianFormatters.currency(
                                holding.currentValuePaise,
                              ),
                              textAlign: TextAlign.end,
                              style: theme.titleMedium?.merge(
                                AppTypography.financial,
                              ),
                            ),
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
                              style: pnlStyle,
                            ),
                            Text(
                              IndianFormatters.percentage(
                                holding.unrealizedPnlPercent,
                                showPositiveSign: true,
                              ),
                              textAlign: TextAlign.end,
                              style: pnlStyle,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(indent: AppSpacing.md, endIndent: AppSpacing.md),
        ],
      ),
    );
  }
}
