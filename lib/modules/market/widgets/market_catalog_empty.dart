import 'package:flutter/material.dart';

import '../../../data/repositories/market_repository.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/dashboard_panel.dart';
import '../../../stores/market/market_store.dart';

class MarketCatalogEmpty extends StatelessWidget {
  const MarketCatalogEmpty({super.key, required this.repository});

  final MarketRepository repository;

  @override
  Widget build(BuildContext context) {
    final store = repository.store;
    if (store.status != MarketStatus.failed) {
      return const Center(child: CircularProgressIndicator());
    }
    return DashboardPanel(
      storageKey: 'market-unavailable',
      child: AppEmptyState(
        icon: Icons.error_outline,
        title: 'Quotes unavailable',
        message: store.error ?? 'Could not load the stock catalogue.',
        action: TextButton(
          onPressed: repository.initialize,
          child: const Text('Retry'),
        ),
      ),
    );
  }
}
