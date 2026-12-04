import 'dart:async';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/app/sync/sync_service.dart';
import 'package:round_by_round/core/storage/training_database.dart';
import 'package:round_by_round/core/sync/firestore_sync_data_source.dart';
import 'package:round_by_round/core/sync/pending_changes_data_source.dart';
import 'package:round_by_round/core/sync/sync_metadata_data_source.dart';
import 'package:round_by_round/features/exercises/data/custom_exercise_local_data_source.dart';
import 'package:round_by_round/features/exercises/data/custom_exercise_mapper.dart';

const _collection = CustomExerciseLocalDataSource.collection;
const _first = 'custom_00000000000000000001';
const _second = 'custom_00000000000000000002';
const _third = 'custom_00000000000000000003';
const _fourth = 'custom_00000000000000000004';

void main() {
  for (final rejectOld in [false, true]) {
    testWidgets(
      'keeps a newer revision when the old write ${rejectOld ? 'is rejected' : 'succeeds'}',
      (tester) async {
        final app = _Fixture();
        addTearDown(app.close);
        final oldWrite = Completer<bool>();
        final newWrite = Completer<bool>();
        app.cloud.onWrite = (_, _, id, payload) async =>
            payload['name'] == 'Old' ? oldWrite.future : newWrite.future;

        await app.pending.enqueue('a', _collection, _first, _payload('Old'));
        app.start();
        await tester.pump();
        expect(app.cloud.operations, ['write a/$_first Old']);

        await app.pending.enqueue('a', _collection, _first, _payload('New'));
        final current = (await app.pending.readBatch('a', 32)).single;
        await tester.pump();
        expect(app.cloud.operations, hasLength(1));
        if (rejectOld) {
          oldWrite.completeError(
            const FirestoreSyncFailure('invalid-argument'),
          );
        } else {
          oldWrite.complete(true);
        }

        await tester.pump();
        expect(app.cloud.operations, [
          'write a/$_first Old',
          'pull a/$_collection null',
          'write a/$_first New',
        ]);
        expect(await app.pending.isCurrent(current), isTrue);
        newWrite.complete(true);
        await tester.pump();
        expect(await app.pending.readBatch('a', 32), isEmpty);
        expect(app.internet.active, 0);
      },
    );
  }

  testWidgets(
    'retains offline work and throttles push failures despite outbox notifications',
    (tester) async {
      final app = _Fixture()..internet.available = false;
      addTearDown(app.close);
      var fail = true;
      app.cloud.onWrite = (_, _, id, _) async {
        if (id == _second && fail) {
          throw const FirestoreSyncFailure('unavailable');
        }
        return true;
      };
      app.cloud.onPull = (_, _, _) async => [
        (id: _third, updatedAt: 50, data: _payload('Cloud edit')),
      ];
      for (final id in [_first, _second, _third]) {
        await app.pending.enqueue('a', _collection, id, _payload(id));
      }
      final first = (await app.pending.readBatch('a', 1)).single;
      await app.pending.block(first);
      app.start();
      await tester.pump(const Duration(minutes: 1));
      expect(app.internet.active, 1);
      expect(app.cloud.operations, isEmpty);
      expect(await app.pending.isCurrent(first), isTrue);

      app.internet.setAvailable(true);
      await tester.pump();
      expect(app.cloud.operations, [
        'write a/$_first $_first',
        'write a/$_second $_second',
        'pull a/$_collection null',
      ]);
      expect(await app.read(_third), isNull);
      expect(await app.metadata.read('a', _collection), 50);
      await app.pending.enqueue('a', _collection, _fourth, _payload(_fourth));
      await tester.pump(const Duration(seconds: 29));
      expect(app.cloud.operations, hasLength(3));
      await tester.pump(const Duration(seconds: 1));
      expect(app.cloud.operations.last, 'write a/$_second $_second');
      expect(app.cloud.operations, hasLength(4));

      app.internet.setAvailable(false);
      await tester.pump(const Duration(minutes: 2));
      expect(app.cloud.operations, hasLength(4));
      fail = false;
      app.internet.setAvailable(true);
      await tester.pump();
      expect(app.cloud.operations.skip(4), [
        'write a/$_second $_second',
        'write a/$_third $_third',
        'write a/$_fourth $_fourth',
      ]);
      expect(app.internet.active, 0);
      await app.pending.enqueue('a', _collection, _first, _payload('Again'));
      await tester.pump();
      expect(app.cloud.operations.last, 'write a/$_first Again');
      expect(app.internet.active, 0);
    },
  );

  for (final withError in [false, true]) {
    testWidgets(
      'restarts a monitor that ${withError ? 'fails' : 'closes'} while work is pending',
      (tester) async {
        final app = _Fixture()..internet.available = false;
        addTearDown(app.close);
        app.start();
        await tester.pump();
        app.internet.end(withError: withError);
        await tester.pump();

        app.internet.setAvailable(true);
        await app.pending.enqueue('a', _collection, _first, _payload('Saved'));
        await tester.pump(const Duration(seconds: 29));
        expect(app.internet.active, 0);
        expect(app.cloud.operations, isEmpty);

        await tester.pump(const Duration(seconds: 1));
        expect(app.cloud.operations, [
          'write a/$_first Saved',
          'pull a/$_collection null',
        ]);
        expect(app.internet.active, 0);
      },
    );
  }

  testWidgets(
    'pauses networking when inactive and pulls only after backgrounding',
    (tester) async {
      final app = _Fixture();
      addTearDown(app.close);
      app.start();
      await tester.pump();
      expect(app.cloud.operations, ['pull a/$_collection null']);

      app.service.setLifecycle(AppLifecycleState.inactive);
      await app.pending.enqueue('a', _collection, _first, _payload('Saved'));
      await tester.pump();
      expect(app.internet.active, 0);
      expect(app.cloud.operations, hasLength(1));

      app.service.setLifecycle(AppLifecycleState.resumed);
      await tester.pump();
      expect(app.cloud.operations, [
        'pull a/$_collection null',
        'write a/$_first Saved',
      ]);

      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
      ]) {
        app.service.setLifecycle(state);
      }
      await tester.pump();
      expect(app.cloud.operations, hasLength(2));

      app.service.setLifecycle(AppLifecycleState.resumed);
      await tester.pump();
      expect(app.cloud.operations, [
        'pull a/$_collection null',
        'write a/$_first Saved',
        'pull a/$_collection null',
      ]);
    },
  );

  test('reactivates blocked once per session and discards a late result after account change', () async {
    final app = _Fixture();
    addTearDown(app.close);
    final initialPull = Completer<void>();
    final resumedPull = Completer<void>();
    final nextAccountPull = Completer<void>();
    final delayedWrite = Completer<bool>();
    final replayStarted = Completer<void>();
    var sendsForA = 0;
    app.cloud.onWrite = (uid, _, _, _) async {
      if (uid != 'a') return true;
      sendsForA++;
      if (sendsForA == 1) {
        throw const FirestoreSyncFailure('invalid-argument');
      }
      replayStarted.complete();
      return delayedWrite.future;
    };
    app.cloud.onPull = (uid, _, _) async {
      if (uid == 'b') {
        nextAccountPull.complete();
      } else if (!initialPull.isCompleted) {
        initialPull.complete();
      } else {
        resumedPull.complete();
      }
      return [];
    };

    await app.pending.enqueue('a', _collection, _first, _payload('A'));
    final blocked = (await app.pending.readBatch('a', 32)).single;
    await app.pending.block(blocked);
    await app.pending.enqueue('b', _collection, _second, _payload('B'));
    app.start();
    await initialPull.future;
    expect(sendsForA, 1);
    expect(await app.pending.contains('a', _collection, _first), isTrue);

    app.service.setAccount('a');
    app.service.setLifecycle(AppLifecycleState.paused);
    app.service.setLifecycle(AppLifecycleState.resumed);
    await resumedPull.future;
    expect(sendsForA, 1);
    app.service.setAccount(null);
    app.service.setAccount('a');
    await replayStarted.future;
    expect(sendsForA, 2);
    expect(await app.pending.isCurrent(blocked), isTrue);

    app.currentUid = 'b';
    app.service.setAccount('b');
    expect((await app.pending.readBatch('b', 32)).single.documentId, _second);
    expect(
      app.cloud.operations.where((event) => event.startsWith('write b')),
      isEmpty,
    );
    delayedWrite.complete(true);
    await nextAccountPull.future;
    expect(await app.pending.isCurrent(blocked), isTrue);
    expect(await app.pending.readBatch('b', 32), isEmpty);
  }, timeout: const Timeout(Duration(seconds: 10)));

  testWidgets(
    'applies confirmed deletion and protects requests from malformed or live data',
    (tester) async {
      final app = _Fixture();
      addTearDown(app.close);
      app.cloud.onWrite = (_, _, _, _) async =>
          throw const FirestoreSyncFailure('invalid-argument');
      final tombstone = {
        ..._payload('Deleted'),
        'deletedAt': DateTime.utc(2026, 2),
      };
      await app.seed(_first, _payload('Local edit'));
      await app.seed(_second, tombstone);
      await app.seed(_third, _payload('Keep me'));
      await app.pending.enqueue(
        'a',
        _collection,
        _first,
        _payload('Local edit'),
      );
      await app.pending.enqueue('a', _collection, _second, tombstone);
      await app.pending.enqueue('a', _collection, _third, _payload('Keep me'));
      app.cloud.onPull = (_, _, previous) async {
        if (previous != null) {
          return [
            (id: _fourth, updatedAt: 25, data: _payload('Updated')),
            (id: _first, updatedAt: null, data: tombstone),
          ];
        }
        return [
          (id: _first, updatedAt: 10, data: _payload('Cloud edit')),
          (id: _second, updatedAt: 11, data: tombstone),
          (id: _third, updatedAt: 20, data: {...tombstone, 'name': 5}),
          (id: _fourth, updatedAt: 12, data: _payload('New')),
        ];
      };

      app.start();
      await tester.pump();
      expect(await app.metadata.read('a', _collection), 20);
      expect(await app.pending.contains('a', _collection, _first), isTrue);
      expect(await app.pending.contains('a', _collection, _second), isFalse);
      expect(await app.pending.contains('a', _collection, _third), isTrue);
      expect((await app.read(_first))?.name, 'Local edit');
      expect(await app.read(_second), isNull);
      expect((await app.read(_third))?.name, 'Keep me');

      app.service.setLifecycle(AppLifecycleState.paused);
      app.service.setLifecycle(AppLifecycleState.resumed);
      await tester.pump();
      expect(app.cloud.operations.last, 'pull a/$_collection 20');
      expect((await app.read(_fourth))?.name, 'Updated');
      expect(await app.metadata.read('a', _collection), 20);
      expect(await app.pending.contains('a', _collection, _first), isTrue);
    },
  );

  testWidgets(
    'a rejected push can confirm a tombstone without moving the pull checkpoint',
    (tester) async {
      final app = _Fixture();
      addTearDown(app.close);
      await app.seed(_first, _payload('Local edit'));
      await app.pending.enqueue(
        'a',
        _collection,
        _first,
        _payload('Local edit'),
      );
      await app.metadata.save('a', _collection, 55);
      app.cloud.onWrite = (_, _, _, _) async =>
          throw const FirestoreSyncFailure('permission-denied');
      app.cloud.onRead = (_, _, id) async => (
        id: id,
        updatedAt: 1000,
        data: {..._payload('Tombstone'), 'deletedAt': DateTime.utc(2026, 2)},
      );

      app.start();
      await tester.pump();
      expect(app.cloud.operations, [
        'write a/$_first Local edit',
        'read a/$_first',
        'pull a/$_collection 55',
      ]);
      expect(await app.read(_first), isNull);
      expect(await app.pending.contains('a', _collection, _first), isFalse);
      expect(await app.metadata.read('a', _collection), 55);
    },
  );

  testWidgets(
    'a failed checkpoint rolls back its collection and retries only that collection',
    (tester) async {
      final app = _Fixture(otherCollection: 'other');
      addTearDown(app.close);
      await app.database.customStatement('''
        CREATE TRIGGER fail_checkpoint BEFORE INSERT ON sync_metadata
        WHEN new.collection = 'customExercises'
        BEGIN
          SELECT RAISE(ABORT, 'test checkpoint failure');
        END
      ''');
      app.cloud.onPull = (_, collection, _) async => [
        (
          id: collection == _collection ? _first : _second,
          updatedAt: 15,
          data: _payload(collection),
        ),
      ];
      app.start();
      await tester.pump();
      expect(await app.read(_first), isNull);
      expect(await app.metadata.read('a', _collection), isNull);
      expect(await app.metadata.read('a', 'other'), 15);
      expect((await app.read(_second))?.name, 'other');
      await app.database.customStatement('DROP TRIGGER fail_checkpoint');

      await tester.pump(const Duration(seconds: 30));
      expect(await app.metadata.read('a', _collection), 15);
      expect(app.cloud.operations, [
        'pull a/$_collection null',
        'pull a/other null',
        'pull a/$_collection null',
      ]);
      expect(app.internet.active, 0);
    },
  );
}

