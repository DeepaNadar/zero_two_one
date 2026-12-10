import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/indian_formatters.dart';
import '../../../shared/widgets/quote_observer.dart';
import '../../../stores/portfolio/portfolio_store.dart';

class PortfolioTotals extends StatelessWidget {
  const PortfolioTotals({super.key, required this.portfolio});

  final PortfolioStore portfolio;

  @override
  Widget build(BuildContext context) => QuoteObserver(
    builder: (context) {
      final ready = portfolio.walletBalancePaise != null;
      final current = ready ? portfolio.totalCurrentValuePaise : null;
      final pnl = ready ? portfolio.totalUnrealizedPnlPaise : null;
      final percent = ready ? portfolio.totalPnlPercent : null;
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _PortfolioMetric(
                    label: 'Total invested',
                    value: ready
                        ? IndianFormatters.currency(
                            portfolio.totalInvestedPaise,
                          )
                        : '—',
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _PortfolioMetric(
                    label: 'Current value',
                    value: current == null
                        ? '—'
                        : IndianFormatters.currency(current),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sectionInset),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _PortfolioMetric(
                    label: 'Total P&L',
                    value: pnl == null
                        ? '—'
                        : IndianFormatters.currency(
                            pnl,
                            showPositiveSign: true,
                            showCurrencySymbol: false,
                          ),
                    color: pnlColor(pnl),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _PortfolioMetric(
                    label: 'P&L %',
                    value: percent == null
                        ? '—'
                        : IndianFormatters.percentage(
                            percent,
                            showPositiveSign: true,
                          ),
                    color: pnlColor(pnl),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

Color pnlColor(int? pnl) => switch (pnl ?? 0) {
  > 0 => AppColors.positive,
  < 0 => AppColors.negative,
  _ => AppColors.textSecondary,
};

class _PortfolioMetric extends StatelessWidget {
  const _PortfolioMetric({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
      ),
      const SizedBox(height: 2),
      Text(
        value,
        style: AppTypography.quoteSymbol
            .merge(AppTypography.financial)
            .copyWith(color: color),
      ),
    ],
  );
}
