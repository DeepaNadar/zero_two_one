import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../controllers/watchlist_draft_controller.dart';
import '../widgets/watchlist_draft_scaffold.dart';
import '../widgets/watchlist_drag_handle.dart';
import '../widgets/watchlist_name_dialog.dart';
import 'stock_picker_view.dart';

class EditWatchlistView extends StatelessWidget {
  const EditWatchlistView({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<WatchlistDraftController>(
    tag: AppRoutes.editWatchlist,
    builder: (draft) => draft.editing == null
        ? const AppScaffold(
            title: 'Edit watchlist',
            body: Center(child: Text('Watchlist unavailable')),
          )
        : _Editor(draft: draft),
  );
}

class _Editor extends StatefulWidget {
  const _Editor({required this.draft});

  final WatchlistDraftController draft;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.draft.editing!.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<bool> _save() async {
    if (!_form.currentState!.validate()) return false;
    FocusScope.of(context).unfocus();
    final draft = widget.draft;
    draft.rename(draft.editId!, _name.text.trim());
    return draft.save();
  }

  Future<void> _pick() async {
    final draft = widget.draft;
    FocusScope.of(context).unfocus();
    final added = await StockPickerView.pick(draft.editing!.symbols);
    if (mounted && added != null) draft.addSymbols(added);
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final symbols = draft.editing!.symbols;
    return WatchlistDraftScaffold(
      title: 'Edit watchlist',
      draft: draft,
      saveLabel: 'Save changes',
      onSave: _save,
      body: ReorderableListView.builder(
        buildDefaultDragHandles: false,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        onReorder: draft.reorderSymbols,
        itemCount: symbols.length,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Form(
                key: _form,
                child: AppTextField(
                  label: 'Watchlist name',
                  labelAbove: true,
                  controller: _name,
                  onChanged: (name) => draft.rename(draft.editId!, name),
                  validator: validateWatchlistName,
                ),
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${symbols.length} ${symbols.length == 1 ? 'scrip' : 'scrips'}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _pick,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add scrips'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                      minimumSize: const Size(0, AppSpacing.tapTarget),
                      textStyle: AppTypography.action,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
          ],
        ),
        footer: symbols.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: AppEmptyState(
                  icon: Icons.bookmark_border,
                  title: 'No scrips in this watchlist',
                  message: 'Use Add scrips to build your list.',
                ),
              )
            : null,
        itemBuilder: (context, index) {
          final symbol = symbols[index];
          return Material(
            key: ValueKey(symbol),
            color: AppColors.surface,
            child: Column(
              children: [
                ListTile(
                  minTileHeight: AppSpacing.quoteRowHeight,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  horizontalTitleGap: AppSpacing.xs,
                  leading: IconButton(
                    onPressed: () => draft.removeSymbol(symbol),
                    tooltip: 'Remove $symbol',
                    icon: const Icon(
                      Icons.remove_circle_outline,
                      color: AppColors.negative,
                      size: 22,
                    ),
                  ),
                  title: Wrap(
                    spacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(symbol, style: AppTypography.quoteSymbol),
                      Text(
                        'NSE',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  trailing: WatchlistDragHandle(
                    index: index,
                    label: 'Drag to reorder $symbol',
                  ),
                ),
                const Divider(),
              ],
            ),
          );
        },
      ),
    );
  }
}
