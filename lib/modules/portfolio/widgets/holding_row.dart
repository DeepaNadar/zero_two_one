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
    final secondary = Theme.of(context).textTheme.bodySmall
        ?.merge(AppTypography.financial)
        .copyWith(color: AppColors.textSecondary);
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
                vertical: AppSpacing.sectionInset,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(holding.symbol, style: AppTypography.quoteSymbol),
                        const SizedBox(height: 3),
                        QuoteObserver(
                          builder: (context) => Text(
                            'Qty ${holding.quantity} · Avg ${IndianFormatters.currency(holding.averageCostPaise, showCurrencySymbol: false)}',
                            style: secondary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 2),
                        QuoteObserver(
                          builder: (context) => Text(
                            'LTP ${IndianFormatters.currency(holding.quote.ltpPaise, showCurrencySymbol: false)}',
                            style: secondary,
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
                        final pnlStyle = secondary?.copyWith(
                          color: pnlColor(pnl),
                        );
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              IndianFormatters.currency(
                                holding.currentValuePaise,
                                showCurrencySymbol: false,
                              ),
                              style: AppTypography.quotePrice.merge(
                                AppTypography.financial,
                              ),
                              textAlign: TextAlign.end,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              IndianFormatters.currency(
                                pnl,
                                showPositiveSign: true,
                                showCurrencySymbol: false,
                              ),
                              style: pnlStyle?.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.end,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              IndianFormatters.percentage(
                                holding.unrealizedPnlPercent,
                                showPositiveSign: true,
                              ),
                              style: pnlStyle,
                              textAlign: TextAlign.end,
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
          const Divider(),
        ],
      ),
    );
  }
}
