import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/core/storage/training_database.dart';
import 'package:round_by_round/core/sync/pending_changes_data_source.dart';
import 'package:round_by_round/features/routines/data/drift_routine_repository.dart';
import 'package:round_by_round/features/routines/data/routine_local_data_source.dart';
import 'package:round_by_round/features/routines/data/routine_mapper.dart';

import '../../support/test_auth_gateway.dart';

const _uid = 'account-a';

void main() {
  test('duplicate names, rename and tombstone persist with their latest outbox revisions', () async {
    final directory = await Directory.systemTemp.createTemp('routine_test_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/training.sqlite');
    final firstSession = _Storage(TrainingDatabase(NativeDatabase(file)));

    final repository = firstSession.repository;
    const benchPress = 'builtin:barbell_bench_press';
    const treadmillRun = 'builtin:treadmill_run';
    await repository.create(
      uid: _uid,
      name: '  Strength  ',
      exerciseIds: [benchPress, treadmillRun],
    );
    final older = (await repository.watchAll(_uid).first).single;
    await repository.create(uid: _uid, name: 'Strength');
    final initialList = await repository.watchAll(_uid).first;
    expect(initialList.map((routine) => routine.name), [
      'Strength',
      'Strength',
    ]);
    final newer = initialList.first;
    expect(initialList.last.routineId, older.routineId);
    expect(newer.routineId, isNot(older.routineId));
    expect(await repository.get(_uid, older.routineId), older);

    final oldRevision = (await firstSession.outbox.readPendingChanges(_uid, 32))
        .singleWhere(
          (pendingChange) => pendingChange.documentId == older.routineId,
        );
    await repository.update(
      uid: _uid,
      routineId: older.routineId,
      name: '  Strength B  ',
      exerciseIds: [treadmillRun, benchPress],
    );
    expect(await firstSession.outbox.removeSyncedChange(oldRevision), 0);
    await firstSession.database.close();

    final reopened = _Storage(TrainingDatabase(NativeDatabase(file)));
    addTearDown(reopened.database.close);
    expect(await reopened.repository.watchAll(_uid).first, [
      newer,
      older.copyWith(
        name: 'Strength B',
        exerciseIds: [treadmillRun, benchPress],
      ),
    ]);
    await reopened.repository.remove(_uid, newer.routineId);
    expect(await reopened.repository.watchAll(_uid).first, [
      older.copyWith(
        name: 'Strength B',
        exerciseIds: [treadmillRun, benchPress],
      ),
    ]);
    await expectLater(
      reopened.repository.update(
        uid: _uid,
        routineId: newer.routineId,
        name: 'Revive',
        exerciseIds: [],
      ),
      throwsStateError,
    );

    final requests = await reopened.outbox.readPendingChanges(_uid, 32);
    final renamed = requests.singleWhere(
      (pendingChange) => pendingChange.documentId == older.routineId,
    );
    final removed = requests.singleWhere(
      (pendingChange) => pendingChange.documentId == newer.routineId,
    );
    expect(reopened.outbox.decodeDocumentData(renamed), {
      ...firstSession.outbox.decodeDocumentData(oldRevision),
      'name': 'Strength B',
      'exerciseIds': [treadmillRun, benchPress],
    });
    expect(
      reopened.outbox.decodeDocumentData(removed)['deletedAt'],
      isA<DateTime>(),
    );

    reopened.auth.emitSession('account-b');
    expect(await reopened.repository.watchAll('account-b').first, isEmpty);
    expect(await reopened.repository.get('account-b', older.routineId), isNull);
    await expectLater(
      reopened.repository.get(_uid, older.routineId),
      throwsStateError,
    );
    await expectLater(
      reopened.repository.watchAll(_uid).first,
      throwsStateError,
    );
    await expectLater(
      reopened.repository.remove(_uid, older.routineId),
      throwsStateError,
    );
  });

  test(
    'rolls back writes on enqueue failure or an account change before commit',
    () async {
      final storage = _Storage(TrainingDatabase(NativeDatabase.memory()));
      addTearDown(storage.database.close);
      await expectLater(
        storage.repository.create(uid: _uid, name: ' \t '),
        throwsArgumentError,
      );

      await storage.database.customStatement('''
      CREATE TRIGGER reject_routine_enqueue BEFORE INSERT ON pending_changes
      BEGIN
        SELECT RAISE(ABORT, 'test enqueue failure');
      END
    ''');
      await expectLater(
        storage.repository.create(uid: _uid, name: 'Unsaved'),
        throwsA(isA<SqliteException>()),
      );
      expect(await storage.repository.watchAll(_uid).first, isEmpty);
      expect(await storage.outbox.readPendingChanges(_uid, 32), isEmpty);

      await storage.database.customStatement(
        'DROP TRIGGER reject_routine_enqueue',
      );
      await storage.local.create(
        uid: _uid,
        routineId: 'routine_00000000000000000001',
        name: 'Saved',
        exerciseIds: const ['builtin:row'],
        requireActiveUser: () {},
      );
      var checks = 0;
      await expectLater(
        storage.repository.create(
          uid: _uid,
          name: 'Duplicate',
          exerciseIds: const ['builtin:row', 'builtin:row'],
        ),
        throwsArgumentError,
      );
      final outboxBefore = await storage.outbox.readPendingChanges(_uid, 32);
      await expectLater(
        storage.local.update(
          uid: _uid,
          routineId: 'routine_00000000000000000001',
          name: 'Unsaved',
          exerciseIds: const ['builtin:pull_up'],
          requireActiveUser: () {
            if (++checks == 2) storage.auth.emitSession('account-b');
            if (storage.auth.currentUserId != _uid) {
              throw StateError('Account changed');
            }
          },
        ),
        throwsStateError,
      );
      expect(await storage.outbox.readPendingChanges(_uid, 32), outboxBefore);
      storage.auth.emitSession(_uid);
      expect(
        (await storage.repository.watchAll(_uid).first).single.name,
        'Saved',
      );
    },
  );

  test(
    'applies a valid remote tombstone without enqueueing or reviving it',
    () async {
      final storage = _Storage(TrainingDatabase(NativeDatabase.memory()));
      addTearDown(storage.database.close);
      const id = 'routine_00000000000000000001';
      final live = {
        'name': 'Remote',
        'createdAt': DateTime.utc(2026),
        'deletedAt': null,
      };
      expect(
        storage.local.prepareIncoming(_uid, id, {...live, 'name': ' '}),
        isNull,
      );
      expect(
        storage.local.prepareIncoming(_uid, id, {...live, 'revision': 1}),
        isNull,
      );

      for (final invalidExerciseIds in [
        null,
        ['builtin:row', 'builtin:row'],
        ['custom_bad-id'],
        [42],
      ]) {
        expect(
          storage.local.prepareIncoming(_uid, id, {
            ...live,
            'exerciseIds': invalidExerciseIds,
          }),
          isNull,
        );
      }

      final legacy = storage.local.prepareIncoming(_uid, id, live)!;
      await storage.database.transaction(legacy.apply);
      expect((await storage.repository.get(_uid, id))!.exerciseIds, isEmpty);

      final deleted = storage.local.prepareIncoming(_uid, id, {
        ...live,
        'deletedAt': DateTime.utc(2026, 2),
      })!;
      expect(deleted.isDeleted, isTrue);
      await storage.database.transaction(deleted.apply);
      final incomingLive = storage.local.prepareIncoming(_uid, id, live)!;
      await storage.database.transaction(incomingLive.apply);
      expect(await storage.repository.get(_uid, id), isNull);
      expect(await storage.outbox.readPendingChanges(_uid, 32), isEmpty);
    },
  );
}

class _Storage {
  _Storage(this.database) {
    final mapper = RoutineMapper();
    outbox = PendingChangesDataSource(database);
    local = RoutineLocalDataSource(database, outbox, mapper);
    repository = DriftRoutineRepository(local, mapper, auth);
  }

  final TrainingDatabase database;
  final auth = TestAuthGateway(userId: _uid);
  late final PendingChangesDataSource outbox;
  late final RoutineLocalDataSource local;
  late final DriftRoutineRepository repository;
}
