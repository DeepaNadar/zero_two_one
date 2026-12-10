import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_action_bar.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_dialog.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../controllers/watchlist_draft_controller.dart';

class WatchlistDraftScaffold extends StatefulWidget {
  const WatchlistDraftScaffold({
    super.key,
    required this.title,
    required this.draft,
    required this.body,
    required this.saveLabel,
    required this.onSave,
    this.saveInHeader = false,
    this.footerAction,
  });

  final String title;
  final WatchlistDraftController draft;
  final Widget body;
  final String saveLabel;
  final Future<bool> Function() onSave;
  final bool saveInHeader;
  final Widget? footerAction;

  @override
  State<WatchlistDraftScaffold> createState() => _WatchlistDraftScaffoldState();
}

class _WatchlistDraftScaffoldState extends State<WatchlistDraftScaffold> {
  bool _confirming = false;

  Future<void> _discard() async {
    if (_confirming || widget.draft.saving) return;
    _confirming = true;
    final discard = await AppDialog.confirm(
      context,
      title: 'Discard changes?',
      message: 'Your unsaved changes will be lost.',
      confirmLabel: 'Discard',
    );
    _confirming = false;
    if (discard && mounted) Navigator.of(context).pop();
  }

  Future<void> _save() async {
    if (await widget.onSave() && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    return PopScope<void>(
      canPop: !draft.dirty && !draft.saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && draft.dirty) _discard();
      },
      child: AppScaffold(
        title: widget.title,
        toolbarHeight: AppSpacing.tapTarget,
        showHeaderDivider: false,
        backgroundColor: AppColors.surface,
        actions: widget.saveInHeader
            ? [
                TextButton(
                  onPressed: draft.saving ? null : _save,
                  child: Text(draft.saving ? 'Saving…' : widget.saveLabel),
                ),
              ]
            : null,
        body: Column(
          children: [
            Expanded(
              child: AbsorbPointer(absorbing: draft.saving, child: widget.body),
            ),
            AppActionBar(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sectionInset,
              ),
              error: draft.error,
              child:
                  widget.footerAction ??
                  AppButton(
                    label: widget.saveLabel,
                    onPressed: _save,
                    busy: draft.saving,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
