import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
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
  });

  final String title;
  final WatchlistDraftController draft;
  final Widget body;
  final String saveLabel;
  final Future<bool> Function() onSave;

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
        body: Column(
          children: [
            Expanded(
              child: AbsorbPointer(absorbing: draft.saving, child: widget.body),
            ),
            const Divider(),
            ColoredBox(
              color: AppColors.surface,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (draft.error case final error?)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Text(
                          error,
                          style: const TextStyle(color: AppColors.negative),
                        ),
                      ),
                    Row(
                      children: [
                        TextButton(
                          onPressed: draft.saving
                              ? null
                              : () => Navigator.of(context).maybePop(),
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppButton(
                            label: widget.saveLabel,
                            onPressed: _save,
                            busy: draft.saving,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