Map<String, Object?> _payload(String name) => {
  'name': name,
  'group': 'cardio',
  'trackingType': 'duration',
  'equipment': null,
  'note': null,
  'createdAt': DateTime.utc(2026),
  'deletedAt': null,
};

final class _Fixture {
  _Fixture({String? otherCollection}) {
    pending = PendingChangesDataSource(database);
    metadata = SyncMetadataDataSource(database);
    local = CustomExerciseLocalDataSource(
      database,
      pending,
      CustomExerciseMapper(),
    );
    service = SyncService(
      database,
      pending,
      metadata,
      cloud,
      {
        _collection: local.prepareIncoming,
        ?otherCollection: local.prepareIncoming,
      },
      currentUserId: () => currentUid,
      watchInternet: internet.watch,
    );
  }

  final database = TrainingDatabase(NativeDatabase.memory());
  final cloud = _Cloud();
  final internet = _Internet();
  late final PendingChangesDataSource pending;
  late final SyncMetadataDataSource metadata;
  late final CustomExerciseLocalDataSource local;
  late final SyncService service;
  String? currentUid = 'a';

  void start() {
    service.setAccount(currentUid);
    service.setLifecycle(AppLifecycleState.resumed);
  }

  Future<CustomExerciseRow?> read(String id) =>
      (database.select(database.customExercises)..where(
            (row) =>
                row.uid.equals('a') &
                row.exerciseId.equals(id) &
                row.deletedAt.isNull(),
          ))
          .getSingleOrNull();

