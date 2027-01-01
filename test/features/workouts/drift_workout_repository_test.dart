import 'dart:io';
import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/core/storage/training_database.dart';
import 'package:round_by_round/core/sync/pending_changes_data_source.dart';
import 'package:round_by_round/features/routines/data/drift_routine_repository.dart';
import 'package:round_by_round/features/routines/data/routine_local_data_source.dart';
import 'package:round_by_round/features/routines/data/routine_mapper.dart';
import 'package:round_by_round/features/routines/domain/routine.dart';
import 'package:round_by_round/features/routines/domain/routine_repository.dart';
import 'package:round_by_round/features/workouts/domain/workout_repository.dart';
import 'package:round_by_round/features/workouts/domain/workout_session.dart';
import 'package:round_by_round/features/workouts/data/drift_workout_repository.dart';
import 'package:round_by_round/features/workouts/data/workout_local_data_source.dart';
import 'package:round_by_round/features/workouts/domain/workout_drop.dart';
import 'package:round_by_round/features/workouts/domain/workout_finish.dart';
import 'package:round_by_round/features/workouts/domain/workout_set.dart';
import 'package:round_by_round/features/workouts/domain/workout_routine_draft.dart';
import 'package:round_by_round/features/workouts/domain/workout_session_exercise.dart';

import '../../support/test_auth_gateway.dart';
import '../../support/test_custom_exercise_repository.dart';
import '../../support/test_routine_repository.dart';

