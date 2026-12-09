import 'dart:async';

import 'package:get/get.dart';

import '../../../core/errors/app_exception.dart';
import '../../../data/models/watchlist.dart';
import '../../../data/repositories/watchlist_repository.dart';
import '../../../data/services/mock_api_service.dart';

class WatchlistController extends GetxController {
  WatchlistController(this._repository);

  final WatchlistRepository _repository;
  List<Watchlist> _lists = const [];
  List<Watchlist> get lists => _lists;
  String? _selectedId;
  Watchlist? get active =>
      _lists.firstWhereOrNull((list) => list.id == _selectedId);
  bool loading = false;
  bool _saving = false;
  String? error;

  @override
  void onInit() {
    super.onInit();
    unawaited(load());
  }

  Future<void> load() async {
    if (loading || _saving) return;
    loading = true;
    error = null;
    update();
    try {
      _lists = await _repository.load();
      _selectedId = _lists.firstOrNull?.id;
    } on AppException catch (exception) {
      error = exception.message;
    } finally {
      loading = false;
      if (!isClosed) update();
    }
  }

  void select(String id) {
    if (_selectedId == id || !_lists.any((list) => list.id == id)) return;
    _selectedId = id;
    update();
  }

  Watchlist newWatchlist(String name) => _repository.create(name);

  static List<String> mergeSymbols(
    Iterable<String> current,
    Iterable<String> added,
  ) => {...current, ...added.where(MockApiService.symbols.contains)}.toList();

  Future<void> addSymbols(String id, Iterable<String> symbols) {
    final base = _lists;
    final target = base.firstWhereOrNull((list) => list.id == id);
    if (target == null) {
      throw const ValidationException('This watchlist is no longer available.');
    }
    return commit(base, [
      for (final list in base)
        if (list.id == id)
          list.copyWith(symbols: mergeSymbols(list.symbols, symbols))
        else
          list,
    ]);
  }

  Future<void> createWithSymbol(String name, String symbol) {
    final base = _lists;
    final list = newWatchlist(
      name,
    ).copyWith(symbols: mergeSymbols([], [symbol]));
    return commit(base, [...base, list]);
  }

  Future<void> commit(List<Watchlist> base, List<Watchlist> next) async {
    if (loading || error != null || _saving || !identical(base, _lists)) {
      throw const ValidationException(
        'Watchlists changed. Reopen the editor and try again.',
      );
    }
    _saving = true;
    final snapshot = List<Watchlist>.unmodifiable(next);
    try {
      await _repository.save(snapshot);
      final previousIndex = _lists.indexWhere((list) => list.id == _selectedId);
      _lists = snapshot;
      if (active == null) {
        _selectedId = snapshot.isEmpty
            ? null
            : snapshot[previousIndex.clamp(0, snapshot.length - 1)].id;
      }
      if (!isClosed) update();
    } finally {
      _saving = false;
    }
  }
}
