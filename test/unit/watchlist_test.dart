import 'package:flutter_test/flutter_test.dart';
import 'package:zero_two_one/core/errors/app_exception.dart';
import 'package:zero_two_one/core/storage/local_storage.dart';
import 'package:zero_two_one/data/repositories/watchlist_repository.dart';
import 'package:zero_two_one/modules/watchlist/controllers/watchlist_controller.dart';
import 'package:zero_two_one/modules/watchlist/controllers/watchlist_draft_controller.dart';

void main() {
  late _Storage storage;
  late WatchlistRepository repo;
  late WatchlistController saved;

  setUp(() async {
    storage = _Storage();
    repo = WatchlistRepository(storage);
    saved = WatchlistController(repo);
    await saved.load();
  });

  test(
    'creates, renames and reorders with stable IDs, then deletes active and last lists',
    () async {
      final firstId = saved.active!.id;
      final manage = WatchlistDraftController(saved);
      manage.create('Core');
      manage.create('Swing');
      final coreId = manage.lists[1].id;
      final swingId = manage.lists[2].id;
      expect({firstId, coreId, swingId}, hasLength(3));
      manage.rename(coreId, 'Long term');
      manage.reorderLists(2, 0);
      expect(saved.lists.map((list) => list.id), [firstId]);
      expect(await manage.save(), isTrue);
      expect(saved.lists.map((list) => list.id), [swingId, firstId, coreId]);
      expect(saved.lists.map((list) => list.name), [
        'Swing',
        'Watchlist 1',
        'Long term',
      ]);
      expect(saved.active!.id, firstId);

      final delete = WatchlistDraftController(saved);
      delete.delete(firstId);
      expect(await delete.save(), isTrue);
      expect(saved.active!.id, coreId);

      final removeAll = WatchlistDraftController(saved);
      removeAll.delete(swingId);
      removeAll.delete(coreId);
      expect(await removeAll.save(), isTrue);
      expect(saved.active, isNull);
      expect(await WatchlistRepository(storage).load(), isEmpty);
    },
  );

  test(
    'edits scrips in a draft and round-trips both types of ordering',
    () async {
      final first = saved.active!;
      final edit = WatchlistDraftController(saved, editId: first.id);
      edit.addSymbols(['TCS', 'INFY', 'TCS', 'INVALID', 'RELIANCE']);
      edit.removeSymbol('INFY');
      edit.reorderSymbols(1, 0);
      edit.rename(first.id, 'Intraday');
      expect(edit.editing!.symbols, ['RELIANCE', 'TCS']);
      expect(saved.active, same(first));
      expect(saved.active!.symbols, isEmpty);
      expect(await edit.save(), isTrue);

      await saved.createWithSymbol('Second', 'TCS');
      await saved.addSymbols(saved.active!.id, ['TCS', 'ICICIBANK', 'TCS']);
      final reorder = WatchlistDraftController(saved)..reorderLists(1, 0);
      expect(await reorder.save(), isTrue);
      final restored = await WatchlistRepository(storage).load();
      expect(restored[0].id, saved.lists[0].id);
      expect(restored[0].symbols, ['TCS']);
      expect(restored[1].id, first.id);
      expect(restored[1].name, 'Intraday');
      expect(restored[1].symbols, ['RELIANCE', 'TCS', 'ICICIBANK']);
    },
  );

  test(
    'recovers malformed data and filters invalid or duplicate entries',
    () async {
      storage.value = '{';
      expect((await repo.load()).single.name, 'Watchlist 1');
      storage.value = '''[
      {"id":"stable","name":"Saved","symbols":["TCS","x","TCS","ITC",17]},
      {"id":"stable","name":"Duplicate","symbols":[]},
      {"name":"Missing ID","symbols":[]},
      false
    ]''';
      final restored = (await repo.load()).single;
      expect(restored.id, 'stable');
      expect(restored.symbols, ['TCS', 'ITC']);
    },
  );

  test(
    'failed persistence leaves saved state intact and the draft retryable',
    () async {
      final draft = WatchlistDraftController(saved)..create('New');
      storage.failWrites = true;
      expect(await draft.save(), isFalse);
      expect(saved.lists, hasLength(1));
      expect(draft.error, isNotNull);
      storage.failWrites = false;
      expect(await draft.save(), isTrue);
      expect((await repo.load()).last.name, 'New');
    },
  );
}

class _Storage implements LocalStorage {
  String? value;
  bool failWrites = false;

  @override
  Future<String?> read(String key) async => value;

  @override
  Future<void> write(String key, String value) async {
    if (failWrites) throw const StorageException('Write failed.');
    this.value = value;
  }

  @override
  Future<void> remove(String key) async => value = null;
}