import 'package:round_by_round/features/exercises/data/asset_exercise_catalog_repository.dart';
import 'package:round_by_round/features/exercises/exercise_definition_reader.dart';
import 'package:round_by_round/features/exercises/domain/exercise_definition.dart';
import 'package:round_by_round/features/exercises/domain/exercise_catalog_repository.dart';
import 'package:round_by_round/features/workouts/presentation/cubit/active_workout_cubit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final sourceState in [
    'updated with values only',
    'updated with plan',
    'deleted',
    'matches after excluding deleted definition',
  ]) {
    final isSourceDeleted = sourceState == 'deleted';
    final expectsRoutineWrite = sourceState.startsWith('updated');
    final updateRoutinePlan = sourceState != 'updated with values only';
    final hasDeletedDefinition = sourceState.startsWith('matches');
    test(
      'finishes against the latest routine when source is $sourceState',
      () async {
        final database = TrainingDatabase(NativeDatabase.memory());
        addTearDown(database.close);
        final auth = TestAuthGateway(userId: 'a');
        addTearDown(auth.close);
        final pending = PendingChangesDataSource(database);
        final catalog = AssetExerciseCatalogRepository();
        final mapper = RoutineMapper();
        final localRoutines = RoutineLocalDataSource(
          database: database,
          pending: pending,
          mapper: mapper,
          catalog: catalog,
        );
        final routines = DriftRoutineRepository(localRoutines, mapper, auth);
        final localWorkouts = WorkoutLocalDataSource(database, pending);
        final workouts = DriftWorkoutRepository(
          local: localWorkouts,
          auth: auth,
          definitions: ExerciseDefinitionReader(
            catalog: catalog,
            customExercises: TestCustomExerciseRepository(),
          ),
          database: database,
          routines: routines,
        );
        await routines.create(
          uid: 'a',
          name: 'Original',
          exercises: const [
            PlannedExercise(
              exerciseId: 'builtin:barbell_bench_press',
              sets: [
                PlannedSet(setId: 'performed', reps: 5),
                PlannedSet(setId: 'unfinished', reps: 6),
              ],
            ),
          ],
        );
        final original = (await routines.watchAll('a').first).single;
        final startedAt = DateTime.utc(2026, 12, 29);
        final started = await workouts.start(
          uid: 'a',
          name: original.name,
          startedAt: startedAt,
          bodyWeightKg: 76,
          routine: original,
        );
        final exercise = started.session.exercises.single;
        await workouts.updateSets(
          uid: 'a',
          workoutId: started.session.id,
          workoutExerciseId: exercise.id,
          sets: [
            exercise.sets.first.copyWith(reps: 8, isCompleted: true),
            exercise.sets.last,
          ],
          autoFillEnabled: false,
        );
        await expectLater(
          routines.remove('a', original.routineId),
          throwsA(isA<RoutineLockedByActiveWorkout>()),
        );
        await expectLater(
          routines.update(
            uid: 'a',
            routineId: original.routineId,
            name: 'Blocked',
            exercises: original.exercises,
          ),
          throwsA(isA<RoutineLockedByActiveWorkout>()),
        );

        const deletedExerciseId = 'custom_00000000000000000001';
        if (hasDeletedDefinition) {
          await database
              .into(database.customExercises)
              .insert(
                CustomExercisesCompanion.insert(
                  uid: 'a',
                  exerciseId: deletedExerciseId,
                  name: 'Deleted exercise',
                  exerciseGroup: ExerciseGroup.chest.name,
                  trackingType: ExerciseTrackingType.weightReps.name,
                  createdAt: startedAt.microsecondsSinceEpoch,
                  deletedAt: Value(startedAt.microsecondsSinceEpoch),
                ),
              );
          await localWorkouts.addExercises(
            uid: 'a',
            workoutId: started.session.id,
            exercises: [
              exercise.copyWith(
                id: 'deleted-occurrence',
                exerciseId: deletedExerciseId,
                sets: [],
                supersetId: 1,
              ),
            ],
            requireActiveUser: () {},
          );
          await workouts.updateSupersetMemberships(
            uid: 'a',
            workoutId: started.session.id,
            memberships: {exercise.id: 1},
          );
        }

        final storedRoutine = await database
            .select(database.routines)
            .getSingle();
        final latestExercises = [
          original.exercises.single.copyWith(
            sets: [
              if (hasDeletedDefinition)
                const PlannedSet(setId: 'performed', reps: 8, weightKg: 0)
              else
                original.exercises.single.sets.first,
              if (!hasDeletedDefinition)
                const PlannedSet(setId: 'unfinished', reps: 12),
            ],
          ),
        ];
        final incoming = (await localRoutines.prepareIncoming(
          'a',
          original.routineId,
          mapper.toSyncPayload(
            routine: storedRoutine.copyWith(
              name: 'From sync',
              deletedAt: Value(
                isSourceDeleted ? startedAt.microsecondsSinceEpoch : null,
              ),
            ),
            exercises: isSourceDeleted ? [] : latestExercises,
          ),
        ))!;
        await database.transaction(incoming.apply);
        await database.delete(database.pendingChanges).go();

        final active = (await workouts.findActive('a'))!;
        final ready = prepareWorkoutFinish(active) as WorkoutFinishReady;
        final completed = ready.complete(
          name: 'Edited workout',
          startedAt: startedAt,
          duration: const Duration(minutes: 10),
          removeIncomplete: true,
        );
        Future<Set<String>> finish() => workouts.finish(
          uid: 'a',
          completedWorkout: completed,
          changedExercises: completed.exercises,
          updateRoutineValues: true,
          updateRoutinePlan: updateRoutinePlan,
        );
        await database.customStatement("""
        CREATE TRIGGER reject_source_outbox BEFORE INSERT ON pending_changes
        WHEN NEW.collection = 'routines'
        BEGIN SELECT RAISE(ABORT, 'routine outbox write failed'); END
      """);
        if (expectsRoutineWrite) {
          await expectLater(finish(), throwsA(isA<SqliteException>()));
          expect(await workouts.findActive('a'), active);
          expect(await pending.readPendingChanges('a', 32), isEmpty);
          expect(
            (await routines.get('a', original.routineId))?.exercises,
            latestExercises,
          );
          await database.customStatement('DROP TRIGGER reject_source_outbox');
        }
        expect(await finish(), {if (hasDeletedDefinition) deletedExerciseId});
        expect(await workouts.findActive('a'), isNull);
        final storedWorkout = await database
            .select(database.workoutSessions)
            .getSingle();
        expect(storedWorkout.name, 'Edited workout');
        final latest = await routines.get('a', original.routineId);
        if (isSourceDeleted) {
          expect(latest, isNull);
        } else {
          expect(latest?.name, 'From sync');
          final plannedExercise = latest!.exercises.single;
          expect(plannedExercise.supersetId, isNull);
          expect(plannedExercise.sets.map((set) => set.reps), [
            8,
            if (!updateRoutinePlan) 12,
          ]);
        }
        final outbox = await pending.readPendingChanges('a', 32);
        expect(
          outbox.map((change) => change.collection),
          unorderedEquals(['workouts', if (expectsRoutineWrite) 'routines']),
        );
      },
    );
  }

  test(
    'rolls back a rejected outbox write and persists the same workout on retry',
    () async {
      final folder = await Directory.systemTemp.createTemp('workout-finish');
      addTearDown(() => folder.delete(recursive: true));
      final file = File('${folder.path}/training.sqlite');
      var database = TrainingDatabase(NativeDatabase(file));
      addTearDown(() => database.close());
      final pending = PendingChangesDataSource(database);
      final local = WorkoutLocalDataSource(database, pending);
      final auth = TestAuthGateway(userId: 'a');
      addTearDown(auth.close);
      final repository = DriftWorkoutRepository(
        database: database,
        routines: const TestRoutineRepository(),
        local: local,
        auth: auth,
        definitions: ExerciseDefinitionReader(
          catalog: AssetExerciseCatalogRepository(),
          customExercises: TestCustomExerciseRepository(),
        ),
      );
      final startedAt = DateTime.utc(2026, 12, 26, 15);
      final started = await repository.start(
        uid: 'a',
        name: 'Active',
        startedAt: startedAt,
        bodyWeightKg: 76,
      );
      final workoutId = started.session.id;
      final exercise = (await repository.addExercises(
        uid: 'a',
        workoutId: workoutId,
        exerciseIds: ['builtin:barbell_bench_press'],
      )).single;
      await repository.updateSets(
        uid: 'a',
        workoutId: workoutId,
        workoutExerciseId: exercise.id,
        sets: [
          exercise.sets.single.copyWith(
            reps: 5,
            weightKg: 20,
            isCompleted: true,
          ),
          const WorkoutSet(id: 'unfinished'),
        ],
        autoFillEnabled: false,
      );
      final active = (await repository.findActive('a'))!;
      final ready = prepareWorkoutFinish(active) as WorkoutFinishReady;
      final editedStart = startedAt.subtract(const Duration(days: 1));
      const duration = Duration(minutes: 42, microseconds: 123);
      final completed = ready.complete(
        name: 'Completed',
        startedAt: editedStart,
        duration: duration,
        removeIncomplete: true,
      );
      final changedExercises = completed.exercises;

      await database.customStatement("""
      CREATE TRIGGER reject_workout_outbox BEFORE INSERT ON pending_changes
      BEGIN SELECT RAISE(ABORT, 'outbox write failed'); END
    """);
      await expectLater(
        repository.finish(
          uid: 'a',
          completedWorkout: completed,
          changedExercises: changedExercises,
        ),
        throwsA(isA<SqliteException>()),
      );
      expect(await repository.findActive('a'), active);
      expect(await pending.readPendingChanges('a', 32), isEmpty);

      await database.customStatement('DROP TRIGGER reject_workout_outbox');
      await repository.finish(
        uid: 'a',
        completedWorkout: completed,
        changedExercises: changedExercises,
      );
      await database.close();
      database = TrainingDatabase(NativeDatabase(file));

      final storedWorkout = await database
          .select(database.workoutSessions)
          .getSingle();
      expect(storedWorkout.id, workoutId);
      expect(storedWorkout.status, 'completed');
      expect(storedWorkout.createdAt, startedAt.microsecondsSinceEpoch);
      expect(storedWorkout.timerStartedAt, startedAt.microsecondsSinceEpoch);
      expect(storedWorkout.startedAt, editedStart.microsecondsSinceEpoch);
      expect(
        storedWorkout.finishedAt,
        editedStart.add(duration).microsecondsSinceEpoch,
      );
      final storedExercise = await database
          .select(database.workoutSessionExercises)
          .getSingle();
      expect(storedExercise.id, exercise.id);
      expect(storedExercise.setsJson, isNot(contains('unfinished')));
      final reopenedOutbox = PendingChangesDataSource(database);
      final pendingChange = (await reopenedOutbox.readPendingChanges(
        'a',
        32,
      )).single;
      expect(pendingChange.collection, WorkoutLocalDataSource.collection);
      expect(pendingChange.documentId, workoutId);
      final document = reopenedOutbox.decodeDocumentData(pendingChange);
      expect(document['createdAt'], startedAt);
      expect(document['finishedAt'], editedStart.add(duration));
      expect(document.containsKey('durationSeconds'), isFalse);
    },
  );

  test('commits the new routine and workout together and skips only confirmed deletions', () async {
    final database = TrainingDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final auth = TestAuthGateway(userId: 'a');
    addTearDown(auth.close);
    final pending = PendingChangesDataSource(database);
    final catalog = AssetExerciseCatalogRepository();
    final routineMapper = RoutineMapper();
    final localRoutines = RoutineLocalDataSource(
      database: database,
      pending: pending,
      mapper: routineMapper,
      catalog: catalog,
    );
    final routines = DriftRoutineRepository(localRoutines, routineMapper, auth);
    final localWorkouts = WorkoutLocalDataSource(database, pending);
    final repository = DriftWorkoutRepository(
      local: localWorkouts,
      auth: auth,
      definitions: ExerciseDefinitionReader(
        catalog: catalog,
        customExercises: TestCustomExerciseRepository(),
      ),
      database: database,
      routines: routines,
    );

    const deletedId = 'custom_00000000000000000001';
    const missingId = 'custom_00000000000000000002';
    final startedAt = DateTime(2026, 12, 27);
    await database
        .into(database.customExercises)
        .insert(
          CustomExercisesCompanion.insert(
            uid: 'a',
            exerciseId: deletedId,
            name: 'Deleted',
            exerciseGroup: ExerciseGroup.chest.name,
            trackingType: ExerciseTrackingType.weightReps.name,
            createdAt: startedAt.microsecondsSinceEpoch,
            deletedAt: Value(startedAt.microsecondsSinceEpoch),
          ),
        );
    const surviving = WorkoutSessionExercise(
      id: 'workout-lift',
      exerciseId: 'builtin:barbell_bench_press',
      nameAr: 'ضغط',
      nameEn: 'Bench press',
      exerciseGroup: ExerciseGroup.chest,
      trackingType: ExerciseTrackingType.weightReps,
      supersetId: 1,
      sets: [
        WorkoutSet(id: 'main', reps: 5, weightKg: 20.125, isCompleted: true),
        WorkoutSet(id: 'unfinished', reps: 3),
      ],
    );
    final active = WorkoutSession(
      id: 'workout_00000000000000000001',
      name: 'Workout',
      status: WorkoutStatus.active,
      source: WorkoutSource.empty,
      startedAt: startedAt,
      bodyWeightKg: 76,
      timerStartedAt: startedAt,
      exercises: [
        surviving,
        surviving.copyWith(
          id: 'workout-deleted',
          exerciseId: deletedId,
          sets: [],
        ),
        surviving.copyWith(
          id: 'workout-missing',
          exerciseId: missingId,
          supersetId: null,
          sets: [],
        ),
      ],
    );
    await localWorkouts.start(
      uid: 'a',
      session: active,
      requireActiveUser: () {},
    );
    final ready = prepareWorkoutFinish(active) as WorkoutFinishReady;
    final completed = ready.complete(
      name: 'Final name',
      startedAt: startedAt,
      duration: const Duration(minutes: 30),
      removeIncomplete: true,
    );
    final newRoutine = routineDraftFromWorkout(completed);

    await database.customStatement("""
      CREATE TRIGGER reject_routine_outbox BEFORE INSERT ON pending_changes
      WHEN NEW.collection = 'routines'
      BEGIN SELECT RAISE(ABORT, 'routine outbox write failed'); END
    """);
    await expectLater(
      repository.finish(
        uid: 'a',
        completedWorkout: completed,
        changedExercises: [completed.exercises.first],
        newRoutine: newRoutine,
      ),
      throwsA(isA<SqliteException>()),
    );
    expect(await repository.findActive('a'), active);
    expect(await database.select(database.routines).get(), isEmpty);
    expect(await pending.readPendingChanges('a', 32), isEmpty);

    await database.customStatement('DROP TRIGGER reject_routine_outbox');
    final excludedExerciseIds = await repository.finish(
      uid: 'a',
      completedWorkout: completed,
      changedExercises: [completed.exercises.first],
      newRoutine: newRoutine,
    );
    expect(excludedExerciseIds, {deletedId});
    expect(await repository.findActive('a'), isNull);
    expect(
      await database.select(database.workoutSessionExercises).get(),
      hasLength(3),
    );
    final storedWorkout = await database
        .select(database.workoutSessions)
        .getSingle();
    expect(storedWorkout.sourceId, isNull);

    final routine =
        (await localRoutines.watchActiveRoutines(uid: 'a').first).single;
    expect(routine.routineId, startsWith('routine_'));
    expect(routine.name, completed.name);
    expect(routine.exercises, [
      PlannedExercise(
        exerciseId: surviving.exerciseId,
        sets: const [PlannedSet(setId: 'main', weightKg: 20.125, reps: 5)],
      ),
      const PlannedExercise(exerciseId: missingId),
    ]);
    final pendingChanges = await pending.readPendingChanges('a', 32);
    expect(pendingChanges, hasLength(2));
    expect(
      {
        for (final change in pendingChanges)
          change.collection: change.documentId,
      },
      {'workouts': completed.id, 'routines': routine.routineId},
    );
  });

  test(
    'starts from the displayed routine and restores its full snapshot',
    () async {
      final folder = await Directory.systemTemp.createTemp('workout-routine');
      addTearDown(() => folder.delete(recursive: true));
      final file = File('${folder.path}/training.sqlite');
      var database = TrainingDatabase(NativeDatabase(file));
      addTearDown(() => database.close());
      final auth = TestAuthGateway(userId: 'a');
      addTearDown(auth.close);
      final catalog = AssetExerciseCatalogRepository();
      final reader = ExerciseDefinitionReader(
        catalog: catalog,
        customExercises: TestCustomExerciseRepository(),
      );
      final definitions = await catalog.loadAll();
      final strength = definitions.firstWhere(
        (exercise) => exercise.trackingType == ExerciseTrackingType.repsOnly,
      );
      final cardio = definitions.firstWhere(
        (exercise) => exercise.group.activity == ExerciseActivity.cardio,
      );
      final routine = Routine(
        routineId: 'routine-a',
        name: 'Mixed routine',
        exercises: [
          PlannedExercise(
            exerciseId: strength.exerciseId,
            supersetId: 7,
            sets: const [
              PlannedSet(
                setId: 'main',
                weightKg: 9.875,
                reps: 6,
                drops: [
                  PlannedDrop(dropId: 'light', weightKg: 4.125, reps: 3),
                  PlannedDrop(
                    dropId: 'timed',
                    durationSeconds: 12,
                    distanceMeters: 8.125,
                  ),
                ],
              ),
              PlannedSet(setId: 'incomplete'),
            ],
          ),
          PlannedExercise(exerciseId: cardio.exerciseId, supersetId: 7),
        ],
      );
      final repository = DriftWorkoutRepository(
        database: database,
        routines: const TestRoutineRepository(),
        local: WorkoutLocalDataSource(
          database,
          PendingChangesDataSource(database),
        ),
        auth: auth,
        definitions: reader,
      );
      final startedAt = DateTime(2026, 12, 26);
      final started = await repository.start(
        uid: 'a',
        name: routine.name,
        startedAt: startedAt,
        bodyWeightKg: 76.5,
        routine: routine,
      );
      final session = started.session;
      expect(started.created, isTrue);
      expect(session.source, WorkoutSource.routine);
      expect(session.sourceId, routine.routineId);
      expect(session.name, routine.name);
      expect(session.bodyWeightKg, 76.5);
      expect(session.timerStartedAt, startedAt);
      final [first, second] = session.exercises;
      expect(
        [first.exerciseId, second.exerciseId],
        [strength.exerciseId, cardio.exerciseId],
      );
      expect(first.id, isNot(strength.exerciseId));
      expect(first.id, isNot(second.id));
      expect(first.nameEn, strength.displayName('en'));
      expect(first.trackingType, strength.trackingType);
      expect(first.imageRef, strength.imageRef);
      expect([first.supersetId, second.supersetId], [7, 7]);
      expect(first.autoFillEnabled, isFalse);
      expect(first.sets, const [
        WorkoutSet(
          id: 'main',
          weightKg: 9.875,
          reps: 6,
          drops: [
            WorkoutDrop(id: 'light', weightKg: 4.125, reps: 3),
            WorkoutDrop(
              id: 'timed',
              durationSeconds: 12,
              distanceMeters: 8.125,
            ),
          ],
        ),
        WorkoutSet(id: 'incomplete'),
      ]);
      expect(second.autoFillEnabled, isTrue);
      expect(second.sets.single, WorkoutSet(id: second.sets.single.id));

      final duplicate = await repository.start(
        uid: 'a',
        name: 'Other',
        startedAt: startedAt,
        bodyWeightKg: 80,
        routine: routine,
      );
      expect(duplicate, (session: session, created: false));
      expect(await database.select(database.pendingChanges).get(), isEmpty);

      await database.close();
      database = TrainingDatabase(NativeDatabase(file));
      final reopened = DriftWorkoutRepository(
        database: database,
        routines: const TestRoutineRepository(),
        local: WorkoutLocalDataSource(
          database,
          PendingChangesDataSource(database),
        ),
        auth: auth,
        definitions: reader,
      );
      expect(await reopened.findActive('a'), session);

      final replacement = await reopened.replaceExercise(
        uid: 'a',
        workoutId: session.id,
        workoutExerciseId: first.id,
        exerciseId: first.exerciseId,
        supersetId: first.supersetId,
      );
      expect(replacement.id, first.id);
      expect(replacement.supersetId, first.supersetId);
      expect(replacement.autoFillEnabled, isTrue);
      expect(
        replacement.sets.single,
        WorkoutSet(id: replacement.sets.single.id),
      );
      expect((await reopened.findActive('a'))!.exercises, [
        replacement,
        second,
      ]);
    },
  );

  test(
    'missing definitions and failed exercise inserts leave no partial workout',
    () async {
      final database = TrainingDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final auth = TestAuthGateway(userId: 'a');
      addTearDown(auth.close);
      final reader = ExerciseDefinitionReader(
        catalog: AssetExerciseCatalogRepository(),
        customExercises: TestCustomExerciseRepository(),
      );
      final repository = DriftWorkoutRepository(
        database: database,
        routines: const TestRoutineRepository(),
        local: WorkoutLocalDataSource(
          database,
          PendingChangesDataSource(database),
        ),
        auth: auth,
        definitions: reader,
      );
      const routine = Routine(
        routineId: 'routine-a',
        name: 'Routine',
        exercises: [
          PlannedExercise(exerciseId: 'builtin:barbell_bench_press'),
          PlannedExercise(exerciseId: 'missing'),
        ],
      );

      Future<({WorkoutSession session, bool created})> start(Routine routine) {
        return repository.start(
          uid: 'a',
          name: routine.name,
          startedAt: DateTime(2026),
          bodyWeightKg: 80,
          routine: routine,
        );
      }

      await expectLater(
        start(routine),
        throwsA(isA<WorkoutRoutineExerciseUnavailable>()),
      );
      expect(await repository.findActive('a'), isNull);

      await database.customStatement('''
      CREATE TRIGGER reject_workout_exercise
      BEFORE INSERT ON workout_session_exercises
      BEGIN SELECT RAISE(ABORT, 'Exercise insert failed'); END
    ''');
      await expectLater(
        start(routine.copyWith(exercises: [routine.exercises.first])),
        throwsA(isA<SqliteException>()),
      );
      expect(await repository.findActive('a'), isNull);

      final started = await start(routine.copyWith(exercises: []));
      expect(started.created, isTrue);
      expect(started.session.source, WorkoutSource.routine);
      expect(started.session.sourceId, routine.routineId);
      expect(started.session.exercises, isEmpty);
    },
  );

  test(
    'persists one active workout per account without outbox entries',
    () async {
      final folder = await Directory.systemTemp.createTemp('workouts-test');
      addTearDown(() => folder.delete(recursive: true));
      final file = File('${folder.path}/training.sqlite');
      var database = TrainingDatabase(NativeDatabase(file));
      final auth = TestAuthGateway(userId: 'a');
      final reader = ExerciseDefinitionReader(
        catalog: AssetExerciseCatalogRepository(),
        customExercises: TestCustomExerciseRepository(),
      );
      addTearDown(auth.close);
      addTearDown(() => database.close());
      var repository = DriftWorkoutRepository(
        database: database,
        routines: const TestRoutineRepository(),
        local: WorkoutLocalDataSource(
          database,
          PendingChangesDataSource(database),
        ),
        auth: auth,
        definitions: reader,
      );
      final startedAt = DateTime(2026, 12, 19, 23, 59);
      final starts = await Future.wait([
        repository.start(
          uid: 'a',
          name: 'Workout',
          startedAt: startedAt,
          bodyWeightKg: 72.5,
        ),
        repository.start(
          uid: 'a',
          name: 'Other',
          startedAt: startedAt,
          bodyWeightKg: 80,
        ),
      ]);
      expect(starts.where((start) => start.created), hasLength(1));
      expect(starts.first.session, starts.last.session);
      final session = starts.first.session;
      expect(session.bodyWeightKg, 72.5);
      final entry = WorkoutSessionsCompanion.insert(
        uid: 'a',
        id: 'second',
        name: 'Second',
        status: 'active',
        source: 'empty',
        startedAt: 1,
        bodyWeightKg: 72.5,
        timerStartedAt: 1,
        createdAt: 1,
      );
      await expectLater(
        database.into(database.workoutSessions).insert(entry),
        throwsA(isA<SqliteException>()),
      );
      await expectLater(
        database
            .into(database.workoutSessions)
            .insert(
              entry.copyWith(uid: const Value('b'), finishedAt: const Value(2)),
            ),
        throwsA(isA<SqliteException>()),
      );
      await database
          .into(database.workoutSessions)
          .insert(
            WorkoutSessionsCompanion.insert(
              uid: 'a',
              id: 'completed',
              name: 'Completed',
              status: 'completed',
              source: 'empty',
              startedAt: 1,
              bodyWeightKg: 72.5,
              timerStartedAt: 1,
              createdAt: 1,
            ),
          );

      final renamed = await repository.rename(
        uid: 'a',
        workoutId: session.id,
        name: 'Renamed',
      );
      expect(renamed, 'Renamed');
      final timerStartedAt = startedAt.subtract(const Duration(minutes: 65));
      final updated = await repository.updateTimer(
        uid: 'a',
        workoutId: session.id,
        timerStartedAt: timerStartedAt,
      );
      expect(updated, timerStartedAt);

      await database.close();
      database = TrainingDatabase(NativeDatabase(file));
      repository = DriftWorkoutRepository(
        database: database,
        routines: const TestRoutineRepository(),
        local: WorkoutLocalDataSource(
          database,
          PendingChangesDataSource(database),
        ),
        auth: auth,
        definitions: reader,
      );
      final restored = await repository.findActive('a');
      expect(
        restored,
        session.copyWith(name: 'Renamed', timerStartedAt: timerStartedAt),
      );
      expect(restored?.isTimerRunning, isTrue);
      auth.userId = 'b';
      final other = await repository.start(
        uid: 'b',
        name: 'Other user',
        startedAt: startedAt,
        bodyWeightKg: 72.5,
      );
      expect(other.created, isTrue);
      await expectLater(repository.findActive('a'), throwsStateError);
      auth.userId = 'a';
      await repository.discard(uid: 'a', workoutId: session.id);
      expect(await repository.findActive('a'), isNull);
      auth.userId = 'b';
      expect(await repository.findActive('b'), other.session);
      expect(
        await database.select(database.workoutSessions).get(),
        hasLength(2),
      );
      expect(await database.select(database.pendingChanges).get(), isEmpty);
    },
  );
  test('stores independent occurrences, validates batches and cascades only the active workout', () async {
    final folder = await Directory.systemTemp.createTemp('workout-exercises');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/training.sqlite');
    var database = TrainingDatabase(NativeDatabase(file));
    addTearDown(() => database.close());
    final auth = TestAuthGateway(userId: 'a');
    addTearDown(auth.close);
    final custom = TestCustomExerciseRepository();
    final catalog = AssetExerciseCatalogRepository();
    final reader = ExerciseDefinitionReader(
      catalog: catalog,
      customExercises: custom,
    );
    var repository = DriftWorkoutRepository(
      database: database,
      routines: const TestRoutineRepository(),
      local: WorkoutLocalDataSource(
        database,
        PendingChangesDataSource(database),
      ),
      auth: auth,
      definitions: reader,
    );
    final definition = (await catalog.loadAll()).firstWhere(
      (exercise) => exercise.primaryMuscle == 'quads',
    );
    final customDefinition = definition.copyWith(
      exerciseId: 'custom_test',
      source: ExerciseSource.custom,
      customName: 'Personal name',
      note: 'Fixed note',
      primaryMuscle: null,
      imageRef: null,
    );
    await custom.save('a', customDefinition, create: true);
    final started = await repository.start(
      uid: 'a',
      name: 'Workout',
      startedAt: DateTime(2026),
      bodyWeightKg: 72.5,
    );
    final workoutId = started.session.id;
    expect(
      await database
          .customSelect('PRAGMA foreign_keys')
          .getSingle()
          .then((record) => record.read<int>('foreign_keys')),
      1,
    );
    final indexes = await database
        .customSelect("PRAGMA index_list('workout_session_exercises')")
        .get();
    expect(
      indexes.map((record) => record.read<String>('name')),
      containsAll([
        'workout_session_exercises_by_position',
        'workout_session_exercises_by_exercise',
      ]),
    );
    await expectLater(
      repository.addExercises(
        uid: 'a',
        workoutId: workoutId,
        exerciseIds: [definition.exerciseId, 'missing'],
      ),
      throwsStateError,
    );
    expect((await repository.findActive('a'))!.exercises, isEmpty);
    final added = await repository.addExercises(
      uid: 'a',
      workoutId: workoutId,
      exerciseIds: [definition.exerciseId, customDefinition.exerciseId],
    );
    final repeated = (await repository.addExercises(
      uid: 'a',
      workoutId: workoutId,
      exerciseIds: [definition.exerciseId],
    )).single;
    expect(added.first.primaryMuscle, 'quads');
    expect(added.first.exerciseGroup, ExerciseGroup.legs);
    expect(added.last.nameAr, 'Personal name');
    expect(added.last.nameEn, 'Personal name');
    expect(added.last.note, 'Fixed note');
    expect(repeated.id, isNot(added.first.id));
    final local = WorkoutLocalDataSource(
      database,
      PendingChangesDataSource(database),
    );
    await expectLater(
      local.addExercises(
        uid: 'a',
        workoutId: workoutId,
        exercises: [
          repeated.copyWith(id: 'uncommitted'),
          repeated,
        ],
        requireActiveUser: () {},
      ),
      throwsA(isA<SqliteException>()),
    );
    expect((await repository.findActive('a'))!.exercises, [...added, repeated]);
    await repository.updatePerformanceNote(
      uid: 'a',
      workoutId: workoutId,
      workoutExerciseId: repeated.id,
      note: '  Performance  ',
    );
    await repository.updatePerformanceNote(
      uid: 'a',
      workoutId: workoutId,
      workoutExerciseId: added.first.id,
      note: 'Separate',
    );
    final beforeLinking = await repository.findActive('a');
    await expectLater(
      repository.updateSupersetMemberships(
        uid: 'a',
        workoutId: workoutId,
        memberships: {repeated.id: 1, 'missing': 1},
      ),
      throwsStateError,
    );
    expect(await repository.findActive('a'), beforeLinking);
    await expectLater(
      repository.updateSupersetMemberships(
        uid: 'a',
        workoutId: 'another-workout',
        memberships: {repeated.id: 1},
      ),
      throwsStateError,
    );
    await expectLater(
      repository.updateSupersetMemberships(
        uid: 'b',
        workoutId: workoutId,
        memberships: {repeated.id: 1},
      ),
      throwsStateError,
    );
    expect(await repository.findActive('a'), beforeLinking);
    final memberships = beforeLinking!.membershipsForAddingToSuperset(
      workoutExerciseId: repeated.id,
      targetWorkoutExerciseId: added.first.id,
    );
    await repository.updateSupersetMemberships(
      uid: 'a',
      workoutId: workoutId,
      memberships: memberships,
    );
    await repository.reorderExercises(
      uid: 'a',
      workoutId: workoutId,
      workoutExerciseIds: [repeated.id, added.last.id, added.first.id],
    );
    await expectLater(
      repository.reorderExercises(
        uid: 'a',
        workoutId: workoutId,
        workoutExerciseIds: [repeated.id, repeated.id, added.first.id],
      ),
      throwsArgumentError,
    );
    final replaced = await repository.replaceExercise(
      uid: 'a',
      workoutId: workoutId,
      workoutExerciseId: repeated.id,
      exerciseId: definition.exerciseId,
      supersetId: memberships[repeated.id],
    );
    expect(replaced, repeated.copyWith(sets: replaced.sets, supersetId: 1));
    expect(replaced.sets.single.id, isNot(repeated.sets.single.id));
    expect(replaced.sets.single, WorkoutSet(id: replaced.sets.single.id));
    expect(added.first.sets.single.id, isNot(added.last.sets.single.id));
    final recordedSets = [
      const WorkoutSet(
        id: 'set-a',
        drops: [
          WorkoutDrop(
            id: 'drop-b',
            weightKg: 12.875,
            reps: 7,
            durationSeconds: 31,
            distanceMeters: 99.125,
            isCompleted: true,
          ),
          WorkoutDrop(id: 'drop-a', weightKg: 8.125, distanceMeters: 42.375),
        ],
        manuallyEditedFields: {PlannedSetField.weightKg},
        weightKg: 0,
        reps: 12,
        durationSeconds: 65,
        distanceMeters: 1234.567,
        isCompleted: true,
      ),
      const WorkoutSet(id: 'set-b', weightKg: 12.75),
    ];
    await repository.updateSets(
      uid: 'a',
      workoutId: workoutId,
      workoutExerciseId: repeated.id,
      sets: recordedSets,
      autoFillEnabled: true,
    );
    await repository.updateSets(
      uid: 'a',
      workoutId: workoutId,
      workoutExerciseId: added.first.id,
      sets: [],
      autoFillEnabled: true,
    );
    await expectLater(
      repository.updateSets(
        uid: 'a',
        workoutId: workoutId,
        workoutExerciseId: 'missing',
        sets: recordedSets,
        autoFillEnabled: true,
      ),
      throwsStateError,
    );
    await expectLater(
      repository.updateSets(
        uid: 'b',
        workoutId: workoutId,
        workoutExerciseId: repeated.id,
        sets: [],
        autoFillEnabled: true,
      ),
      throwsStateError,
    );

    final beforeRejectedWrite = await repository.findActive('a');
    var accountChecks = 0;
    await expectLater(
      local.updateSets(
        uid: 'a',
        workoutId: workoutId,
        workoutExerciseId: repeated.id,
        sets: [],
        autoFillEnabled: true,
        requireActiveUser: () {
          accountChecks++;
          if (accountChecks == 2) throw StateError('Account changed');
        },
      ),
      throwsStateError,
    );
    expect(accountChecks, 2);
    expect(await repository.findActive('a'), beforeRejectedWrite);
    await custom.save(
      'a',
      customDefinition.copyWith(customName: 'Updated', note: 'New note'),
      create: false,
    );
    final newCustom = (await repository.addExercises(
      uid: 'a',
      workoutId: workoutId,
      exerciseIds: [customDefinition.exerciseId],
    )).single;
    expect(newCustom.nameAr, 'Updated');
    await custom.remove('a', customDefinition.exerciseId);
    await repository.removeExercise(
      uid: 'a',
      workoutId: workoutId,
      workoutExerciseId: added.last.id,
    );
    final expected = [
      replaced.copyWith(sets: recordedSets),
      added.first.copyWith(
        performanceNote: 'Separate',
        sets: [],
        supersetId: 1,
      ),
      newCustom,
    ];
    expect((await repository.findActive('a'))!.exercises, expected);
    await database.close();
    database = TrainingDatabase(NativeDatabase(file));
    repository = DriftWorkoutRepository(
      database: database,
      routines: const TestRoutineRepository(),
      local: WorkoutLocalDataSource(
        database,
        PendingChangesDataSource(database),
      ),
      auth: auth,
      definitions: reader,
    );
    expect(
      await database
          .customSelect('PRAGMA foreign_keys')
          .getSingle()
          .then((record) => record.read<int>('foreign_keys')),
      1,
    );
    expect((await repository.findActive('a'))!.exercises, expected);
    final stored = await database
        .select(database.workoutSessionExercises)
        .get();
    expect(
      stored.map((exercise) => exercise.position),
      unorderedEquals([0, 1, 2]),
    );
    await expectLater(
      database
          .into(database.workoutSessionExercises)
          .insert(stored.first.copyWith(uid: 'missing', id: 'orphan')),
      throwsA(isA<SqliteException>()),
    );
    await repository.updateSets(
      uid: 'a',
      workoutId: workoutId,
      workoutExerciseId: repeated.id,
      sets: [recordedSets.last],
      autoFillEnabled: true,
    );
    expect((await repository.findActive('a'))!.exercises, [
      expected.first.copyWith(sets: [recordedSets.last]),
      ...expected.skip(1),
    ]);
    final beforeDeletion = await repository.findActive('a');
    await expectLater(
      repository.removeExercise(
        uid: 'a',
        workoutId: workoutId,
        workoutExerciseId: repeated.id,
        remainingSupersetMemberId: 'missing',
      ),
      throwsStateError,
    );
    expect(await repository.findActive('a'), beforeDeletion);
    await repository.removeExercise(
      uid: 'a',
      workoutId: workoutId,
      workoutExerciseId: repeated.id,
      remainingSupersetMemberId: added.first.id,
    );
    expect((await repository.findActive('a'))!.exercises, [
      expected[1].copyWith(supersetId: null),
      newCustom,
    ]);
    auth.userId = 'b';
    final other = await repository.start(
      uid: 'b',
      name: 'Other',
      startedAt: DateTime(2026),
      bodyWeightKg: 72.5,
    );
    await repository.addExercises(
      uid: 'b',
      workoutId: other.session.id,
      exerciseIds: [definition.exerciseId],
    );
    await expectLater(
      repository.removeExercise(
        uid: 'b',
        workoutId: other.session.id,
        workoutExerciseId: repeated.id,
      ),
      throwsStateError,
    );
    auth.userId = 'a';
    await repository.discard(uid: 'a', workoutId: workoutId);
    expect(
      await database.select(database.workoutSessionExercises).get(),
      hasLength(1),
    );
    expect(await database.select(database.pendingChanges).get(), isEmpty);
    expect(await database.select(database.syncMetadata).get(), isEmpty);
  });

  test(
    'rejects a pending exercise addition after the account changes',
    () async {
      final database = TrainingDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final auth = TestAuthGateway(userId: 'a');
      addTearDown(auth.close);
      final catalog = _PendingCatalog();
      final reader = ExerciseDefinitionReader(
        catalog: catalog,
        customExercises: TestCustomExerciseRepository(),
      );
      final repository = DriftWorkoutRepository(
        database: database,
        routines: const TestRoutineRepository(),
        local: WorkoutLocalDataSource(
          database,
          PendingChangesDataSource(database),
        ),
        auth: auth,
        definitions: reader,
      );
      final cubit = ActiveWorkoutCubit(repository, 'a');
      await cubit.restore();
      await cubit.start(
        name: 'Workout',
        startedAt: DateTime(2026),
        bodyWeightKg: 72.5,
      );
      final started = await repository.findActive('a');
      final definitions = await AssetExerciseCatalogRepository().loadAll();
      final adding = cubit.addExercises(
        workoutId: started!.id,
        exerciseIds: [definitions.first.exerciseId],
      );
      auth.userId = 'b';
      await cubit.close();
      catalog.completion.complete(definitions);
      expect(await adding, isFalse);
      expect(
        await database.select(database.workoutSessionExercises).get(),
        isEmpty,
      );
      expect(await database.select(database.pendingChanges).get(), isEmpty);
    },
  );
}

class _PendingCatalog implements ExerciseCatalogRepository {
  final completion = Completer<List<ExerciseDefinition>>();

  @override
  Future<List<ExerciseDefinition>> loadAll() => completion.future;
}
