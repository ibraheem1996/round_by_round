import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/features/exercises/data/asset_exercise_catalog_repository.dart';
import 'package:round_by_round/features/routines/domain/routine.dart';
import 'package:round_by_round/core/storage/training_database.dart';
import 'package:round_by_round/core/sync/pending_changes_data_source.dart';
import 'package:round_by_round/features/routines/data/drift_routine_repository.dart';
import 'package:round_by_round/features/routines/data/routine_local_data_source.dart';
import 'package:round_by_round/features/routines/data/routine_mapper.dart';

import '../../support/test_auth_gateway.dart';

const _uid = 'account-a';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('watches one routine and stores a copy independently', () async {
    final storage = _Storage(TrainingDatabase(NativeDatabase.memory()));
    addTearDown(storage.database.close);
    addTearDown(storage.auth.close);
    final repository = storage.repository;
    const exercises = [
      PlannedExercise(
        exerciseId: 'builtin:treadmill_run',
        supersetId: 1,
        sets: [
          PlannedSet(
            setId: 'run',
            distanceMeters: 1000,
            drops: [PlannedDrop(dropId: 'shorter', distanceMeters: 400)],
          ),
        ],
      ),
      PlannedExercise(exerciseId: 'builtin:barbell_bench_press', supersetId: 1),
    ];
    await repository.create(uid: _uid, name: 'Original', exercises: exercises);
    final original = (await repository.watchAll(_uid).first).single;
    final updates = StreamIterator(
      repository.watch(uid: _uid, routineId: original.routineId),
    );
    addTearDown(updates.cancel);
    expect(await updates.moveNext(), isTrue);
    expect(updates.current?.exercises, exercises);

    final reversed = exercises.reversed.toList();
    await repository.update(
      uid: _uid,
      routineId: original.routineId,
      name: 'Edited',
      exercises: reversed,
    );
    expect(await updates.moveNext(), isTrue);
    final edited = updates.current!;
    expect(edited.name, 'Edited');
    expect(edited.exercises, reversed);

    await repository.create(
      uid: _uid,
      name: 'Edited (Copy)',
      exercises: edited.exercises,
    );
    final copy = (await repository.watchAll(_uid).first).singleWhere(
      (routine) => routine.routineId != original.routineId,
    );
    expect(copy.exercises, edited.exercises);
    await repository.update(
      uid: _uid,
      routineId: copy.routineId,
      name: 'Changed copy',
      exercises: [],
    );
    await repository.remove(_uid, copy.routineId);
    expect(await repository.get(_uid, original.routineId), edited);
    await repository.remove(_uid, original.routineId);
    while (await updates.moveNext() && updates.current != null) {}
    expect(updates.current, isNull);
  });

  for (final deletion in [
    'local',
    'remote with outbox',
    'remote without outbox',
  ]) {
    test(
      'persists supersets and repairs membership after $deletion deletion',
      () async {
        final storage = _Storage(TrainingDatabase(NativeDatabase.memory()));
        addTearDown(storage.database.close);
        addTearDown(storage.auth.close);
        const customId = 'custom_00000000000000000001';
        const exercises = [
          PlannedExercise(exerciseId: customId, supersetId: 1),
          PlannedExercise(exerciseId: 'builtin:treadmill_run', supersetId: 1),
          PlannedExercise(exerciseId: 'builtin:barbell_bench_press'),
        ];
        await storage.repository.create(
          uid: _uid,
          name: 'Mixed',
          exercises: exercises,
        );
        final change = (await storage.outbox.readPendingChanges(
          _uid,
          32,
        )).single;
        final routineId = change.documentId;
        final payload = storage.outbox.decodeDocumentData(change);
        expect(
          (await storage.repository.get(_uid, routineId))?.exercises,
          exercises,
        );
        final incoming = await storage.local.prepareIncoming(
          _uid,
          routineId,
          payload,
        );
        expect(incoming, isNotNull);
        await storage.database.transaction(incoming!.apply);

        final remoteExercises = payload['exercises'] as List<Object?>;
        final firstExercise = remoteExercises.first as Map;
        for (final invalidId in [0, '1', 9, null]) {
          expect(
            await storage.local.prepareIncoming(_uid, routineId, {
              ...payload,
              'exercises': [
                {...firstExercise, 'supersetId': invalidId},
                ...remoteExercises.skip(1),
              ],
            }),
            isNull,
          );
        }
        final keepPending = deletion != 'remote without outbox';
        if (!keepPending) await storage.outbox.removeSyncedChange(change);
        await storage.database.transaction(
          () => storage.local.removeDeletedExerciseReferences(
            uid: _uid,
            exerciseId: customId,
            isRemoteDeletion: deletion != 'local',
          ),
        );
        final remaining = (await storage.repository.get(
          _uid,
          routineId,
        ))!.exercises;
        expect(remaining, [
          exercises[1].copyWith(supersetId: null),
          exercises[2],
        ]);
        final changes = await storage.outbox.readPendingChanges(_uid, 32);
        if (keepPending) {
          expect(changes.single.revision, isNot(change.revision));
          final repaired = storage.outbox.decodeDocumentData(changes.single);
          expect(repaired['exercises'], [
            for (final exercise in remaining)
              {'exerciseId': exercise.exerciseId, 'sets': []},
          ]);
        } else {
          expect(changes, isEmpty);
        }
      },
    );
  }

  test('duplicate names, rename and tombstone persist with their latest outbox revisions', () async {
    final directory = await Directory.systemTemp.createTemp('routine_test_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/training.sqlite');
    final firstSession = _Storage(TrainingDatabase(NativeDatabase(file)));

    final repository = firstSession.repository;
    const benchPress = PlannedExercise(
      exerciseId: 'builtin:barbell_bench_press',
      sets: [
        PlannedSet(setId: 'first', weightKg: 12.345, reps: 0),
        PlannedSet(setId: 'second'),
      ],
    );
    const treadmillRun = PlannedExercise(
      exerciseId: 'builtin:treadmill_run',
      sets: [
        PlannedSet(
          setId: 'exact-distance',
          distanceMeters: 1234.56789,
          drops: [
            PlannedDrop(dropId: 'first-drop', distanceMeters: 2345.67891),
            PlannedDrop(dropId: 'second-drop', durationSeconds: 0),
          ],
        ),
        PlannedSet(setId: 'zero-duration', durationSeconds: 0),
        PlannedSet(setId: 'zero-distance', distanceMeters: 0),
      ],
    );
    const durationOnly = PlannedExercise(exerciseId: 'builtin:stair_climber');
    await repository.create(
      uid: _uid,
      name: '  Strength  ',
      exercises: [benchPress, treadmillRun, durationOnly],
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
      exercises: [treadmillRun, benchPress, durationOnly],
    );
    expect(await firstSession.outbox.removeSyncedChange(oldRevision), 0);
    await firstSession.database.close();

    final reopened = _Storage(TrainingDatabase(NativeDatabase(file)));
    addTearDown(reopened.database.close);
    expect(await reopened.repository.watchAll(_uid).first, [
      newer,
      older.copyWith(
        name: 'Strength B',
        exercises: [treadmillRun, benchPress, durationOnly],
      ),
    ]);
    await reopened.repository.remove(_uid, newer.routineId);
    expect(await reopened.repository.watchAll(_uid).first, [
      older.copyWith(
        name: 'Strength B',
        exercises: [treadmillRun, benchPress, durationOnly],
      ),
    ]);
    await expectLater(
      reopened.repository.update(
        uid: _uid,
        routineId: newer.routineId,
        name: 'Revive',
        exercises: [],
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
      'exercises': [
        {
          'exerciseId': treadmillRun.exerciseId,
          'sets': [
            {
              'setId': 'exact-distance',
              'weightKg': null,
              'reps': null,
              'durationSeconds': null,
              'distanceMeters': 1234.56789,
              'drops': [
                {
                  'dropId': 'first-drop',
                  'weightKg': null,
                  'reps': null,
                  'durationSeconds': null,
                  'distanceMeters': 2345.67891,
                },
                {
                  'dropId': 'second-drop',
                  'weightKg': null,
                  'reps': null,
                  'durationSeconds': 0,
                },
              ],
            },
            {
              'setId': 'zero-duration',
              'weightKg': null,
              'reps': null,
              'durationSeconds': 0,
            },
            {
              'setId': 'zero-distance',
              'weightKg': null,
              'reps': null,
              'durationSeconds': null,
              'distanceMeters': 0,
            },
          ],
        },
        {
          'exerciseId': benchPress.exerciseId,
          'sets': [
            {
              'setId': 'first',
              'weightKg': 12.345,
              'reps': 0,
              'durationSeconds': null,
            },
            {
              'setId': 'second',
              'weightKg': null,
              'reps': null,
              'durationSeconds': null,
            },
          ],
        },
        {'exerciseId': durationOnly.exerciseId, 'sets': []},
      ],
    });
    expect(
      reopened.outbox.decodeDocumentData(removed)['deletedAt'],
      isA<DateTime>(),
    );

    final restored = _Storage(TrainingDatabase(NativeDatabase.memory()));
    addTearDown(restored.database.close);
    final remote = (await restored.local.prepareIncoming(
      _uid,
      older.routineId,
      reopened.outbox.decodeDocumentData(renamed),
    ))!;
    await restored.database.transaction(remote.apply);
    expect(
      await restored.repository.get(_uid, older.routineId),
      older.copyWith(
        name: 'Strength B',
        exercises: [treadmillRun, benchPress, durationOnly],
      ),
    );
    expect(await restored.outbox.readPendingChanges(_uid, 32), isEmpty);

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
        exercises: const [PlannedExercise(exerciseId: 'builtin:row')],
        requireActiveUser: () {},
      );
      var checks = 0;
      await expectLater(
        storage.repository.create(
          uid: _uid,
          name: 'Duplicate',
          exercises: const [
            PlannedExercise(exerciseId: 'builtin:row'),
            PlannedExercise(exerciseId: 'builtin:row'),
          ],
        ),
        throwsArgumentError,
      );
      final outboxBefore = await storage.outbox.readPendingChanges(_uid, 32);
      await expectLater(
        storage.local.update(
          uid: _uid,
          routineId: 'routine_00000000000000000001',
          name: 'Unsaved',
          exercises: const [PlannedExercise(exerciseId: 'builtin:pull_up')],
          requireActiveUser: () {
            if (++checks == 3) storage.auth.emitSession('account-b');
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

  test('rejects invalid distance on local save and incoming sync', () async {
    final storage = _Storage(TrainingDatabase(NativeDatabase.memory()));
    addTearDown(storage.database.close);
    const treadmillId = 'builtin:treadmill_run';
    const benchId = 'builtin:barbell_bench_press';
    const routineId = 'routine_00000000000000000001';

    for (final (exerciseId, distanceMeters) in [
      (treadmillId, -1.0),
      (treadmillId, double.infinity),
      (treadmillId, double.nan),
      (benchId, 0.0),
    ]) {
      await expectLater(
        storage.repository.create(
          uid: _uid,
          name: 'Invalid distance',
          exercises: [
            PlannedExercise(
              exerciseId: exerciseId,
              sets: [
                PlannedSet(setId: 'distance', distanceMeters: distanceMeters),
              ],
            ),
          ],
        ),
        throwsArgumentError,
      );
    }

    for (final (exerciseId, distanceMeters) in [
      (treadmillId, -1),
      (treadmillId, double.infinity),
      (treadmillId, double.nan),
      (treadmillId, '500'),
      (benchId, 0),
    ]) {
      expect(
        await storage.local.prepareIncoming(_uid, routineId, {
          'name': 'Invalid distance',
          'createdAt': DateTime.utc(2026),
          'deletedAt': null,
          'exercises': [
            {
              'exerciseId': exerciseId,
              'sets': [
                {
                  'setId': 'distance',
                  'weightKg': null,
                  'reps': null,
                  'durationSeconds': null,
                  'distanceMeters': distanceMeters,
                },
              ],
            },
          ],
        }),
        isNull,
      );
    }
    expect(await storage.repository.watchAll(_uid).first, isEmpty);
    expect(await storage.outbox.readPendingChanges(_uid, 32), isEmpty);
  });

  test(
    'rejects invalid Drop values, duplicate identities and nested Drops',
    () async {
      final storage = _Storage(TrainingDatabase(NativeDatabase.memory()));
      addTearDown(storage.database.close);
      const exerciseId = 'builtin:treadmill_run';
      const routineId = 'routine_00000000000000000001';
      const validDrop = PlannedDrop(dropId: 'drop', distanceMeters: 1200);
      for (final drops in [
        [validDrop, validDrop],
        [validDrop.copyWith(reps: 12)],
        [validDrop.copyWith(distanceMeters: double.nan)],
        [validDrop.copyWith(durationSeconds: -1)],
      ]) {
        await expectLater(
          storage.repository.create(
            uid: _uid,
            name: 'Invalid Drop',
            exercises: [
              PlannedExercise(
                exerciseId: exerciseId,
                sets: [PlannedSet(setId: 'set', drops: drops)],
              ),
            ],
          ),
          throwsArgumentError,
        );
      }

      const storedDrop = {
        'dropId': 'drop',
        'weightKg': null,
        'reps': null,
        'durationSeconds': null,
        'distanceMeters': 1200,
      };
      for (final drops in [
        null,
        [
          storedDrop,
          {...storedDrop, 'distanceMeters': 4200},
        ],
        [
          {...storedDrop, 'distanceMeters': double.infinity},
        ],
        [
          {...storedDrop, 'reps': 12},
        ],
        [
          {...storedDrop, 'durationSeconds': 1.25},
        ],
        [
          {...storedDrop, 'drops': []},
        ],
      ]) {
        expect(
          await storage.local.prepareIncoming(_uid, routineId, {
            'name': 'Invalid Drop',
            'createdAt': DateTime.utc(2026),
            'deletedAt': null,
            'exercises': [
              {
                'exerciseId': exerciseId,
                'sets': [
                  {
                    'setId': 'set',
                    'weightKg': null,
                    'reps': null,
                    'durationSeconds': null,
                    'drops': drops,
                  },
                ],
              },
            ],
          }),
          isNull,
        );
      }
      expect(await storage.repository.watchAll(_uid).first, isEmpty);
      expect(await storage.outbox.readPendingChanges(_uid, 32), isEmpty);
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
        'exercises': [],
      };
      expect(
        await storage.local.prepareIncoming(_uid, id, {...live, 'name': ' '}),
        isNull,
      );
      expect(
        await storage.local.prepareIncoming(_uid, id, {...live, 'revision': 1}),
        isNull,
      );

      const validSet = {
        'setId': 's1',
        'weightKg': 0,
        'reps': 0,
        'durationSeconds': null,
      };
      const benchId = 'builtin:barbell_bench_press';
      for (final invalidExercises in [
        null,
        [
          {'exerciseId': benchId, 'sets': []},
          {
            'exerciseId': benchId,
            'sets': [validSet],
          },
        ],
        [
          {'exerciseId': 'custom_bad-id', 'sets': []},
        ],
        [
          {
            'exerciseId': benchId,
            'sets': [
              {...validSet, 'reps': 1.5},
            ],
          },
        ],
        [
          {
            'exerciseId': benchId,
            'sets': [
              {...validSet, 'weightKg': double.infinity},
            ],
          },
        ],
        [
          {
            'exerciseId': benchId,
            'sets': [
              {...validSet, 'weightKg': -0.5},
            ],
          },
        ],
        [
          {
            'exerciseId': benchId,
            'sets': [
              {...validSet, 'durationSeconds': 0},
            ],
          },
        ],
        [
          {
            'exerciseId': benchId,
            'sets': [validSet, validSet],
          },
        ],
        [42],
      ]) {
        expect(
          await storage.local.prepareIncoming(_uid, id, {
            ...live,
            'exercises': invalidExercises,
          }),
          isNull,
        );
      }

      final legacy = {...live}..remove('exercises');
      expect(await storage.local.prepareIncoming(_uid, id, legacy), isNull);
      final incoming = (await storage.local.prepareIncoming(_uid, id, live))!;
      await storage.database.transaction(incoming.apply);
      expect((await storage.repository.get(_uid, id))!.exercises, isEmpty);

      final deleted = (await storage.local.prepareIncoming(_uid, id, {
        ...live,
        'deletedAt': DateTime.utc(2026, 2),
      }))!;
      expect(deleted.isDeleted, isTrue);
      await storage.database.transaction(deleted.apply);
      final incomingLive = (await storage.local.prepareIncoming(
        _uid,
        id,
        live,
      ))!;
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
    local = RoutineLocalDataSource(
      database: database,
      pending: outbox,
      mapper: mapper,
      catalog: AssetExerciseCatalogRepository(),
    );
    repository = DriftRoutineRepository(local, mapper, auth);
  }

  final TrainingDatabase database;
  final auth = TestAuthGateway(userId: _uid);
  late final PendingChangesDataSource outbox;
  late final RoutineLocalDataSource local;
  late final DriftRoutineRepository repository;
}