  Future<void> seed(String id, Map<String, Object?> data) =>
      database.transaction(local.prepareIncoming('a', id, data)!.apply);

  Future<void> close() async {
    service.stop();
    await database.close();
  }
}

final class _Internet {
  bool available = true;
  StreamController<bool>? _listener;

  int get active => _listener == null ? 0 : 1;

  Stream<bool> watch() {
    final controller = StreamController<bool>();
    controller.onListen = () {
      expectSync(_listener, isNull);
      _listener = controller;
      controller.add(available);
    };
    controller.onCancel = () {
      _listener = null;
    };
    return controller.stream;
  }

  void end({required bool withError}) {
    final listener = _listener!;
    if (withError) listener.addError(StateError('Monitor failed'));
    unawaited(listener.close());
  }

  void setAvailable(bool value) {
    available = value;
    _listener?.add(value);
  }
}

final class _Cloud implements FirestoreSyncDataSource {
  final operations = <String>[];
  Future<bool> Function(String, String, String, Map<String, Object?>)? onWrite;
  Future<List<CloudSyncDocument>> Function(String, String, int?)? onPull;
  Future<CloudSyncDocument?> Function(String, String, String)? onRead;

  @override
  Future<bool> write(
    String uid,
    String collection,
    String id,
    Map<String, Object?> payload, {
    required bool Function() canStart,
  }) async {
    if (!canStart()) return false;
    operations.add('write $uid/$id ${payload['name']}');
    return await onWrite?.call(uid, collection, id, payload) ?? true;
  }

  @override
  Future<List<CloudSyncDocument>> pull(
    String uid,
    String collection,
    int? lastPulledAt,
  ) async {
    operations.add('pull $uid/$collection $lastPulledAt');
    return await onPull?.call(uid, collection, lastPulledAt) ?? [];
  }

  @override
  Future<CloudSyncDocument?> readDocument(
    String uid,
    String collection,
    String id,
  ) async {
    operations.add('read $uid/$id');
    return await onRead?.call(uid, collection, id);
  }
}
