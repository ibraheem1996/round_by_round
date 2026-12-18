import 'dart:io';

import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/features/exercises/data/asset_exercise_catalog_repository.dart';
import 'package:round_by_round/features/routines/domain/routine.dart';
import 'package:round_by_round/core/storage/training_database.dart';
import 'package:round_by_round/core/sync/pending_changes_data_source.dart';
import 'package:round_by_round/features/exercises/data/custom_exercise_local_data_source.dart';
import 'package:round_by_round/features/exercises/data/custom_exercise_mapper.dart';
import 'package:round_by_round/features/routines/data/drift_routine_repository.dart';
import 'package:round_by_round/features/routines/data/routine_local_data_source.dart';
import 'package:round_by_round/features/routines/data/routine_mapper.dart';
import 'package:round_by_round/features/exercises/data/drift_custom_exercise_repository.dart';
import 'package:round_by_round/features/exercises/domain/exercise_definition.dart';

import '../../support/test_auth_gateway.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'locks tracking and activity for an exercise with no routine links',
    () async {
      final storage = _Storage(TrainingDatabase(NativeDatabase.memory()));
      addTearDown(storage.close);
      const uid = 'account-a';
      final exercise = _exercise(storage.repository.newId(uid));
      await storage.repository.save(uid, exercise, create: true);
      final change = (await storage.pending.readPendingChanges(uid, 32)).single;

      await expectLater(
        storage.repository.save(
          uid,
          exercise.copyWith(
            trackingType: ExerciseTrackingType.durationDistance,
          ),
          create: false,
        ),
        throwsArgumentError,
      );
      await expectLater(
        storage.repository.save(
          uid,
          exercise.copyWith(
            activity: ExerciseActivity.strength,
            group: ExerciseGroup.back,
            trackingType: ExerciseTrackingType.weightReps,
          ),
          create: false,
        ),
        throwsArgumentError,
      );
      expect(await storage.pending.readPendingChanges(uid, 32), [change]);
      expect(await storage.repository.watchAll(uid).first, [exercise]);

      final strength = _exercise(storage.repository.newId(uid)).copyWith(
        activity: ExerciseActivity.strength,
        group: ExerciseGroup.chest,
        trackingType: ExerciseTrackingType.repsOnly,
      );
      await storage.repository.save(uid, strength, create: true);
      final adjustedGroup = strength.copyWith(group: ExerciseGroup.back);
      await storage.repository.save(uid, adjustedGroup, create: false);
      expect(
        await storage.repository.watch(uid, strength.exerciseId).first,
        adjustedGroup,
      );
    },
  );

  test('local deletion atomically removes references and queues each affected routine for this account', () async {
    final storage = _Storage(TrainingDatabase(NativeDatabase.memory()));
    addTearDown(storage.close);
    const uid = 'account-a';
    const otherUid = 'account-b';
    const firstExerciseId = 'builtin:barbell_bench_press';
    const lastExerciseId = 'builtin:treadmill_run';
    const bench = PlannedExercise(
      exerciseId: firstExerciseId,
      sets: [PlannedSet(setId: 'bench', weightKg: 42.175, reps: 0)],
    );
    final exercise = _exercise(storage.repository.newId(uid));
    final exerciseId = exercise.exerciseId;
    await storage.repository.save(uid, exercise, create: true);
    await storage.routines.create(
      uid: uid,
      name: 'Keep both',
      exercises: [
        bench,
        PlannedExercise(exerciseId: exerciseId),
        PlannedExercise(exerciseId: lastExerciseId),
      ],
    );
    await storage.routines.create(
      uid: uid,
      name: 'Now empty',
      exercises: [PlannedExercise(exerciseId: exerciseId)],
    );

    storage.auth.emitSession(otherUid);
    await storage.repository.save(otherUid, exercise, create: true);
    await storage.routines.create(
      uid: otherUid,
      name: 'Other account',
      exercises: [PlannedExercise(exerciseId: exerciseId)],
    );
    storage.auth.emitSession(uid);
    final storedBefore = await storage.routines.watchAll(uid).first;
    final pendingBefore = await storage.pending.readPendingChanges(uid, 32);

    await storage.database.customStatement("""
      CREATE TRIGGER reject_reference_cleanup BEFORE INSERT ON pending_changes
      WHEN NEW.collection = 'routines'
      BEGIN
        SELECT RAISE(ABORT, 'test routine enqueue failure');
      END
    """);
    await expectLater(
      storage.repository.remove(uid, exerciseId),
      throwsA(isA<SqliteException>()),
    );
    expect(await storage.repository.watchAll(uid).first, [exercise]);
    expect(await storage.routines.watchAll(uid).first, storedBefore);
    expect(await storage.pending.readPendingChanges(uid, 32), pendingBefore);

    await storage.database.customStatement(
      'DROP TRIGGER reject_reference_cleanup',
    );
    await storage.repository.remove(uid, exerciseId);
    final savedRoutines = await storage.routines.watchAll(uid).first;
    expect(savedRoutines.map((routine) => routine.exercises), [
      isEmpty,
      [bench, const PlannedExercise(exerciseId: lastExerciseId)],
    ]);
    final changes = await storage.pending.readPendingChanges(uid, 32);
    final changesById = {
      for (final change in changes) change.documentId: change,
    };
    for (final routine in savedRoutines) {
      final change = changesById[routine.routineId]!;
      final payload = storage.pending.decodeDocumentData(change);
      expect(payload['name'], routine.name);
      expect(payload['exercises'], [
        for (final exercise in routine.exercises)
          {
            'exerciseId': exercise.exerciseId,
            'sets': [
              for (final set in exercise.sets)
                {
                  'setId': set.setId,
                  'weightKg': set.weightKg,
                  'reps': set.reps,
                  'durationSeconds': set.durationSeconds,
                },
            ],
          },
      ]);
    }
    expect(
      storage.pending.decodeDocumentData(changesById[exerciseId]!)['deletedAt'],
      isA<DateTime>(),
    );
    for (final oldChange in pendingBefore) {
      expect(await storage.pending.removeSyncedChange(oldChange), 0);
    }

    storage.auth.emitSession(otherUid);
    expect(await storage.repository.watchAll(otherUid).first, [exercise]);
    expect((await storage.routines.watchAll(otherUid).first).single.exercises, [
      PlannedExercise(exerciseId: exerciseId),
    ]);
  });

  test('pull preserves missing definitions and repairs only queued edits when deletion arrives', () async {
    final storage = _Storage(TrainingDatabase(NativeDatabase.memory()));
    addTearDown(storage.close);
    const uid = 'account-a';
    const exerciseId = 'custom_00000000000000000001';
    const unknownExerciseId = 'custom_00000000000000000002';
    const builtInId = 'builtin:treadmill_run';
    const unresolved = PlannedExercise(
      exerciseId: unknownExerciseId,
      sets: [PlannedSet(setId: 'unresolved-set', durationSeconds: 34)],
    );
    const untouchedRoutineId = 'routine_00000000000000000001';
    const downloadedAfterDeletion = 'routine_00000000000000000002';
    final liveRoutine = {
      'name': 'Cloud',
      'createdAt': DateTime.utc(2026),
      'deletedAt': null,
      'exercises': [
        {'exerciseId': exerciseId, 'sets': []},
        {
          'exerciseId': unknownExerciseId,
          'sets': [
            {
              'setId': 'unresolved-set',
              'weightKg': null,
              'reps': null,
              'durationSeconds': 34,
            },
          ],
        },
      ],
    };
    final loadRoutineBeforeDefinition = (await storage.routineLocal
        .prepareIncoming(uid, untouchedRoutineId, liveRoutine))!;
    await storage.database.transaction(loadRoutineBeforeDefinition.apply);
    expect((await storage.routines.get(uid, untouchedRoutineId))!.exercises, [
      PlannedExercise(exerciseId: exerciseId),
      unresolved,
    ]);
    expect(await storage.repository.watchAll(uid).first, isEmpty);

    final liveExercise = {
      'name': 'Downloaded run',
      'group': 'cardio',
      'trackingType': 'duration',
      'equipment': null,
      'note': null,
      'createdAt': DateTime.utc(2026),
      'deletedAt': null,
    };
    final incomingExercise = storage.local.prepareIncoming(
      uid,
      exerciseId,
      liveExercise,
    )!;
    await storage.database.transaction(incomingExercise.apply);
    expect(
      (await storage.repository.watchAll(uid).first).single.customName,
      'Downloaded run',
    );

    await storage.routines.create(
      uid: uid,
      name: 'Pending name and order',
      exercises: [
        PlannedExercise(exerciseId: builtInId),
        PlannedExercise(exerciseId: exerciseId),
        unresolved,
      ],
    );
    await storage.routines.create(
      uid: uid,
      name: 'Blocked name and order',
      exercises: [
        unresolved,
        PlannedExercise(exerciseId: exerciseId),
        PlannedExercise(exerciseId: builtInId),
      ],
    );
    final requestsBefore = await storage.pending.readPendingChanges(uid, 32);
    final blockedChange = requestsBefore.singleWhere(
      (change) =>
          storage.pending.decodeDocumentData(change)['name'] ==
          'Blocked name and order',
    );
    await storage.pending.markAsBlocked(blockedChange);

    final deleted = storage.local.prepareIncoming(uid, exerciseId, {
      ...liveExercise,
      'deletedAt': DateTime.utc(2026, 2),
    })!;
    await storage.database.transaction(deleted.apply);
    await storage.database.transaction(loadRoutineBeforeDefinition.apply);
    await storage.database.transaction(incomingExercise.apply);
    final staleRoutine = (await storage.routineLocal.prepareIncoming(
      uid,
      downloadedAfterDeletion,
      liveRoutine,
    ))!;
    await storage.database.transaction(staleRoutine.apply);

    expect(await storage.repository.watchAll(uid).first, isEmpty);
    expect((await storage.routines.get(uid, untouchedRoutineId))!.exercises, [
      unresolved,
    ]);
    expect(
      (await storage.routines.get(uid, downloadedAfterDeletion))!.exercises,
      [unresolved],
    );

    final requestsAfter = await storage.database
        .select(storage.database.pendingChanges)
        .get();
    expect(requestsAfter.length, 2);
    for (final oldChange in requestsBefore) {
      final updatedChange = requestsAfter.singleWhere(
        (change) => change.documentId == oldChange.documentId,
      );
      final originalPayload = storage.pending.decodeDocumentData(oldChange);
      final originalExercises = originalPayload['exercises']! as List;
      final remainingExercises = originalExercises.where(
        (exercise) => (exercise as Map)['exerciseId'] != exerciseId,
      );
      expect(storage.pending.decodeDocumentData(updatedChange), {
        ...originalPayload,
        'exercises': remainingExercises.toList(),
      });
      expect(updatedChange.revision, isNot(oldChange.revision));
      expect(
        updatedChange.status.name,
        oldChange == blockedChange ? 'blocked' : 'pending',
      );
      expect(await storage.pending.removeSyncedChange(oldChange), 0);
      expect(await storage.pending.markAsBlocked(oldChange), 0);
    }

    final pendingChange = (await storage.pending.readPendingChanges(
      uid,
      32,
    )).single;
    await storage.routines.update(
      uid: uid,
      routineId: pendingChange.documentId,
      name: 'Saved from a stale draft',
      exercises: [
        PlannedExercise(exerciseId: exerciseId),
        unresolved,
        PlannedExercise(exerciseId: builtInId),
      ],
    );
    final saved = await storage.routines.get(uid, pendingChange.documentId);
    expect(saved!.name, 'Saved from a stale draft');
    expect(saved.exercises, [
      unresolved,
      const PlannedExercise(exerciseId: builtInId),
    ]);
  });

  test(
    'commits the stored final exercise and replaces its pending revision',
    () async {
      final storage = _Storage(TrainingDatabase(NativeDatabase.memory()));
      addTearDown(storage.close);
      final exercise = _exercise(storage.repository.newId('account-a'));
      await storage.repository.save('account-a', exercise, create: true);
      final first = await storage.database
          .select(storage.database.pendingChanges)
          .getSingle();

      final edited = exercise.copyWith(customName: '  Updated  ', note: null);
      await storage.repository.save('account-a', edited, create: false);
      final second = await storage.database
          .select(storage.database.pendingChanges)
          .getSingle();
      expect(second.revision, isNot(first.revision));
      expect(second.documentId, exercise.exerciseId);
      expect(storage.pending.decodeDocumentData(second), {
        'name': 'Updated',
        'group': 'cardio',
        'trackingType': 'duration',
        'equipment': 'machines',
        'note': null,
        'createdAt': exercise.createdAt,
        'deletedAt': null,
      });
      expect(await storage.pending.removeSyncedChange(first), 0);
      expect(await storage.pending.markAsBlocked(first), 0);
      expect(await storage.pending.isCurrentPendingChange(second), isTrue);

      await storage.repository.remove('account-a', exercise.exerciseId);
      final deleted = await storage.database
          .select(storage.database.pendingChanges)
          .getSingle();
      expect(deleted.revision, isNot(second.revision));
      expect(storage.pending.decodeDocumentData(deleted), {
        ...storage.pending.decodeDocumentData(second),
        'deletedAt': isA<DateTime>(),
      });
      expect(
        await storage.repository.watch('account-a', exercise.exerciseId).first,
        isNull,
      );
      await expectLater(
        storage.repository.save('account-a', edited, create: false),
        throwsStateError,
      );
      expect(
        (await storage.database
                .select(storage.database.pendingChanges)
                .getSingle())
            .revision,
        deleted.revision,
      );
    },
  );

  test('rolls back the exercise when enqueue fails', () async {
    final storage = _Storage(TrainingDatabase(NativeDatabase.memory()));
    addTearDown(storage.close);
    final exercise = _exercise(storage.repository.newId('account-a'));
    await storage.repository.save('account-a', exercise, create: true);
    final before = await storage.database
        .select(storage.database.pendingChanges)
        .getSingle();
    await storage.database.customStatement('''
      CREATE TRIGGER reject_pending_update BEFORE INSERT ON pending_changes
      BEGIN
        SELECT RAISE(ABORT, 'test enqueue failure');
      END
    ''');

    await expectLater(
      storage.repository.save(
        'account-a',
        exercise.copyWith(customName: 'Changed'),
        create: false,
      ),
      throwsA(isA<Exception>()),
    );
    expect(await storage.repository.watchAll('account-a').first, [exercise]);
    expect(
      await storage.database
          .select(storage.database.pendingChanges)
          .getSingle(),
      before,
    );
  });

  test(
    'background SQLite failures preserve their typed cause and roll back',
    () async {
      final directory = await Directory.systemTemp.createTemp();
      final database = TrainingDatabase(
        NativeDatabase.createBackgroundConnection(
          File('${directory.path}/training.sqlite'),
        ),
      );
      final storage = _Storage(database);
      addTearDown(() async {
        await storage.close();
        await directory.delete(recursive: true);
      });
      final exercise = _exercise(storage.repository.newId('account-a'));
      await database.customStatement('''
      CREATE TRIGGER reject_pending_insert BEFORE INSERT ON pending_changes
      BEGIN
        SELECT RAISE(ABORT, 'test enqueue failure');
      END
    ''');

      await expectLater(
        storage.repository.save('account-a', exercise, create: true),
        throwsA(
          isA<DriftRemoteException>().having(
            (error) => error.remoteCause,
            'SQLite cause',
            isA<SqliteException>(),
          ),
        ),
      );
      expect(await storage.repository.watchAll('account-a').first, isEmpty);
    },
  );

  test('keeps exercises and outbox requests across reopening and isolates accounts', () async {
    final directory = await Directory.systemTemp.createTemp(
      'exercise_database_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/training.sqlite');
    final original = _Storage(TrainingDatabase(NativeDatabase(file)));
    final edited = _exercise(original.repository.newId('account-a'));
    final removed = _exercise(original.repository.newId('account-a'));
    try {
      await original.repository.save('account-a', edited, create: true);
      await original.repository.save('account-a', removed, create: true);
      await original.repository.remove('account-a', removed.exerciseId);
    } finally {
      await original.close();
    }

    final reopened = _Storage(TrainingDatabase(NativeDatabase(file)));
    addTearDown(reopened.close);
    expect(await reopened.repository.watchAll('account-a').first, [edited]);
    expect(
      await reopened.repository.watch('account-a', removed.exerciseId).first,
      isNull,
    );
    final batch = await reopened.pending.readPendingChanges('account-a', 32);
    expect(
      batch.map((pendingChange) => pendingChange.documentId),
      unorderedEquals([edited.exerciseId, removed.exerciseId]),
    );
    expect(
      reopened.pending.decodeDocumentData(
        batch.singleWhere(
          (pendingChange) => pendingChange.documentId == removed.exerciseId,
        ),
      )['deletedAt'],
      isA<DateTime>(),
    );

    reopened.auth.userId = 'account-b';
    expect(await reopened.repository.watchAll('account-b').first, isEmpty);
    expect(await reopened.pending.readPendingChanges('account-b', 32), isEmpty);
    await expectLater(
      reopened.repository.watchAll('account-a').first,
      throwsStateError,
    );
    await expectLater(
      reopened.repository.remove('account-a', edited.exerciseId),
      throwsStateError,
    );
    await expectLater(
      reopened.repository.remove('account-b', edited.exerciseId),
      throwsStateError,
    );
  });

  test(
    'applies a validated remote deletion without enqueueing or reviving it',
    () async {
      final storage = _Storage(TrainingDatabase(NativeDatabase.memory()));
      addTearDown(storage.close);
      const id = 'custom_00000000000000000001';
      final payload = <String, Object?>{
        'name': 'Run',
        'group': 'cardio',
        'trackingType': 'duration',
        'equipment': null,
        'note': null,
        'createdAt': DateTime.utc(2026),
        'deletedAt': DateTime.utc(2026, 2),
      };
      expect(
        storage.local.prepareIncoming('account-a', id, {
          ...payload,
          'name': 42,
        }),
        isNull,
      );
      final deleted = storage.local.prepareIncoming('account-a', id, payload)!;
      expect(deleted.isDeleted, isTrue);
      await storage.database.transaction(deleted.apply);
      final live = storage.local.prepareIncoming('account-a', id, {
        ...payload,
        'deletedAt': null,
      })!;
      await storage.database.transaction(live.apply);
      expect(await storage.repository.watch('account-a', id).first, isNull);
      expect(
        await storage.pending.readPendingChanges('account-a', 32),
        isEmpty,
      );
      expect(
        (await storage.database
                .select(storage.database.customExercises)
                .getSingle())
            .deletedAt,
        isNotNull,
      );
    },
  );
}

