import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/errors/app_exception.dart';
import '../../../data/models/watchlist.dart';
import 'watchlist_controller.dart';

class WatchlistDraftController extends GetxController {
  WatchlistDraftController(this._saved, {this.editId})
    : _base = _saved.lists,
      _draft = [..._saved.lists];

  final WatchlistController _saved;
  final String? editId;
  final List<Watchlist> _base;
  final List<Watchlist> _draft;
  bool saving = false;
  String? error;

  List<Watchlist> get lists => List.unmodifiable(_draft);
  Watchlist? get editing =>
      _draft.firstWhereOrNull((list) => list.id == editId);
  bool get dirty {
    if (_base.length != _draft.length) return true;
    for (final (index, list) in _draft.indexed) {
      final original = _base[index];
      if (list.id != original.id ||
          list.name != original.name ||
          !listEquals(list.symbols, original.symbols)) {
        return true;
      }
    }
    return false;
  }

  void create(String name) {
    _draft.add(_saved.newWatchlist(name));
    update();
  }

  void delete(String id) {
    _draft.removeWhere((list) => list.id == id);
    update();
  }

  void rename(String id, String name) {
    final index = _draft.indexWhere((list) => list.id == id);
    if (index < 0 || _draft[index].name == name) return;
    final list = _draft[index];
    _draft[index] = list.copyWith(name: name);
    update();
  }

  void reorderLists(int oldIndex, int newIndex) {
    _reorder(_draft, oldIndex, newIndex);
    update();
  }

  void addSymbols(Iterable<String> symbols) {
    final list = editing;
    if (list == null) return;
    _setSymbols(WatchlistController.mergeSymbols(list.symbols, symbols));
  }

  void removeSymbol(String symbol) =>
      _setSymbols(editing!.symbols.where((value) => value != symbol));

  void reorderSymbols(int oldIndex, int newIndex) {
    final symbols = editing!.symbols.toList();
    _reorder(symbols, oldIndex, newIndex);
    _setSymbols(symbols);
  }

  void _setSymbols(Iterable<String> symbols) {
    final index = _draft.indexWhere((list) => list.id == editId);
    if (index < 0) return;
    _draft[index] = _draft[index].copyWith(symbols: symbols);
    update();
  }

  void _reorder<T>(List<T> items, int oldIndex, int newIndex) {
    final index = newIndex > oldIndex ? newIndex - 1 : newIndex;
    if (index == oldIndex) return;
    items.insert(index, items.removeAt(oldIndex));
  }

  Future<bool> save() async {
    if (saving) return false;
    saving = true;
    error = null;
    update();
    try {
      if (dirty) await _saved.commit(_base, lists);
      return true;
    } on AppException catch (exception) {
      error = exception.message;
      return false;
    } finally {
      saving = false;
      if (!isClosed) update();
    }
  }
}
