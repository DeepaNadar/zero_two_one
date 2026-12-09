import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/indian_formatters.dart';
import '../../../data/models/order_model.dart';
import '../../../data/services/mock_api_service.dart';
import '../../../data/services/trading_limits.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/dashboard_panel.dart';
import '../../../stores/market/market_store.dart';
import '../../../stores/market/stock_quote_store.dart';
import '../controllers/order_ticket_controller.dart';

class OrderTicketView extends StatelessWidget {
  const OrderTicketView({super.key});

  Future<void> _submit(
    BuildContext context,
    OrderTicketController ticket,
  ) async {
    FocusScope.of(context).unfocus();
    final receipt = await ticket.submit();
    if (receipt != null && context.mounted) {
      Get.offNamed<void>(AppRoutes.orderConfirmation, arguments: receipt);
    }
  }

  @override
  Widget build(BuildContext context) => GetBuilder<OrderTicketController>(
    builder: (ticket) {
      final symbol = ticket.symbol;
      if (symbol == null || !MockApiService.symbols.contains(symbol)) {
        return const AppScaffold(
          title: 'Order ticket',
          body: DashboardPanel(
            storageKey: 'unknown-order-symbol',
            child: AppEmptyState(
              icon: Icons.error_outline,
              title: 'Stock unavailable',
              message: 'Return to Market and select a supported stock.',
            ),
          ),
        );
      }

      final market = Get.find<MarketStore>();
      return PopScope<void>(
        canPop: !ticket.submitting,
        child: AppScaffold(
          title: 'Order ticket',
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    Observer(
                      builder: (context) => _LiveQuote(
                        symbol: symbol,
                        quote: market.quotes[symbol],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SegmentedButton<OrderSide>(
                      segments: const [
                        ButtonSegment(value: OrderSide.buy, label: Text('Buy')),
                        ButtonSegment(
                          value: OrderSide.sell,
                          label: Text('Sell'),
                        ),
                      ],
                      selected: {ticket.side},
                      onSelectionChanged: ticket.submitting
                          ? null
                          : (selected) => ticket.selectSide(selected.single),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const _TicketMetric(label: 'Order type', value: 'Market'),
                    Observer(
                      builder: (context) {
                        final state = ticket.repository.state;
                        if (state == null) {
                          return Text(
                            ticket.loading
                                ? 'Loading trading data…'
                                : 'Trading data unavailable.',
                          );
                        }
                        return switch (ticket.side) {
                          OrderSide.buy => _TicketMetric(
                            label: 'Available balance',
                            value: IndianFormatters.currency(
                              state.wallet.balancePaise,
                            ),
                          ),
                          OrderSide.sell => _TicketMetric(
                            label: 'Available quantity',
                            value:
                                '${state.holdings[symbol]?.quantity ?? 0} shares',
                          ),
                        };
                      },
                    ),
                    const Divider(),
                    const SizedBox(height: AppSpacing.md),
                    _QuantityInput(ticket: ticket),
                    const SizedBox(height: AppSpacing.md),
                    Observer(
                      builder: (context) {
                        final price = market.quotes[symbol]?.ltpPaise;
                        final quantity = ticket.quantity;
                        final value = price != null && quantity != null
                            ? TradingLimits.orderValuePaise(price, quantity)
                            : null;
                        return _TicketMetric(
                          label: 'Estimated order value',
                          value: value == null
                              ? '—'
                              : IndianFormatters.currency(value),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Market orders use the latest simulated price when you submit. The execution price may differ from this estimate.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondaryOnBackground,
                      ),
                    ),
                    if (ticket.loadError case final error?) ...[
                      const SizedBox(height: AppSpacing.sm),
                      _InlineError(error),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: ticket.load,
                          child: const Text('Retry'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Divider(),
              ColoredBox(
                color: AppColors.surface,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (ticket.orderError case final error?) ...[
                        _InlineError(error),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      AppButton(
                        label: 'Place ${ticket.side.name} order',
                        onPressed: ticket.loading || ticket.loadError != null
                            ? null
                            : () => _submit(context, ticket),
                        busy: ticket.submitting,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _LiveQuote extends StatelessWidget {
  const _LiveQuote({required this.symbol, required this.quote});

  final String symbol;
  final StockQuoteStore? quote;

  @override
  Widget build(BuildContext context) {
    final quote = this.quote;
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(symbol, style: theme.headlineSmall),
        if (quote == null)
          const _InlineError('Market price is unavailable.')
        else ...[
          Text(
            quote.stock.companyName,
            style: theme.bodyMedium?.copyWith(
              color: AppColors.textSecondaryOnBackground,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Observer(
            builder: (context) {
              final change = quote.changePaise;
              final color = change > 0
                  ? AppColors.positiveOnBackground
                  : change < 0
                  ? AppColors.negative
                  : AppColors.textSecondaryOnBackground;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TicketMetric(
                    label: 'Live LTP',
                    value: IndianFormatters.currency(quote.ltpPaise),
                  ),
                  Text(
                    '${IndianFormatters.currency(change, showPositiveSign: true)} '
                    '(${IndianFormatters.percentage(quote.changePercent, showPositiveSign: true)})',
                    style: theme.bodyMedium
                        ?.merge(AppTypography.financial)
                        .copyWith(color: color),
                  ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }
}

class _QuantityInput extends StatelessWidget {
  const _QuantityInput({required this.ticket});

  final OrderTicketController ticket;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      IconButton(
        tooltip: 'Decrease quantity',
        onPressed: ticket.submitting || (ticket.quantity ?? 0) <= 1
            ? null
            : () => ticket.stepQuantity(-1),
        icon: const Icon(Icons.remove_circle_outline),
      ),
      Expanded(
        child: TextField(
          controller: ticket.quantityInput,
          readOnly: ticket.submitting,
          onChanged: (_) => ticket.quantityChanged(),
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          textAlign: TextAlign.center,
          style: AppTypography.financial,
          decoration: InputDecoration(
            labelText: 'Quantity',
            errorText: ticket.quantityError,
          ),
        ),
      ),
      IconButton(
        tooltip: 'Increase quantity',
        onPressed:
            ticket.submitting ||
                ticket.quantity == TradingLimits.maxOrderQuantity
            ? null
            : () => ticket.stepQuantity(1),
        icon: const Icon(Icons.add_circle_outline),
      ),
    ],
  );
}

class _TicketMetric extends StatelessWidget {
  const _TicketMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.merge(AppTypography.financial),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    ),
  );
}

class _InlineError extends StatelessWidget {
  const _InlineError(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(message, style: const TextStyle(color: AppColors.negative)),
  );
}
