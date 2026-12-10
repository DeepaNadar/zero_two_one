import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions,
    this.bottomNavigationBar,
    this.showHeaderDivider = true,
    this.toolbarHeight,
    this.backgroundColor,
  });

  final String? title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? bottomNavigationBar;
  final bool showHeaderDivider;
  final double? toolbarHeight;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: title == null
        ? null
        : AppBar(
            title: Text(
              title!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            actions: actions,
            toolbarHeight: toolbarHeight,
            actionsPadding: const EdgeInsets.only(right: AppSpacing.sm),
            bottom: showHeaderDivider
                ? const PreferredSize(
                    preferredSize: Size.fromHeight(1),
                    child: Divider(),
                  )
                : null,
          ),
    body: SafeArea(bottom: bottomNavigationBar == null, child: body),
    bottomNavigationBar: bottomNavigationBar,
    backgroundColor:
        backgroundColor ?? (title == null ? AppColors.surface : null),
  );
}
