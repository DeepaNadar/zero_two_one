import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get/get.dart';
import 'package:mobx/mobx.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/indian_formatters.dart';
import '../../../data/models/order_model.dart';
import '../../../data/services/mock_api_service.dart';
import '../../../data/services/trading_limits.dart';
import '../../../shared/widgets/app_action_bar.dart';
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
      final isBuy = ticket.side == OrderSide.buy;
      final quantity = ticket.quantity;
      final estimate = Computed<int?>(() {
        final price = market.quotes[symbol]?.ltpPaise;
        return price == null || quantity == null
            ? null
            : TradingLimits.orderValuePaise(price, quantity);
      });
      // Provide live form feedback. The repository validates again on execution.
      final reviewError = Computed<String?>(() {
        final state = ticket.repository.state;
        final value = estimate.value;
        if (state == null ||
            quantity == null ||
            market.quotes[symbol] == null) {
          return null;
        }
        if (value == null) return 'Order value is too large.';
        if (isBuy && value > state.wallet.balancePaise) {
          return 'Insufficient wallet balance.';
        }
        if (!isBuy && quantity > (state.holdings[symbol]?.quantity ?? 0)) {
          return 'Insufficient holdings for this sell order.';
        }
        return null;
      });

      return PopScope<void>(
        canPop: !ticket.submitting,
        child: AppScaffold(
          title: '',
          toolbarHeight: AppSpacing.tapTarget,
          showHeaderDivider: false,
          backgroundColor: AppColors.surface,
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        AppSpacing.md,
                      ),
                      child: Observer(
                        builder: (context) => _LiveQuote(
                          symbol: symbol,
                          quote: market.quotes[symbol],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: _SideSelector(ticket: ticket),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _MarketOrderField(),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              const Expanded(child: _FieldLabel('Quantity')),
                              if (!isBuy)
                                Observer(
                                  builder: (context) {
                                    final held =
                                        ticket
                                            .repository
                                            .state
                                            ?.holdings[symbol]
                                            ?.quantity ??
                                        0;
                                    return _FieldLabel('Holding: $held');
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Observer(
                            builder: (context) {
                              final previewError = reviewError.value;
                              final error =
                                  ticket.quantityError ??
                                  ticket.orderError ??
                                  previewError;
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _QuantityInput(
                                    ticket: ticket,
                                    hasError: error != null,
                                  ),
                                  if (error != null) ...[
                                    const SizedBox(height: AppSpacing.sm),
                                    _InlineError(error),
                                  ],
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                    Observer(
                      builder: (context) {
                        final balance =
                            ticket.repository.state?.wallet.balancePaise;
                        return _TicketMetric(
                          label: 'Available balance',
                          value: balance == null
                              ? '—'
                              : IndianFormatters.currency(balance),
                        );
                      },
                    ),
                    const Divider(),
                    Observer(
                      builder: (context) {
                        final value = estimate.value;
                        return _TicketMetric(
                          label: isBuy
                              ? 'Estimated cost'
                              : 'Estimated proceeds',
                          value: value == null
                              ? '—'
                              : IndianFormatters.currency(value),
                        );
                      },
                    ),
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sectionInset,
                      ),
                      child: Text(
                        'Market orders execute immediately at the live simulated price, which may differ from the LTP shown.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ),
                    if (ticket.loading)
                      const Center(child: CircularProgressIndicator())
                    else if (ticket.loadError case final error?)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _InlineError(error),
                            TextButton(
                              onPressed: ticket.load,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              AppActionBar(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sectionInset,
                ),
                child: Observer(
                  builder: (context) {
                    final quoteAvailable = market.quotes.containsKey(symbol);
                    final error = reviewError.value;
                    return AppButton(
                      label: 'Place ${ticket.side.name} order',
                      style: FilledButton.styleFrom(
                        backgroundColor: isBuy
                            ? AppColors.positive
                            : AppColors.negative,
                        foregroundColor: AppColors.surface,
                        disabledBackgroundColor: AppColors.disabledFill,
                        disabledForegroundColor: AppColors.textPrimary,
                      ),
                      onPressed:
                          ticket.loading ||
                              ticket.loadError != null ||
                              !quoteAvailable ||
                              quantity == null ||
                              error != null
                          ? null
                          : () => _submit(context, ticket),
                      busy: ticket.submitting,
                    );
                  },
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
        Row(
          children: [
            Expanded(child: Text(symbol, style: theme.titleLarge)),
            if (quote != null) _FieldLabel(quote.stock.exchange),
          ],
        ),
        if (quote == null)
          const _InlineError('Market price is unavailable.')
        else ...[
          _FieldLabel(quote.stock.companyName),
          const SizedBox(height: AppSpacing.sectionInset),
          Observer(
            builder: (context) {
              final change = quote.changePaise;
              final color = switch (change) {
                > 0 => AppColors.positive,
                < 0 => AppColors.negative,
                _ => AppColors.textSecondary,
              };
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    IndianFormatters.currency(
                      quote.ltpPaise,
                      showCurrencySymbol: false,
                    ),
                    style: theme.titleLarge
                        ?.merge(AppTypography.financial)
                        .copyWith(
                          fontSize: 30,
                          letterSpacing: -.9,
                          color: AppColors.textPrimary,
                        ),
                  ),
                  Text(
                    '${IndianFormatters.currency(change, showPositiveSign: true, showCurrencySymbol: false)} '
                    '(${IndianFormatters.percentage(quote.changePercent, showPositiveSign: true)}) today',
                    style: theme.bodyMedium
                        ?.merge(AppTypography.financial)
                        .copyWith(color: color, fontWeight: FontWeight.w500),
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

class _SideSelector extends StatelessWidget {
  const _SideSelector({required this.ticket});

  final OrderTicketController ticket;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        top: 4,
        bottom: 4,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Row(
          children: [
            for (final side in OrderSide.values)
              Expanded(
                child: Semantics(
                  selected: ticket.side == side,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      tapTargetSize: MaterialTapTargetSize.padded,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                      backgroundColor: ticket.side == side
                          ? AppColors.surface
                          : Colors.transparent,
                      foregroundColor: ticket.side != side
                          ? AppColors.textSecondary
                          : side == OrderSide.buy
                          ? AppColors.positive
                          : AppColors.negative,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      side: BorderSide(
                        color: ticket.side == side
                            ? AppColors.divider
                            : Colors.transparent,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: ticket.submitting
                        ? null
                        : () => ticket.selectSide(side),
                    child: Text(side.label),
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

class _MarketOrderField extends StatelessWidget {
  const _MarketOrderField();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _FieldLabel('Order type'),
      const SizedBox(height: 6),
      Container(
        constraints: const BoxConstraints(minHeight: AppSpacing.tapTarget),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sectionInset,
        ),
        decoration: BoxDecoration(
          color: AppColors.background,
          border: Border.all(color: AppColors.inputBorder),
          borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
        ),
        child: const Row(
          children: [
            Expanded(child: Text('Market')),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: _FieldLabel(
                  'Executes at live price',
                  textAlign: TextAlign.end,
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text, {this.textAlign});

  final String text;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: textAlign,
    style: Theme.of(context).textTheme.bodySmall?.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w500,
    ),
  );
}

class _QuantityInput extends StatelessWidget {
  const _QuantityInput({required this.ticket, required this.hasError});

  final OrderTicketController ticket;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderSide: BorderSide(
        color: hasError ? AppColors.negative : AppColors.inputBorder,
      ),
      borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
    );
    return Row(
      children: [
        IconButton.outlined(
          style: _stepStyle,
          tooltip: 'Decrease quantity',
          onPressed: ticket.submitting || (ticket.quantity ?? 0) <= 1
              ? null
              : () => ticket.stepQuantity(-1),
          icon: const Icon(Icons.remove, size: 18),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Semantics(
            label: 'Quantity',
            child: TextField(
              controller: ticket.quantityInput,
              readOnly: ticket.submitting,
              onChanged: (_) => ticket.quantityChanged(),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              textAlign: TextAlign.center,
              scrollPadding: const EdgeInsets.only(bottom: 64),
              style: AppTypography.financial.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                enabledBorder: border,
                focusedBorder: hasError ? border : null,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        IconButton.outlined(
          style: _stepStyle,
          tooltip: 'Increase quantity',
          onPressed:
              ticket.submitting ||
                  ticket.quantity == TradingLimits.maxOrderQuantity
              ? null
              : () => ticket.stepQuantity(1),
          icon: const Icon(Icons.add, size: 18),
        ),
      ],
    );
  }

  static final _stepStyle = IconButton.styleFrom(
    backgroundColor: AppColors.surface,
    foregroundColor: AppColors.textPrimary,
    minimumSize: const Size.square(AppSpacing.tapTarget),
    side: const BorderSide(color: AppColors.inputBorder),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
    ),
  );
}

class _TicketMetric extends StatelessWidget {
  const _TicketMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sectionInset,
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            value,
            style: AppTypography.financial.copyWith(
              fontWeight: FontWeight.w500,
            ),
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
    child: Text(
      message,
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: AppColors.negative),
    ),
  );
}
