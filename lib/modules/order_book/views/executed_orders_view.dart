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

class ExecutedOrdersView extends StatefulWidget {
  const ExecutedOrdersView({super.key});

  @override
  State<ExecutedOrdersView> createState() => _ExecutedOrdersViewState();
}

class _ExecutedOrdersViewState extends State<ExecutedOrdersView> {
  static final _day = DateFormat('dd MMM yyyy', 'en_US');
  OrderSide? _side;

  @override
  Widget build(BuildContext context) {
    final trading = Get.find<TradingRepository>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final option in [null, ...OrderSide.values])
                  ChoiceChip(
                    label: Text(option?.label ?? 'All'),
                    selected: _side == option,
                    showCheckmark: false,
                    backgroundColor: AppColors.surface,
                    selectedColor: AppColors.surface,
                    surfaceTintColor: Colors.transparent,
                    side: BorderSide(
                      color: _side == option
                          ? AppColors.accent
                          : AppColors.divider,
                    ),
                    shape: const StadiumBorder(),
                    labelStyle: AppTypography.action.copyWith(
                      color: _side == option
                          ? AppColors.accent
                          : AppColors.textSecondary,
                    ),
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    onSelected: (_) => setState(() => _side = option),
                  ),
              ],
            ),
          ),
        ),
        const Divider(),
        Expanded(
          child: Observer(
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
              final orders =
                  state.orders.indexed
                      .where((entry) => _side == null || entry.$2.side == _side)
                      .toList()
                    ..sort((left, right) {
                      final byTime = right.$2.executedAt.compareTo(
                        left.$2.executedAt,
                      );
                      return byTime == 0 ? right.$1.compareTo(left.$1) : byTime;
                    });
              if (orders.isEmpty) {
                return DashboardPanel(
                  storageKey: 'executed-empty',
                  child: AppEmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: _side == null
                        ? 'No executed orders'
                        : 'No executed ${_side!.name} orders',
                    message: 'Your completed trades will appear here.',
                  ),
                );
              }
              final groups = <DateTime, List<OrderModel>>{};
              for (final (_, order) in orders) {
                final day = DateUtils.dateOnly(order.executedAt.toLocal());
                groups.putIfAbsent(day, () => []).add(order);
              }
              final today = DateTime.now();
              return CustomScrollView(
                key: PageStorageKey(('executed-orders', _side)),
                slivers: [
                  for (final group in groups.entries) ...[
                    SliverToBoxAdapter(
                      key: ValueKey(group.key),
                      child: ColoredBox(
                        color: AppColors.background,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          child: Text(
                            '${DateUtils.isSameDay(group.key, today) ? 'Today, ' : ''}${_day.format(group.key)}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.textSecondaryOnBackground,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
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
          ),
        ),
      ],
    );
  }
}

class _ExecutedOrderRow extends StatelessWidget {
  const _ExecutedOrderRow({super.key, required this.order});

  static final _time = DateFormat('HH:mm:ss', 'en_US');
  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final price = IndianFormatters.currency(
      order.executionPricePaise,
      showCurrencySymbol: false,
    );
    final secondary = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);
    final side = order.side == OrderSide.buy
        ? AppColors.positive
        : AppColors.negative;
    return Material(
      color: AppColors.surface,
      child: Column(
        children: [
          InkWell(
            onTap: () =>
                Get.toNamed<void>(AppRoutes.orderDetails, arguments: order.id),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 10,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border.all(color: side),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1,
                                ),
                                child: Text(
                                  order.side.label.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: side,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Flexible(
                              child: Text(
                                order.symbol,
                                style: AppTypography.quoteSymbol,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          '${order.quantity} × $price',
                          textAlign: TextAlign.end,
                          style: AppTypography.quotePrice.merge(
                            AppTypography.financial,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          const TextSpan(
                            text: 'Market · ',
                            children: [
                              TextSpan(
                                text: 'Executed',
                                style: TextStyle(color: AppColors.positive),
                              ),
                            ],
                          ),
                          style: secondary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        _time.format(order.executedAt.toLocal()),
                        style: secondary?.merge(AppTypography.financial),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
        ],
      ),
    );
  }
}
