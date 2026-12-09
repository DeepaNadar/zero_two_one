import 'package:flutter/material.dart';

import '../../../data/repositories/watchlist_repository.dart';

String? validateWatchlistName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Enter a watchlist name.';
  if (name.characters.length > WatchlistRepository.maxNameLength) {
    return 'Use ${WatchlistRepository.maxNameLength} characters or fewer.';
  }
  return null;
}

Future<String?> showWatchlistNameDialog(
  BuildContext context, {
  String? currentName,
}) => showDialog<String>(
  context: context,
  builder: (context) => _WatchlistNameDialog(currentName: currentName),
);

class _WatchlistNameDialog extends StatefulWidget {
  const _WatchlistNameDialog({this.currentName});

  final String? currentName;

  @override
  State<_WatchlistNameDialog> createState() => _WatchlistNameDialogState();
}

class _WatchlistNameDialogState extends State<_WatchlistNameDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.currentName);

  void _submit() {
    if (_form.currentState!.validate()) {
      Navigator.of(context).pop(_name.text.trim());
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(
      widget.currentName == null ? 'Create watchlist' : 'Rename watchlist',
    ),
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _name,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Watchlist name'),
        validator: validateWatchlistName,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => _submit(),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _submit,
        child: Text(widget.currentName == null ? 'Create' : 'Rename'),
      ),
    ],
  );
}
