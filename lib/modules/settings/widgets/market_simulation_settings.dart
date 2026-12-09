import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/repositories/market_repository.dart';
import '../../../data/services/market_feed/market_feed.dart';
import '../../../stores/market/market_store.dart';

class MarketSimulationSettings extends StatelessWidget {
  const MarketSimulationSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final market = Get.find<MarketRepository>();
    return ColoredBox(
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Observer(
          builder: (context) {
            final store = market.store;
            final status = store.status;
            final rate = store.rate;
            final count = store.quotes.length;
            final error = store.error;
            final running = status == MarketStatus.running;
            final paused = status == MarketStatus.paused;
            final statusLabel = switch (status) {
              MarketStatus.running => 'Running',
              MarketStatus.paused => 'Paused',
              MarketStatus.failed => 'Unavailable',
              MarketStatus.disposed => 'Stopped',
              MarketStatus.idle || MarketStatus.loading => 'Starting',
            };

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Market Simulation',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          color: running
                              ? AppColors.positive
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (running || paused)
                      TextButton(
                        onPressed: running ? market.pause : market.resume,
                        child: Text(running ? 'Pause' : 'Resume'),
                      ),
                  ],
                ),
                if (error != null) ...[
                  Text(
                    error,
                    style: const TextStyle(color: AppColors.negative),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: market.initialize,
                      child: const Text('Retry simulation'),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                InputDecorator(
                  decoration: const InputDecoration(labelText: 'Tick rate'),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<MarketTickRate>(
                      isExpanded: true,
                      value: rate,
                      onChanged: (value) {
                        if (value != null) market.setRate(value);
                      },
                      items: [
                        for (final option in MarketTickRate.values)
                          DropdownMenuItem(
                            value: option,
                            child: Text(
                              '${option.label} · ${option.ticksPerStock}/sec per stock',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _SimulationMetric(label: 'Active stocks', value: '$count'),
                const SizedBox(height: AppSpacing.sm),
                _SimulationMetric(
                  label: 'Configured rate',
                  value: '${rate.totalFor(count)} ticks/sec',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SimulationMetric extends StatelessWidget {
  const _SimulationMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label)),
      const SizedBox(width: AppSpacing.sm),
      Flexible(child: Text(value, style: AppTypography.financial)),
    ],
  );
}
