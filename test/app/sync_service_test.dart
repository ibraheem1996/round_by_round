import 'dart:async';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/app/sync/sync_service.dart';
import 'package:round_by_round/core/storage/tables/pending_changes.dart';
import 'package:round_by_round/core/storage/training_database.dart';
import 'package:round_by_round/core/sync/firestore_sync_data_source.dart';
import 'package:round_by_round/core/sync/pending_changes_data_source.dart';
import 'package:round_by_round/core/sync/sync_metadata_data_source.dart';
import 'package:round_by_round/features/exercises/data/asset_exercise_catalog_repository.dart';
import 'package:round_by_round/features/exercises/data/custom_exercise_local_data_source.dart';
import 'package:round_by_round/features/exercises/data/custom_exercise_mapper.dart';
import 'package:round_by_round/features/routines/data/routine_local_data_source.dart';
import 'package:round_by_round/features/routines/data/routine_mapper.dart';
import 'package:round_by_round/features/routines/domain/routine.dart';
import 'package:round_by_round/features/exercises/domain/exercise_definition.dart';
import 'package:round_by_round/features/workouts/data/workout_local_data_source.dart';
import 'package:round_by_round/features/workouts/data/workout_session_exercise_mapper.dart';
import 'package:round_by_round/features/workouts/domain/workout_drop.dart';
import 'package:round_by_round/features/workouts/domain/workout_finish.dart';
import 'package:round_by_round/features/workouts/domain/workout_session.dart';
import 'package:round_by_round/features/workouts/domain/workout_session_exercise.dart';
import 'package:round_by_round/features/workouts/domain/workout_set.dart';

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

        await app.savePending('a', _first, _payload('Old'));
        app.start();
        await tester.pump();
        expect(app.cloud.operations, ['write a/$_first Old']);

        await app.savePending('a', _first, _payload('New'));
        final current = (await app.pending.readPendingChanges('a', 32)).single;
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
        expect(await app.pending.isCurrentPendingChange(current), isTrue);
        newWrite.complete(true);
        await tester.pump();
        expect(await app.pending.readPendingChanges('a', 32), isEmpty);
      },
    );
  }

  testWidgets(
    'retains offline work and throttles push failures despite outbox notifications',
    (tester) async {
      final app = _Fixture()..internet.value = false;
      addTearDown(app.close);
      var fail = true;
      app.cloud.onWrite = (_, _, id, _) async {
        if (id == _second && fail) {
          throw const FirestoreSyncFailure('unavailable');
        }
        return true;
      };
      app.cloud.onPull = (_, _, _) async => [
        (
          documentId: _third,
          updatedAt: 50,
          documentData: _payload('Cloud edit'),
        ),
      ];
      for (final id in [_first, _second, _third]) {
        await app.savePending('a', id, _payload(id));
      }
      final first = (await app.pending.readPendingChanges('a', 1)).single;
      await app.pending.markAsBlocked(first);
      app.start();
      await tester.pump(const Duration(minutes: 1));

      expect(app.cloud.operations, isEmpty);
      expect(await app.pending.isCurrentPendingChange(first), isTrue);

      app.internet.value = true;
      await tester.pump();
      expect(app.cloud.operations, [
        'write a/$_first $_first',
        'write a/$_second $_second',
        'pull a/$_collection null',
      ]);
      expect(await app.read(_third), isNull);
      expect(await app.metadata.readLastPulledAt('a', _collection), isNull);
      await app.savePending('a', _fourth, _payload(_fourth));
      await tester.pump(const Duration(seconds: 29));
      expect(app.cloud.operations, hasLength(3));
      await tester.pump(const Duration(seconds: 1));
      expect(app.cloud.operations.last, 'write a/$_second $_second');
      expect(app.cloud.operations, hasLength(4));

      app.internet.value = false;
      await tester.pump(const Duration(minutes: 2));
      expect(app.cloud.operations, hasLength(4));
      fail = false;
      app.internet.value = true;
      await tester.pump();
      expect(app.cloud.operations.skip(4), [
        'write a/$_second $_second',
        'write a/$_third $_third',
        'write a/$_fourth $_fourth',
      ]);

      await app.savePending('a', _first, _payload('Again'));
      await tester.pump();
      expect(app.cloud.operations.last, 'write a/$_first Again');
    },
  );

  testWidgets('blocks a malformed outbox entry and continues the batch', (
    tester,
  ) async {
    final app = _Fixture();
    addTearDown(app.close);
    await app.savePending('a', _first, _payload('Malformed'));
    final invalid = (await app.pending.readPendingChanges('a', 1)).single;
    await app.database.customStatement(
      'UPDATE pending_changes SET payload = ? WHERE revision = ?',
      ['{', invalid.revision],
    );
    await app.savePending('a', _second, _payload('Valid'));

    app.start();
    await tester.pump();

    expect(app.cloud.operations, [
      'write a/$_second Valid',
      'pull a/$_collection null',
    ]);
    final blocked = await app.database
        .select(app.database.pendingChanges)
        .getSingle();
    expect(blocked.revision, invalid.revision);
    expect(blocked.status, PendingChangeStatus.blocked);
  });

  test('listens for connectivity until the sync service stops', () {
    final app = _Fixture();
    addTearDown(app.close);

    expect(app.internet.isObserved, isTrue);
    app.service.setLifecycle(AppLifecycleState.paused);
    expect(app.internet.isObserved, isTrue);

    app.service.stop();
    expect(app.internet.isObserved, isFalse);
  });

  testWidgets(
    'pauses networking when inactive and pulls only after backgrounding',
    (tester) async {
      final app = _Fixture();
      addTearDown(app.close);
      app.start();
      await tester.pump();
      expect(app.cloud.operations, ['pull a/$_collection null']);

      app.service.setLifecycle(AppLifecycleState.inactive);
      await app.savePending('a', _first, _payload('Saved'));
      await tester.pump();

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

    await app.savePending('a', _first, _payload('A'));
    final blocked = (await app.pending.readPendingChanges('a', 32)).single;
    await app.pending.markAsBlocked(blocked);
    await app.savePending('b', _second, _payload('B'));
    app.start();
    await initialPull.future;
    expect(sendsForA, 1);
    expect(await app.pending.hasLocalChange('a', _collection, _first), isTrue);

    app.service.setAccount('a');
    app.service.setLifecycle(AppLifecycleState.paused);
    app.service.setLifecycle(AppLifecycleState.resumed);
    await resumedPull.future;
    expect(sendsForA, 1);
    app.service.setAccount(null);
    app.service.setAccount('a');
    await replayStarted.future;
    expect(sendsForA, 2);
    expect(await app.pending.isCurrentPendingChange(blocked), isTrue);

    app.currentUid = 'b';
    app.service.setAccount('b');
    expect(
      (await app.pending.readPendingChanges('b', 32)).single.documentId,
      _second,
    );
    expect(
      app.cloud.operations.where((event) => event.startsWith('write b')),
      isEmpty,
    );
    delayedWrite.complete(true);
    await nextAccountPull.future;
    expect(await app.pending.isCurrentPendingChange(blocked), isTrue);
    expect(await app.pending.readPendingChanges('b', 32), isEmpty);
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
      await app.savePending('a', _first, _payload('Local edit'));
      await app.savePending('a', _second, tombstone);
      await app.savePending('a', _third, _payload('Keep me'));
      await app.metadata.saveLastPulledAt('a', _collection, 5);
      var pulls = 0;
      app.cloud.onPull = (_, _, _) async {
        if (pulls++ > 0) {
          return [
            (
              documentId: _fourth,
              updatedAt: 25,
              documentData: _payload('Updated'),
            ),
            (documentId: _first, updatedAt: null, documentData: tombstone),
          ];
        }
        return [
          (documentId: _second, updatedAt: 11, documentData: tombstone),
          (
            documentId: _third,
            updatedAt: 20,
            documentData: {...tombstone, 'name': 5},
          ),
          (documentId: _fourth, updatedAt: 12, documentData: _payload('New')),
        ];
      };

      app.start();
      await tester.pump();
      expect(await app.metadata.readLastPulledAt('a', _collection), 5);
      expect(
        await app.pending.hasLocalChange('a', _collection, _first),
        isTrue,
      );
      expect(
        await app.pending.hasLocalChange('a', _collection, _second),
        isFalse,
      );
      expect(
        await app.pending.hasLocalChange('a', _collection, _third),
        isTrue,
      );
      expect((await app.read(_first))?.name, 'Local edit');
      expect(await app.read(_second), isNull);
      expect((await app.read(_third))?.name, 'Keep me');

      app.service.setLifecycle(AppLifecycleState.paused);
      app.service.setLifecycle(AppLifecycleState.resumed);
      await tester.pump();
      expect(app.cloud.operations.last, 'pull a/$_collection 5');
      expect((await app.read(_fourth))?.name, 'Updated');
      expect(await app.metadata.readLastPulledAt('a', _collection), 5);
      expect(
        await app.pending.hasLocalChange('a', _collection, _first),
        isTrue,
      );
    },
  );

  testWidgets(
    'a rejected push can confirm a tombstone without moving the pull checkpoint',
    (tester) async {
      final app = _Fixture();
      addTearDown(app.close);
      await app.seed(_first, _payload('Local edit'));
      await app.savePending('a', _first, _payload('Local edit'));
      await app.metadata.saveLastPulledAt('a', _collection, 55);
      app.cloud.onWrite = (_, _, _, _) async =>
          throw const FirestoreSyncFailure('permission-denied');
      app.cloud.onRead = (_, _, id) async => (
        documentId: id,
        updatedAt: 1000,
        documentData: {
          ..._payload('Tombstone'),
          'deletedAt': DateTime.utc(2026, 2),
        },
      );

      app.start();
      await tester.pump();
      expect(app.cloud.operations, [
        'write a/$_first Local edit',
        'read a/$_first',
        'pull a/$_collection 55',
      ]);
      expect(await app.read(_first), isNull);
      expect(
        await app.pending.hasLocalChange('a', _collection, _first),
        isFalse,
      );
      expect(await app.metadata.readLastPulledAt('a', _collection), 55);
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
          documentId: collection == _collection ? _first : _second,
          updatedAt: 15,
          documentData: _payload(collection),
        ),
      ];
      app.start();
      await tester.pump();
      expect(await app.read(_first), isNull);
      expect(await app.metadata.readLastPulledAt('a', _collection), isNull);
      expect(await app.metadata.readLastPulledAt('a', 'other'), 15);
      expect((await app.read(_second))?.name, 'other');
      await app.database.customStatement('DROP TRIGGER fail_checkpoint');

      await tester.pump(const Duration(seconds: 30));
      expect(await app.metadata.readLastPulledAt('a', _collection), 15);
      expect(app.cloud.operations, [
        'pull a/$_collection null',
        'pull a/other null',
        'pull a/$_collection null',
      ]);
    },
  );

  testWidgets('pushes and restores Drops in mixed and cardio-only routines', (
    tester,
  ) async {
    final catalog = AssetExerciseCatalogRepository();
    await tester.runAsync(catalog.loadAll);
    final source = _Fixture(includeRoutines: true, catalog: catalog)
      ..internet.value = false;
    addTearDown(source.close);
    const collection = RoutineLocalDataSource.collection;
    const strength = PlannedExercise(
      exerciseId: 'builtin:barbell_bench_press',
      sets: [
        PlannedSet(
          setId: 'strength',
          weightKg: 16,
          reps: 3,
          drops: [PlannedDrop(dropId: 'strength-drop', weightKg: 25, reps: 3)],
        ),
      ],
    );
    const cardio = PlannedExercise(
      exerciseId: 'builtin:treadmill_run',
      sets: [
        PlannedSet(
          setId: 'distance',
          distanceMeters: 5432.125,
          drops: [PlannedDrop(dropId: 'cardio-drop', distanceMeters: 5500.125)],
        ),
        PlannedSet(setId: 'duration', durationSeconds: 95),
      ],
    );
    const plans = {
      'routine_00000000000000000001': [strength, cardio],
      'routine_00000000000000000002': [cardio],
    };
    final uploaded = <CloudSyncDocument>[];
    source.cloud.onWrite = (_, collectionName, documentId, documentData) async {
      expectSync(collectionName, collection);
      uploaded.add((
        documentId: documentId,
        updatedAt: 20 + uploaded.length,
        documentData: documentData,
      ));
      return true;
    };
    for (final MapEntry(key: routineId, value: exercises) in plans.entries) {
      await source.routines.create(
        uid: 'a',
        routineId: routineId,
        name: 'Routine',
        exercises: exercises,
        requireActiveUser: () {},
      );
    }

    source.start();
    await tester.pump();
    expect(uploaded, isEmpty);
    expect(await source.pending.readPendingChanges('a', 32), hasLength(2));

    source.internet.value = true;
    await tester.pump();
    expect(uploaded, hasLength(2));
    expect(await source.pending.readPendingChanges('a', 32), isEmpty);

    final destination = _Fixture(includeRoutines: true, catalog: catalog);
    addTearDown(destination.close);
    destination.cloud.onPull = (_, collectionName, _) async =>
        collectionName == collection ? uploaded : [];
    destination.start();
    await tester.pump();

    for (final MapEntry(key: routineId, value: exercises) in plans.entries) {
      final routine = await destination.routines.findActiveRoutine(
        uid: 'a',
        routineId: routineId,
      );
      expect(routine?.exercises, exercises);
    }
    expect(await destination.pending.readPendingChanges('a', 32), isEmpty);
    expect(await destination.metadata.readLastPulledAt('a', collection), 21);
  });

  testWidgets(
    'syncs a completed snapshot and preserves the active workout on restore',
    (tester) async {
      final source = _Fixture(includeWorkouts: true)..internet.value = false;
      final destination = _Fixture(includeWorkouts: true);
      addTearDown(source.close);
      addTearDown(destination.close);
      const collection = WorkoutLocalDataSource.collection;
      const workoutId = 'workout_00000000000000000001';
      const activeId = 'workout_00000000000000000002';
      final startedAt = DateTime(2026, 12, 26);
      const exercise = WorkoutSessionExercise(
        id: 'occurrence',
        exerciseId: 'custom_missing',
        nameAr: 'تمرين',
        nameEn: 'Independent snapshot',
        trackingType: ExerciseTrackingType.weightReps,
        exerciseGroup: ExerciseGroup.chest,
        performanceNote: 'Saved note',
        sets: [
          WorkoutSet(
            id: 'main',
            weightKg: 20.125,
            reps: 5,
            isCompleted: true,
            manuallyEditedFields: {PlannedSetField.weightKg},
            drops: [
              WorkoutDrop(
                id: 'drop',
                weightKg: 18.125,
                reps: 3,
                isCompleted: true,
              ),
            ],
          ),
        ],
      );
      final session = WorkoutSession(
        id: workoutId,
        name: 'Workout',
        status: WorkoutStatus.active,
        source: WorkoutSource.routine,
        sourceId: 'routine_missing',
        startedAt: startedAt,
        timerStartedAt: startedAt,
        bodyWeightKg: 80,
        exercises: [exercise],
      );
      await source.workouts.start(
        uid: 'a',
        session: session,
        requireActiveUser: () {},
      );
      final ready = prepareWorkoutFinish(session) as WorkoutFinishReady;
      final completed = ready.complete(
        name: 'Saved workout',
        startedAt: startedAt,
        duration: const Duration(minutes: 30),
        removeIncomplete: false,
      );
      await source.workouts.finish(
        uid: 'a',
        completedWorkout: completed,
        changedExercises: [],
        requireActiveUser: () {},
      );

      final uploading = <CloudSyncDocument>[];
      source.cloud.onWrite =
          (_, collectionName, documentId, documentData) async {
            expectSync(collectionName, collection);
            uploading.add((
              documentId: documentId,
              updatedAt: 20,
              documentData: documentData,
            ));
            return true;
          };
      source.start();
      await tester.pump();
      expect(uploading, isEmpty);
      expect(await source.pending.readPendingChanges('a', 32), hasLength(1));
      source.internet.value = true;
      await tester.pump();
      final uploaded = uploading.single;
      expect(await source.pending.readPendingChanges('a', 32), isEmpty);

      final active = session.copyWith(
        id: activeId,
        source: WorkoutSource.empty,
        sourceId: null,
        exercises: [],
      );
      await destination.workouts.start(
        uid: 'a',
        session: active,
        requireActiveUser: () {},
      );
      destination.cloud.onPull = (_, name, _) async =>
          name == collection ? [uploaded] : [];
      destination.start();
      await tester.pump();

      final storedExercise = await destination.database
          .select(destination.database.workoutSessionExercises)
          .getSingle();
      expect(WorkoutSessionExerciseMapper.fromStored(storedExercise), exercise);
      expect(storedExercise.workoutId, workoutId);
      expect(await destination.workouts.findActive('a'), active);
      expect(await destination.metadata.readLastPulledAt('a', collection), 20);

      destination.cloud.onPull = (_, name, _) async => name == collection
          ? [
              uploaded,
              (
                documentId: activeId,
                updatedAt: 21,
                documentData: uploaded.documentData,
              ),
              (
                documentId: 'workout_00000000000000000003',
                updatedAt: 22,
                documentData: uploaded.documentData,
              ),
            ]
          : [];
      destination.service.setLifecycle(AppLifecycleState.paused);
      destination.service.setLifecycle(AppLifecycleState.resumed);
      await tester.pump();
      expect(
        await destination.database
            .select(destination.database.workoutSessions)
            .get(),
        hasLength(2),
      );
      expect(
        await destination.database
            .select(destination.database.workoutSessionExercises)
            .getSingle(),
        storedExercise,
      );
      expect(await destination.workouts.findActive('a'), active);
      expect(await destination.metadata.readLastPulledAt('a', collection), 20);
      expect(await destination.pending.readPendingChanges('a', 32), isEmpty);
    },
  );

  testWidgets(
    'skips duplicate exercise identities and still imports valid routines',
    (tester) async {
      final app = _Fixture(includeRoutines: true);
      addTearDown(app.close);
      const collection = RoutineLocalDataSource.collection;
      const existingId = 'routine_00000000000000000001';
      const otherId = 'routine_00000000000000000002';
      const exerciseId = 'custom_00000000000000000005';
      const exercise = {
        'exerciseId': exerciseId,
        'sets': [
          {
            'setId': 'original',
            'weightKg': 23.125,
            'reps': 0,
            'durationSeconds': null,
          },
        ],
      };
      final payload = {
        'name': 'Valid plan',
        'createdAt': DateTime.utc(2026),
        'deletedAt': null,
        'exercises': [exercise],
      };
      final existing = (await app.routines.prepareIncoming(
        'a',
        existingId,
        payload,
      ))!;
      await app.database.transaction(existing.apply);
      await app.metadata.saveLastPulledAt('a', collection, 12);
      app.cloud.onPull = (_, requestedCollection, _) async => [
        if (requestedCollection == collection) ...[
          (
            documentId: existingId,
            updatedAt: 14,
            documentData: {
              ...payload,
              'name': 'Invalid plan',
              'exercises': [
                exercise,
                {'exerciseId': exerciseId, 'sets': []},
              ],
            },
          ),
          (documentId: otherId, updatedAt: 15, documentData: payload),
        ],
      ];

      app.start();
      await tester.pump();
      final existingAfterPull = await app.routines.findActiveRoutine(
        uid: 'a',
        routineId: existingId,
      );
      final imported = await app.routines.findActiveRoutine(
        uid: 'a',
        routineId: otherId,
      );
      expect(existingAfterPull?.name, 'Valid plan');
      expect(imported?.name, 'Valid plan');
      expect(imported?.exercises.single.sets.single.weightKg, 23.125);
      expect(await app.metadata.readLastPulledAt('a', collection), 12);
      expect(await app.pending.readPendingChanges('a', 32), isEmpty);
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
  _Fixture({
    String? otherCollection,
    bool includeRoutines = false,
    bool includeWorkouts = false,
    AssetExerciseCatalogRepository? catalog,
  }) {
    pending = PendingChangesDataSource(database);
    metadata = SyncMetadataDataSource(database);
    routines = RoutineLocalDataSource(
      database: database,
      pending: pending,
      mapper: RoutineMapper(),
      catalog: catalog ?? AssetExerciseCatalogRepository(),
    );
    local = CustomExerciseLocalDataSource(
      database: database,
      pending: pending,
      mapper: CustomExerciseMapper(),
      routines: routines,
    );
    workouts = WorkoutLocalDataSource(database, pending);
    service = SyncService(
      database: database,
      outbox: pending,
      metadata: metadata,
      cloud: cloud,
      collections: {
        _collection: local.prepareIncoming,
        ?otherCollection: local.prepareIncoming,
        if (includeRoutines)
          RoutineLocalDataSource.collection: routines.prepareIncoming,
        if (includeWorkouts)
          WorkoutLocalDataSource.collection: workouts.prepareIncoming,
      },
      currentUserId: () => currentUid,
      internetStatus: internet,
    );
  }

  final database = TrainingDatabase(NativeDatabase.memory());
  final cloud = _Cloud();
  final internet = _InternetStatus();
  late final PendingChangesDataSource pending;
  late final SyncMetadataDataSource metadata;
  late final CustomExerciseLocalDataSource local;
  late final RoutineLocalDataSource routines;
  late final WorkoutLocalDataSource workouts;
  late final SyncService service;
  String? currentUid = 'a';

  void start() {
    service.setAccount(currentUid);
    service.setLifecycle(AppLifecycleState.resumed);
  }

  Future<void> savePending(String uid, String id, Map<String, Object?> data) =>
      pending.savePendingChange(
        uid: uid,
        collection: _collection,
        documentId: id,
        documentData: data,
      );

  Future<StoredCustomExercise?> read(String exerciseId) =>
      (database.select(database.customExercises)..where(
            (table) =>
                table.uid.equals('a') &
                table.exerciseId.equals(exerciseId) &
                table.deletedAt.isNull(),
          ))
          .getSingleOrNull();

  Future<void> seed(String id, Map<String, Object?> data) =>
      database.transaction(local.prepareIncoming('a', id, data)!.apply);

  Future<void> close() async {
    service.stop();
    internet.dispose();
    await database.close();
  }
}

final class _InternetStatus extends ValueNotifier<bool> {
  _InternetStatus() : super(true);

  bool get isObserved => hasListeners;
}

final class _Cloud implements FirestoreSyncDataSource {
  final operations = <String>[];
  Future<bool> Function(String, String, String, Map<String, Object?>)? onWrite;
  Future<List<CloudSyncDocument>> Function(String, String, int?)? onPull;
  Future<CloudSyncDocument?> Function(String, String, String)? onRead;

  @override
  Future<bool> writeDocument({
    required String uid,
    required String collection,
    required String documentId,
    required Map<String, Object?> documentData,
    required bool Function() canStartWrite,
  }) async {
    if (!canStartWrite()) return false;
    operations.add('write $uid/$documentId ${documentData['name']}');
    return await onWrite?.call(uid, collection, documentId, documentData) ??
        true;
  }

  @override
  Future<List<CloudSyncDocument>> pullDocuments(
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
