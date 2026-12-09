import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/indian_formatters.dart';
import '../../../stores/portfolio/portfolio_store.dart';
import '../../../shared/widgets/quote_observer.dart';

class PortfolioTotals extends StatelessWidget {
  const PortfolioTotals({
    super.key,
    required this.portfolio,
    this.compact = false,
  });

  final PortfolioStore portfolio;
  final bool compact;

  @override
  Widget build(BuildContext context) => QuoteObserver(
    builder: (context) {
      final theme = Theme.of(context).textTheme;
      final ready = portfolio.walletBalancePaise != null;
      final current = ready ? portfolio.totalCurrentValuePaise : null;
      final pnl = ready ? portfolio.totalUnrealizedPnlPaise : null;
      final percent = ready ? portfolio.totalPnlPercent : null;
      final value = current == null ? '—' : IndianFormatters.currency(current);
      return ColoredBox(
        color: AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (compact)
                PortfolioMetric(label: 'Current value', value: value)
              else ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Current portfolio value',
                  style: theme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  value,
                  style: theme.headlineMedium?.merge(AppTypography.financial),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              PortfolioMetric(
                label: 'Total invested',
                value: ready
                    ? IndianFormatters.currency(portfolio.totalInvestedPaise)
                    : '—',
              ),
              PortfolioMetric(
                label: 'Total unrealized P&L',
                value: pnl == null || percent == null
                    ? '—'
                    : '${IndianFormatters.currency(pnl, showPositiveSign: true)} '
                          '(${IndianFormatters.percentage(percent, showPositiveSign: true)})',
                color: pnlColor(pnl),
              ),
            ],
          ),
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

class PortfolioMetric extends StatelessWidget {
  const PortfolioMetric({
    super.key,
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          flex: 2,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.labelLarge
                ?.merge(AppTypography.financial)
                .copyWith(color: color),
          ),
        ),
      ],
    ),
  );
}
