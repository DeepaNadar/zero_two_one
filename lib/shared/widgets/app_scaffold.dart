import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions,
    this.bottomNavigationBar,
  });

  final String? title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: title == null
        ? null
        : AppBar(
            title: Text(title!, maxLines: 1, overflow: TextOverflow.ellipsis),
            actions: actions,
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(),
            ),
          ),
    body: SafeArea(bottom: bottomNavigationBar == null, child: body),
    bottomNavigationBar: bottomNavigationBar,
    backgroundColor: title == null ? AppColors.surface : null,
  );
}
