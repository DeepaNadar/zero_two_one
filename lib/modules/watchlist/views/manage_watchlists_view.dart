import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/watchlist.dart';
import '../../../shared/widgets/app_dialog.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../controllers/watchlist_draft_controller.dart';
import '../widgets/watchlist_draft_scaffold.dart';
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
        onSave: draft.save,
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _name(context, draft),
                  icon: const Icon(Icons.add),
                  label: const Text('Create watchlist'),
                ),
              ),
            ),
            Expanded(
              child: lists.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: AppEmptyState(
                        icon: Icons.bookmark_border,
                        title: 'No watchlists',
                        message:
                            'Create a watchlist to start following scrips.',
                      ),
                    )
                  : ReorderableListView.builder(
                      buildDefaultDragHandles: false,
                      itemCount: lists.length,
                      onReorder: draft.reorderLists,
                      itemBuilder: (context, index) {
                        final list = lists[index];
                        return Material(
                          key: ValueKey(list.id),
                          color: AppColors.surface,
                          child: Column(
                            children: [
                              ListTile(
                                leading: ReorderableDragStartListener(
                                  index: index,
                                  child: const SizedBox(
                                    width: 48,
                                    height: 48,
                                    child: Icon(
                                      Icons.drag_handle,
                                      semanticLabel: 'Reorder watchlist',
                                    ),
                                  ),
                                ),
                                title: Text(
                                  list.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  '${list.symbols.length} ${list.symbols.length == 1 ? 'scrip' : 'scrips'}',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Rename ${list.name}',
                                      icon: const Icon(Icons.edit_outlined),
                                      onPressed: () =>
                                          _name(context, draft, list),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete ${list.name}',
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () =>
                                          _delete(context, draft, list),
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
            ),
          ],
        ),
      );
    },
  );
}
