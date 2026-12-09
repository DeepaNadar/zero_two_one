import 'package:flutter/material.dart';
import 'package:mobx/mobx.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/indian_formatters.dart';
import '../../stores/market/stock_quote_store.dart';
import 'quote_observer.dart';

class StockQuoteRow extends StatelessWidget {
  const StockQuoteRow({
    super.key,
    required this.quote,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  final StockQuoteStore quote;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Material(
      color: AppColors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: onTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  quote.stock.symbol,
                                  style: theme.titleMedium,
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
                          Flexible(child: _QuoteValues(quote: quote)),
                        ],
                      ),
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
          const Divider(indent: AppSpacing.md, endIndent: AppSpacing.md),
        ],
      ),
    );
  }
}

class _QuoteValues extends StatefulWidget {
  const _QuoteValues({required this.quote});

  final StockQuoteStore quote;

  @override
  State<_QuoteValues> createState() => _QuoteValuesState();
}

class _QuoteValuesState extends State<_QuoteValues>
    with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 95),
    value: 1,
  );
  ReactionDisposer? _stopReaction;
  Color _flashColor = Colors.transparent;
  bool _animate = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animate =
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context);
    if (_animate) {
      _stopReaction ??= _observeTicks();
    } else if (_stopReaction != null) {
      _stopReaction?.call();
      _stopReaction = null;
      _animation.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant _QuoteValues oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.quote != widget.quote) {
      _stopReaction?.call();
      _animation.value = 1;
      _stopReaction = _animate ? _observeTicks() : null;
    }
  }

  ReactionDisposer _observeTicks() {
    final quote = widget.quote;
    return reaction((_) => quote.sequence, (_) {
      _flashColor = switch (quote.tickDirection) {
        TickDirection.up => AppColors.positive,
        TickDirection.down => AppColors.negative,
        TickDirection.unchanged => Colors.transparent,
      };
      _animation.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _stopReaction?.call();
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: QuoteObserver(
      builder: (context) {
        final quote = widget.quote;
        final change = quote.changePaise;
        final changeColor = switch (change) {
          > 0 => AppColors.positive,
          < 0 => AppColors.negative,
          _ => AppColors.textSecondary,
        };
        final theme = Theme.of(context).textTheme;
        final changeStyle = theme.bodySmall
            ?.merge(AppTypography.financial)
            .copyWith(color: changeColor);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) => DecoratedBox(
                decoration: BoxDecoration(
                  color: Color.lerp(
                    _flashColor.withValues(alpha: .20),
                    Colors.transparent,
                    _animation.value,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: child,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Text(
                  IndianFormatters.currency(quote.ltpPaise),
                  style: theme.titleMedium?.merge(AppTypography.financial),
                  textAlign: TextAlign.end,
                ),
              ),
            ),
            Wrap(
              spacing: AppSpacing.xs,
              alignment: WrapAlignment.end,
              children: [
                Text(
                  IndianFormatters.currency(change, showPositiveSign: true),
                  style: changeStyle,
                ),
                Text(
                  '(${IndianFormatters.percentage(quote.changePercent, showPositiveSign: true)})',
                  style: changeStyle,
                ),
              ],
            ),
          ],
        );
      },
    ),
  );
}