ExerciseDefinition _exercise(String id) => ExerciseDefinition(
  exerciseId: id,
  source: ExerciseSource.custom,
  activity: ExerciseActivity.cardio,
  customName: 'Run',
  aliases: const [],
  trackingType: ExerciseTrackingType.duration,
  group: ExerciseGroup.cardio,
  equipment: Equipment.machines,
  note: 'Outdoor',
  createdAt: DateTime.fromMicrosecondsSinceEpoch(1700000000000001, isUtc: true),
  sortOrder: 0,
);

final class _Storage {
  _Storage(this.database) : pending = PendingChangesDataSource(database) {
    final mapper = CustomExerciseMapper();
    final routineMapper = RoutineMapper();
    routineLocal = RoutineLocalDataSource(
      database: database,
      pending: pending,
      mapper: routineMapper,
      catalog: AssetExerciseCatalogRepository(),
    );
    routines = DriftRoutineRepository(routineLocal, routineMapper, auth);
    local = CustomExerciseLocalDataSource(
      database: database,
      pending: pending,
      mapper: mapper,
      routines: routineLocal,
    );
    repository = DriftCustomExerciseRepository(local, mapper, auth);
  }

  final TrainingDatabase database;
  final PendingChangesDataSource pending;
  final auth = TestAuthGateway(userId: 'account-a');
  late final CustomExerciseLocalDataSource local;
  late final RoutineLocalDataSource routineLocal;
  late final DriftRoutineRepository routines;
  late final DriftCustomExerciseRepository repository;

  Future<void> close() => database.close();
}
