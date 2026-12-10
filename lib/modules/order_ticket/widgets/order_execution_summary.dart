import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/indian_formatters.dart';
import '../../../data/models/order_model.dart';

class OrderExecutionSummary extends StatelessWidget {
  const OrderExecutionSummary({
    super.key,
    required this.order,
    this.balancePaise,
  });

  static final _day = DateFormat('dd MMM yyyy', 'en_US');
  static final _time = DateFormat('HH:mm:ss', 'en_US');
  static const _exchange = 'NSE';

  final OrderModel order;
  final int? balancePaise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final timestamp = order.executedAt.toLocal();
    final side = order.side == OrderSide.buy
        ? AppColors.positive
        : AppColors.negative;
    final balance = balancePaise;
    final executionPrice = IndianFormatters.currency(order.executionPricePaise);
    final orderValue = IndianFormatters.currency(order.executedValuePaise);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (balance != null)
          Padding(
            padding: const EdgeInsets.only(top: 40, bottom: 28),
            child: Column(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  size: 44,
                  color: AppColors.positive,
                ),
                const SizedBox(height: AppSpacing.sectionInset),
                Text(
                  'Order executed',
                  style: theme.titleLarge?.copyWith(fontSize: 22),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${_day.format(timestamp)} · ${_time.format(timestamp)}',
                  style: theme.bodySmall
                      ?.merge(AppTypography.financial)
                      .copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.symbol, style: theme.titleLarge),
                Text(
                  '${order.side.label} · Executed',
                  style: theme.bodyMedium?.copyWith(
                    color: side,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        const Divider(),
        if (balance != null) ...[
          _ExecutionMetric(
            label: 'Stock',
            value: '${order.symbol} · $_exchange',
          ),
          _ExecutionMetric(label: 'Side', value: order.side.label, color: side),
        ] else ...[
          const _ExecutionMetric(label: 'Exchange', value: _exchange),
          const _ExecutionMetric(label: 'Order type', value: 'Market'),
        ],
        _ExecutionMetric(label: 'Quantity', value: '${order.quantity}'),
        _ExecutionMetric(label: 'Execution price', value: executionPrice),
        _ExecutionMetric(
          label: balance == null ? 'Order value' : 'Total order value',
          value: orderValue,
          emphasized: balance != null,
        ),
        _ExecutionMetric(label: 'Order ID', value: order.id),
        if (balance != null)
          _ExecutionMetric(
            label: 'Updated wallet balance',
            value: IndianFormatters.currency(balance),
          )
        else ...[
          _ExecutionMetric(label: 'Date', value: _day.format(timestamp)),
          _ExecutionMetric(label: 'Time', value: _time.format(timestamp)),
        ],
      ],
    );
  }
}

class _ExecutionMetric extends StatelessWidget {
  const _ExecutionMetric({
    required this.label,
    required this.value,
    this.color,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final Color? color;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sectionInset,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth * .56,
                ),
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
                    color: color,
                    fontWeight: emphasized ? FontWeight.w600 : FontWeight.w500,
                    fontSize: emphasized ? 16 : null,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ),
      ),
      const Divider(),
    ],
  );
}
