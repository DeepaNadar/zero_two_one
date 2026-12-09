import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/indian_formatters.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/trading_repository.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/dashboard_panel.dart';

class ExecutedOrdersView extends StatelessWidget {
  const ExecutedOrdersView({super.key});

  static final _day = DateFormat('dd MMM yyyy', 'en_US');

  @override
  Widget build(BuildContext context) {
    final trading = Get.find<TradingRepository>();
    return Observer(
      builder: (context) {
        final state = trading.state;
        if (state == null) {
          final error = trading.initializationError;
          if (error == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return DashboardPanel(
            storageKey: 'executed-unavailable',
            child: AppEmptyState(
              icon: Icons.error_outline,
              title: 'Order history unavailable',
              message: error,
            ),
          );
        }
        final orders = state.orders.indexed.toList()
          ..sort((left, right) {
            final byTime = right.$2.executedAt.compareTo(left.$2.executedAt);
            return byTime == 0 ? right.$1.compareTo(left.$1) : byTime;
          });
        if (orders.isEmpty) {
          return const DashboardPanel(
            storageKey: 'executed-empty',
            child: AppEmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No executed orders',
              message: 'Your completed trades will appear here.',
            ),
          );
        }
        final groups = <DateTime, List<OrderModel>>{};
        for (final (_, order) in orders) {
          final day = DateUtils.dateOnly(order.executedAt.toLocal());
          groups.putIfAbsent(day, () => []).add(order);
        }
        return CustomScrollView(
          key: const PageStorageKey('executed-orders'),
          slivers: [
            for (final group in groups.entries) ...[
              SliverToBoxAdapter(
                key: ValueKey(group.key),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Text(
                    _day.format(group.key),
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
              ),
              SliverList.builder(
                key: ValueKey('orders-${group.key}'),
                itemCount: group.value.length,
                itemBuilder: (context, index) {
                  final order = group.value[index];
                  return _ExecutedOrderRow(
                    key: ValueKey(order.id),
                    order: order,
                  );
                },
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ExecutedOrderRow extends StatelessWidget {
  const _ExecutedOrderRow({super.key, required this.order});

  static final _time = DateFormat('HH:mm:ss', 'en_US');
  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final price = IndianFormatters.currency(order.executionPricePaise);
    return Material(
      color: AppColors.surface,
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: order.symbol,
                      children: [
                        const TextSpan(text: '  '),
                        TextSpan(
                          text: order.side.label,
                          style: theme.labelLarge?.copyWith(
                            color: order.side == OrderSide.buy
                                ? AppColors.positive
                                : AppColors.negative,
                          ),
                        ),
                      ],
                    ),
                    style: theme.titleMedium,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    price,
                    textAlign: TextAlign.end,
                    semanticsLabel: 'Execution price $price',
                    style: theme.titleMedium?.merge(AppTypography.financial),
                  ),
                ),
              ],
            ),
            subtitle: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '${order.quantity} shares · ${_time.format(order.executedAt.toLocal())}',
                    style: theme.bodySmall?.merge(AppTypography.financial),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Executed',
                  style: theme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            onTap: () =>
                Get.toNamed<void>(AppRoutes.orderDetails, arguments: order.id),
          ),
          const Divider(indent: AppSpacing.md, endIndent: AppSpacing.md),
        ],
      ),
    );
  }
}
