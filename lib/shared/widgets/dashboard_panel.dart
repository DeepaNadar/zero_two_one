import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

class DashboardPanel extends StatelessWidget {
  const DashboardPanel({
    super.key,
    required this.storageKey,
    required this.child,
  });

  final String storageKey;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    key: PageStorageKey(storageKey),
    primary: false,
    slivers: [
      SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Align(alignment: const Alignment(0, -.3), child: child),
        ),
      ),
    ],
  );
}
