import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/indian_formatters.dart';
import '../../../stores/portfolio/portfolio_store.dart';
import '../widgets/portfolio_totals.dart';

class PortfolioOverview extends StatelessWidget {
  const PortfolioOverview({super.key});

  @override
  Widget build(BuildContext context) {
    final portfolio = Get.find<PortfolioStore>();
    return ListView(
      key: const PageStorageKey('portfolio-overview'),
      padding: EdgeInsets.zero,
      children: [
        PortfolioTotals(portfolio: portfolio),
        const Divider(),
        Observer(
          builder: (context) {
            final balance = portfolio.walletBalancePaise;
            final count = portfolio.holdingsCount;
            final error = portfolio.initializationError;
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PortfolioMetric(
                    label: 'Available wallet balance',
                    value: balance == null
                        ? '—'
                        : IndianFormatters.currency(balance),
                  ),
                  const Divider(),
                  PortfolioMetric(label: 'Holdings', value: '$count'),
                  if (error != null)
                    Text(
                      error,
                      style: const TextStyle(color: AppColors.negative),
                    ),
                  if (balance != null && count == 0)
                    Text(
                      'Buy a stock to start building your portfolio.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondaryOnBackground,
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
