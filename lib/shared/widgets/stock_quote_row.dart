import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/indian_formatters.dart';
import '../../stores/market/stock_quote_store.dart';
import 'quote_observer.dart';
import 'stock_price_gradient.dart';

class StockQuoteRow extends StatelessWidget {
  const StockQuoteRow({
    super.key,
    required this.quote,
    required this.subtitle,
    this.onTap,
    this.trailing,
    this.watchlistStyle = false,
    this.showTickGradient = false,
  });

  final StockQuoteStore quote;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool watchlistStyle;
  final bool showTickGradient;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Material(
      color: AppColors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              if (showTickGradient)
                Positioned.fill(
                  child: IgnorePointer(child: StockPriceGradient(quote: quote)),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: onTap,
                        child: Container(
                          constraints: BoxConstraints(
                            minHeight: watchlistStyle
                                ? AppSpacing.quoteRowHeight - 1
                                : AppSpacing.tapTarget,
                          ),
                          alignment: Alignment.center,
                          padding: EdgeInsets.symmetric(
                            vertical: watchlistStyle ? 10 : AppSpacing.sm,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      quote.stock.symbol,
                                      style: watchlistStyle
                                          ? theme.titleMedium?.merge(
                                              AppTypography.quoteSymbol,
                                            )
                                          : theme.titleMedium,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      subtitle,
                                      style: theme.bodySmall?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: _QuoteValues(
                                  quote: quote,
                                  watchlistStyle: watchlistStyle,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    ?trailing,
                  ],
                ),
              ),
            ],
          ),
          Divider(
            indent: watchlistStyle ? 0 : AppSpacing.md,
            endIndent: watchlistStyle ? 0 : AppSpacing.md,
          ),
        ],
      ),
    );
  }
}

class _QuoteValues extends StatelessWidget {
  const _QuoteValues({required this.quote, required this.watchlistStyle});

  final bool watchlistStyle;

  final StockQuoteStore quote;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: QuoteObserver(
      builder: (context) {
        final price = IndianFormatters.currency(
          quote.ltpPaise,
          showCurrencySymbol: !watchlistStyle,
        );
        final change = quote.changePaise;
        final changeColor = switch (change) {
          > 0 => AppColors.positive,
          < 0 => AppColors.negative,
          _ => AppColors.textSecondary,
        };
        final changeAmount = IndianFormatters.currency(
          change,
          showPositiveSign: true,
          showCurrencySymbol: !watchlistStyle,
        );
        final percent = IndianFormatters.percentage(
          quote.changePercent,
          showPositiveSign: true,
        );
        final theme = Theme.of(context).textTheme;
        final priceStyle = (theme.titleMedium ?? AppTypography.quotePrice)
            .merge(watchlistStyle ? AppTypography.quotePrice : null)
            .merge(AppTypography.financial)
            .copyWith(
              color: AppColors.textPrimary,
              height: 1.25,
              letterSpacing: watchlistStyle ? 0 : null,
            );
        final changeStyle = (theme.bodySmall ?? const TextStyle(fontSize: 12))
            .merge(AppTypography.financial)
            .copyWith(
              color: changeColor,
              height: 1.25,
              letterSpacing: watchlistStyle ? 0 : null,
            );

        return Padding(
          padding: EdgeInsets.only(right: watchlistStyle ? 0 : AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                price,
                style: priceStyle,
                strutStyle: StrutStyle.fromTextStyle(
                  priceStyle,
                  forceStrutHeight: true,
                ),
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '$changeAmount ($percent)',
                style: changeStyle,
                strutStyle: StrutStyle.fromTextStyle(
                  changeStyle,
                  forceStrutHeight: true,
                ),
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    ),
  );
}
