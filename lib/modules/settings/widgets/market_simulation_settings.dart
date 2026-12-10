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
    return Observer(
      builder: (context) {
        final store = market.store;
        final status = store.status;
        final rate = store.rate;
        final count = store.quotes.length;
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
            const SettingsSection('Market simulation'),
            SettingsMetric(
              label: 'Status',
              value: statusLabel,
              valueColor: running ? AppColors.positive : null,
            ),
            if (running || paused) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        running ? 'Pause simulation' : 'Resume simulation',
                      ),
                    ),
                    TextButton.icon(
                      onPressed: running ? market.pause : market.resume,
                      icon: Icon(
                        running ? Icons.pause : Icons.play_arrow_outlined,
                        size: 18,
                      ),
                      label: Text(running ? 'Pause' : 'Resume'),
                    ),
                  ],
                ),
              ),
              const Divider(),
            ],
            if (store.error case final error?)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      error,
                      style: const TextStyle(color: AppColors.negative),
                    ),
                    TextButton(
                      onPressed: market.initialize,
                      child: const Text('Retry simulation'),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sectionInset,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tick rate per stock',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.controlRadius,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final scaled = MediaQuery.textScalerOf(
                            context,
                          ).scale(13);
                          final columns = constraints.maxWidth >= scaled * 22
                              ? 4
                              : 2;
                          final width = constraints.maxWidth / columns;
                          return Wrap(
                            children: [
                              for (final option in MarketTickRate.values)
                                SizedBox(
                                  width: width,
                                  child: Semantics(
                                    selected: rate == option,
                                    child: Tooltip(
                                      message:
                                          '${option.ticksPerStock} ticks/sec per stock',
                                      child: TextButton(
                                        onPressed: () => market.setRate(option),
                                        style: TextButton.styleFrom(
                                          minimumSize: const Size(
                                            0,
                                            AppSpacing.tapTarget,
                                          ),
                                          padding: const EdgeInsets.all(
                                            AppSpacing.xs,
                                          ),
                                          foregroundColor: rate == option
                                              ? AppColors.accent
                                              : AppColors.textSecondary,
                                          backgroundColor: rate == option
                                              ? AppColors.surface
                                              : Colors.transparent,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              5,
                                            ),
                                            side: BorderSide(
                                              color: rate == option
                                                  ? AppColors.divider
                                                  : Colors.transparent,
                                            ),
                                          ),
                                          textStyle: AppTypography.action,
                                        ),
                                        child: Text(
                                          option.label,
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            SettingsMetric(label: 'Active stocks', value: '$count'),
            SettingsMetric(
              label: 'Configured total tick rate',
              value: '${rate.totalFor(count)} ticks/sec',
            ),
          ],
        );
      },
    );
  }
}

class SettingsSection extends StatelessWidget {
  const SettingsSection(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.background,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondaryOnBackground,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const Divider(),
      ],
    ),
  );
}

class SettingsMetric extends StatelessWidget {
  const SettingsMetric({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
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
                textAlign: TextAlign.end,
                style: AppTypography.financial.copyWith(
                  color: valueColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
      const Divider(),
    ],
  );
}
