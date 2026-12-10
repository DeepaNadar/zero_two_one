import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/watchlist.dart';
import '../../../shared/widgets/app_dialog.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_icon.dart';
import '../controllers/watchlist_draft_controller.dart';
import '../widgets/watchlist_draft_scaffold.dart';
import '../widgets/watchlist_drag_handle.dart';
import '../widgets/watchlist_name_dialog.dart';

class ManageWatchlistsView extends StatelessWidget {
  const ManageWatchlistsView({super.key});

  Future<void> _name(
    BuildContext context,
    WatchlistDraftController draft, [
    Watchlist? list,
  ]) async {
    final name = await showWatchlistNameDialog(
      context,
      currentName: list?.name,
    );
    if (name == null || !context.mounted) return;
    if (list == null) {
      draft.create(name);
    } else {
      draft.rename(list.id, name);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WatchlistDraftController draft,
    Watchlist list,
  ) async {
    final confirmed = await AppDialog.confirm(
      context,
      title: 'Delete watchlist?',
      message:
          '“${list.name}” and its scrips will be removed from your watchlists.',
      confirmLabel: 'Delete',
    );
    if (confirmed && context.mounted) draft.delete(list.id);
  }

  @override
  Widget build(BuildContext context) => GetBuilder<WatchlistDraftController>(
    tag: AppRoutes.manageWatchlists,
    builder: (draft) {
      final lists = draft.lists;
      return WatchlistDraftScaffold(
        title: 'Manage watchlists',
        draft: draft,
        saveLabel: 'Done',
        saveInHeader: true,
        onSave: draft.save,
        footerAction: OutlinedButton.icon(
          onPressed: draft.saving ? null : () => _name(context, draft),
          icon: const Icon(Icons.add, size: 16),
          label: const Text('Create watchlist'),
        ),
        body: lists.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: AppEmptyState(
                  icon: Icons.bookmark_border,
                  title: 'No watchlists',
                  message: 'Create a watchlist to start following scrips.',
                ),
              )
            : ReorderableListView.builder(
                buildDefaultDragHandles: false,
                itemCount: lists.length,
                onReorder: draft.reorderLists,
                footer: lists.length > 1
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sectionInset,
                        ),
                        child: Text(
                          'Hold the handle and drag to reorder watchlists.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      )
                    : null,
                itemBuilder: (context, index) {
                  final list = lists[index];
                  return Material(
                    key: ValueKey(list.id),
                    color: AppColors.surface,
                    child: Column(
                      children: [
                        ListTile(
                          minTileHeight: AppSpacing.quoteRowHeight,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                          ),
                          horizontalTitleGap: AppSpacing.xs,
                          leading: WatchlistDragHandle(
                            index: index,
                            label: 'Drag to reorder ${list.name}',
                          ),
                          title: Text(
                            list.name,
                            style: AppTypography.quoteSymbol,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${list.symbols.length} ${list.symbols.length == 1 ? 'scrip' : 'scrips'}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Rename ${list.name}',
                                icon: const AppIcon(
                                  AppGlyph.edit,
                                  size: 18,
                                  color: AppColors.textSecondary,
                                ),
                                onPressed: () => _name(context, draft, list),
                              ),
                              IconButton(
                                tooltip: 'Delete ${list.name}',
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: AppColors.negative,
                                  size: 18,
                                ),
                                onPressed: () => _delete(context, draft, list),
                              ),
                            ],
                          ),
                        ),
                        const Divider(),
                      ],
                    ),
                  );
                },
              ),
      );
    },
  );
}
