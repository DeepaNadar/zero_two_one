import 'package:flutter/material.dart';
import 'package:mobx/mobx.dart';

import '../../core/theme/app_colors.dart';
import '../../stores/market/stock_quote_store.dart';

/// Flashes only the row receiving a changed quote, without affecting layout.
class StockPriceGradient extends StatefulWidget {
  const StockPriceGradient({super.key, required this.quote});

  final StockQuoteStore quote;

  @override
  State<StockPriceGradient> createState() => _StockPriceGradientState();
}

class _StockPriceGradientState extends State<StockPriceGradient>
    with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 275),
    value: 1,
  );
  ReactionDisposer? _stopReaction;
  Color _tickColor = Colors.transparent;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (TickerMode.valuesOf(context).enabled) {
      _stopReaction ??= _observeTicks();
    } else if (_stopReaction != null) {
      _stopObserving();
    }
  }

  @override
  void didUpdateWidget(covariant StockPriceGradient oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.quote != widget.quote && _stopReaction != null) {
      _stopObserving();
      _stopReaction = _observeTicks();
    }
  }

  ReactionDisposer _observeTicks() {
    final quote = widget.quote;
    return reaction((_) => quote.sequence, (_) {
      final color = switch (quote.tickDirection) {
        TickDirection.up => AppColors.positive,
        TickDirection.down => AppColors.negative,
        TickDirection.unchanged => null,
      };
      if (color == null) return;

      _tickColor = color;
      _fade.forward(from: 0);
    });
  }

  void _stopObserving() {
    _stopReaction?.call();
    _stopReaction = null;
    _fade.value = 1;
  }

  @override
  void dispose() {
    _stopReaction?.call();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _fade,
    builder: (context, _) => DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          stops: const [0, .30],
          colors: [
            _tickColor.withValues(alpha: .14 * (1 - _fade.value)),
            _tickColor.withValues(alpha: 0),
          ],
        ),
      ),
    ),
  );
}
