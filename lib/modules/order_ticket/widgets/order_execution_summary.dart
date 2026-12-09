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

  static final _timestamp = DateFormat('dd MMM yyyy, HH:mm:ss', 'en_US');

  final OrderModel order;
  final int? balancePaise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final rows = [
      ('Stock', order.symbol),
      ('Side', order.side.label),
      ('Quantity', '${order.quantity}'),
      ('Execution price', IndianFormatters.currency(order.executionPricePaise)),
      ('Executed value', IndianFormatters.currency(order.executedValuePaise)),
      ('Order ID', order.id),
      ('Executed at', _timestamp.format(order.executedAt.toLocal())),
      ('Status', 'Executed'),
      if (balancePaise case final balance?)
        ('Updated wallet balance', IndianFormatters.currency(balance)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(Icons.check_circle_outline, color: AppColors.positive),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text('Order executed', style: theme.headlineSmall)),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        for (final (label, value) in rows) ...[
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: theme.bodyMedium?.copyWith(
                      color: AppColors.textSecondaryOnBackground,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  flex: 2,
                  child: Text(
                    value,
                    style: theme.bodyMedium?.merge(AppTypography.financial),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
        ],
        const Divider(),
      ],
    );
  }
}
