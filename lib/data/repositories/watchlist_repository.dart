import 'dart:convert';
import 'dart:math';

import '../../core/storage/local_storage.dart';
import '../models/watchlist.dart';
import '../services/mock_api_service.dart';

final class WatchlistRepository {
  WatchlistRepository(this._storage);

  static const _key = 'watchlists.v1';
  static const maxNameLength = 32;
  final LocalStorage _storage;
  final Random _random = Random.secure();

  Watchlist create(String name) => Watchlist(
    id: List.generate(
      16,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join(),
    name: name.trim(),
  );

  Future<List<Watchlist>> load() async {
    final source = await _storage.read(_key);
    if (source == null || source.trim().isEmpty) return _defaultLists();

    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException {
      return _defaultLists();
    }
    if (decoded is! List) return _defaultLists();
    if (decoded.isEmpty) return const [];

    final ids = <String>{};
    final lists = <Watchlist>[];
    for (final row in decoded.whereType<Map<String, dynamic>>()) {
      final id = row['id'];
      final name = row['name'];
      final symbols = row['symbols'];
      if (id is! String ||
          id.trim().isEmpty ||
          name is! String ||
          name.trim().isEmpty ||
          !ids.add(id)) {
        continue;
      }
      lists.add(
        Watchlist(
          id: id,
          name: name.trim(),
          symbols: symbols is List
              ? symbols
                    .whereType<String>()
                    .where(MockApiService.symbols.contains)
                    .toSet()
              : const [],
        ),
      );
    }
    return lists.isEmpty ? _defaultLists() : List.unmodifiable(lists);
  }

  Future<void> save(List<Watchlist> lists) => _storage.write(
    _key,
    jsonEncode([
      for (final list in lists)
        {'id': list.id, 'name': list.name, 'symbols': list.symbols},
    ]),
  );

  List<Watchlist> _defaultLists() =>
      List.unmodifiable([Watchlist(id: 'default', name: 'Watchlist 1')]);
}
