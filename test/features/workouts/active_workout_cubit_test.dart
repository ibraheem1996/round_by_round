import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/features/exercises/data/asset_exercise_catalog_repository.dart';
import 'package:round_by_round/features/exercises/domain/exercise_definition.dart';
import 'package:round_by_round/features/routines/domain/routine.dart';
import 'package:round_by_round/features/workouts/presentation/cubit/active_workout_cubit.dart';
import 'package:round_by_round/features/workouts/presentation/cubit/active_workout_state.dart';
import 'package:round_by_round/features/workouts/domain/workout_drop.dart';
import 'package:round_by_round/features/workouts/domain/workout_set.dart';
import 'package:round_by_round/features/workouts/domain/workout_session_exercise.dart';

import '../../support/test_workout_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ignores duplicate additions and replacements before writing', () async {
    const benchId = 'builtin:barbell_bench_press';
    const deadliftId = 'builtin:deadlift';
    const inclineBenchId = 'builtin:incline_bench_press';
    final repository = TestWorkoutRepository();
    final cubit = ActiveWorkoutCubit(repository, 'a');
    addTearDown(cubit.close);
    await cubit.restore();
    await cubit.start(
      name: 'Workout',
      startedAt: DateTime(2026),
      bodyWeightKg: 72.5,
    );
    final workoutId = (cubit.state as WorkoutReady).session!.id;
    expect(
      await cubit.addExercises(
        workoutId: workoutId,
        exerciseIds: [benchId, deadliftId],
      ),
      isTrue,
    );
    final beforeDuplicates = cubit.state as WorkoutReady;
    final bench = beforeDuplicates.session!.exercises.first;
    repository.failExerciseWrite = true;

    for (final exerciseIds in [
      [inclineBenchId, benchId],
      [inclineBenchId, inclineBenchId],
    ]) {
      expect(
        await cubit.addExercises(
          workoutId: workoutId,
          exerciseIds: exerciseIds,
        ),
        isTrue,
      );
    }
    expect(
      await cubit.replaceExercise(
        workoutId: workoutId,
        workoutExerciseId: bench.id,
        exerciseId: deadliftId,
      ),
      isTrue,
    );
    expect(cubit.state, beforeDuplicates);
    expect(repository.sessions['a'], beforeDuplicates.session);
  });

  test(
    'planned main sets govern autofill until the last main set is removed',
    () async {
      const benchId = 'builtin:barbell_bench_press';
      final catalog = AssetExerciseCatalogRepository();
      final definitions = await catalog.loadAll();
      final repsOnly = definitions.firstWhere(
        (exercise) => exercise.trackingType == ExerciseTrackingType.repsOnly,
      );
      final repository = TestWorkoutRepository(catalog: catalog);
      final cubit = ActiveWorkoutCubit(repository, 'a');
      addTearDown(cubit.close);
      await cubit.restore();
      final routine = Routine(
        routineId: 'routine-a',
        name: 'Routine',
        exercises: [
          const PlannedExercise(
            exerciseId: benchId,
            supersetId: 1,
            sets: [
              PlannedSet(
                setId: 'valid',
                weightKg: 10,
                reps: 5,
                drops: [PlannedDrop(dropId: 'drop', reps: 3)],
              ),
              PlannedSet(setId: 'incomplete', weightKg: 7),
            ],
          ),
          PlannedExercise(
            exerciseId: repsOnly.exerciseId,
            supersetId: 1,
            sets: const [
              PlannedSet(
                setId: 'drop-only',
                drops: [PlannedDrop(dropId: 'drop', reps: 3)],
              ),
              PlannedSet(setId: 'empty'),
            ],
          ),
        ],
      );
      expect(
        await cubit.start(
          name: routine.name,
          startedAt: DateTime(2026),
          bodyWeightKg: 80,
          routine: routine,
        ),
        WorkoutStartResult.started,
      );

      final workoutId = (cubit.state as WorkoutReady).session!.id;
      final [first, second] = (cubit.state as WorkoutReady).session!.exercises;
      WorkoutSessionExercise occurrence(String id) {
        final session = (cubit.state as WorkoutReady).session!;
        return session.exercises.firstWhere((exercise) => exercise.id == id);
      }

      expect(first.autoFillEnabled, isFalse);
      expect(second.autoFillEnabled, isTrue);
      await cubit.editSetValue(
        workoutId: workoutId,
        workoutExerciseId: first.id,
        setId: 'valid',
        field: PlannedSetField.weightKg,
        value: 14,
      );
      expect(occurrence(first.id).sets.last.weightKg, 7);
      await cubit.editSetValue(
        workoutId: workoutId,
        workoutExerciseId: second.id,
        setId: 'drop-only',
        field: PlannedSetField.reps,
        value: 9,
      );
      expect(occurrence(second.id).sets.last.reps, 9);
      expect(occurrence(second.id).sets.first.drops.single.reps, 3);

      await cubit.addSet(workoutId: workoutId, workoutExerciseId: first.id);
      final copiedSet = occurrence(first.id).sets.last;
      expect(copiedSet, WorkoutSet(id: copiedSet.id, weightKg: 7));
      await cubit.removeSet(
        workoutId: workoutId,
        workoutExerciseId: first.id,
        setId: 'valid',
      );
      await cubit.restore();
      expect(occurrence(first.id).autoFillEnabled, isFalse);
      for (final set in occurrence(first.id).sets) {
        await cubit.removeSet(
          workoutId: workoutId,
          workoutExerciseId: first.id,
          setId: set.id,
        );
      }
      await cubit.restore();
      expect(occurrence(first.id).sets, isEmpty);
      expect(occurrence(first.id).autoFillEnabled, isTrue);
    },
  );

  test(
    'links previously stored repeated occurrences and cleans up their superset',
    () async {
      final catalog = AssetExerciseCatalogRepository();
      final definitions = await catalog.loadAll();
      final strength = definitions.firstWhere(
        (definition) =>
            definition.trackingType == ExerciseTrackingType.repsOnly,
      );
      final cardio = definitions.firstWhere(
        (definition) => definition.group.activity == ExerciseActivity.cardio,
      );
      final replacementCardio = definitions.firstWhere(
        (definition) =>
            definition.group.activity == ExerciseActivity.cardio &&
            definition.exerciseId != cardio.exerciseId,
      );
      final repository = TestWorkoutRepository(catalog: catalog);
      final cubit = ActiveWorkoutCubit(repository, 'a');
      addTearDown(cubit.close);
      final started = await repository.start(
        uid: 'a',
        name: 'Workout',
        startedAt: DateTime(2026),
        bodyWeightKg: 72.5,
      );

      WorkoutReady ready() => cubit.state as WorkoutReady;
      final workoutId = started.session.id;
      await repository.addExercises(
        uid: 'a',
        workoutId: workoutId,
        exerciseIds: [
          strength.exerciseId,
          strength.exerciseId,
          cardio.exerciseId,
          strength.exerciseId,
          strength.exerciseId,
        ],
      );
      await cubit.restore();
      final [first, repeated, cardioOccurrence, other, otherPartner] =
          ready().session!.exercises;
      final setId = first.sets.single.id;
      await cubit.editSetValue(
        workoutId: workoutId,
        workoutExerciseId: first.id,
        setId: setId,
        field: PlannedSetField.reps,
        value: 8,
      );
      await cubit.toggleSetCompletion(
        workoutId: workoutId,
        workoutExerciseId: first.id,
        setId: setId,
      );
      await cubit.updatePerformanceNote(
        workoutId: workoutId,
        workoutExerciseId: first.id,
        note: 'Keep performance',
      );
      cubit.toggleCollapsed(workoutId: workoutId, workoutExerciseId: first.id);
      final beforeLinking = ready();

      Future<bool> link({required String sourceId, required String targetId}) {
        return cubit.addToSuperset(
          workoutId: workoutId,
          workoutExerciseId: sourceId,
          targetWorkoutExerciseId: targetId,
        );
      }

      Future<bool> unlink({required String exerciseId}) {
        return cubit.removeFromSuperset(
          workoutId: workoutId,
          workoutExerciseId: exerciseId,
        );
      }

      Iterable<int?> memberships() {
        return ready().session!.exercises.map(
          (exercise) => exercise.supersetId,
        );
      }

      await link(sourceId: first.id, targetId: first.id);
      await link(sourceId: first.id, targetId: 'missing');
      await link(sourceId: 'missing', targetId: first.id);
      await unlink(exerciseId: first.id);
      expect(repository.supersetWrites, 0);

      expect(await link(sourceId: first.id, targetId: repeated.id), isTrue);
      expect(repository.supersetWrites, 1);
      await link(sourceId: other.id, targetId: otherPartner.id);
      await link(sourceId: cardioOccurrence.id, targetId: repeated.id);
      expect(memberships(), [1, 1, 1, 2, 2]);
      await link(sourceId: first.id, targetId: other.id);
      expect(repository.supersetWrites, 3);

      await unlink(exerciseId: cardioOccurrence.id);
      expect(memberships(), [1, 1, null, 2, 2]);
      final beforeFailure = ready();
      repository.failExerciseWrite = true;
      expect(await unlink(exerciseId: repeated.id), isFalse);
      expect(ready(), beforeFailure);
      expect(repository.sessions['a'], beforeFailure.session);
      repository.failExerciseWrite = false;

      await unlink(exerciseId: repeated.id);
      expect(memberships(), [null, null, null, 2, 2]);
      expect(ready().session!.completedSetCount, 1);
      expect(
        ready().session!.timerStartedAt,
        beforeLinking.session!.timerStartedAt,
      );
      expect(ready().collapsedExerciseIds, beforeLinking.collapsedExerciseIds);
      expect(
        ready().session!.exercises.first,
        beforeLinking.session!.exercises.first,
      );
      await link(sourceId: first.id, targetId: cardioOccurrence.id);
      expect(memberships(), [1, null, 1, 2, 2]);

      expect(
        await cubit.replaceExercise(
          workoutId: workoutId,
          workoutExerciseId: first.id,
          exerciseId: replacementCardio.exerciseId,
        ),
        isTrue,
      );
      final replacement = ready().session!.exercises.first;
      expect(replacement.id, first.id);
      expect(replacement.activity, ExerciseActivity.cardio);
      expect(replacement.supersetId, 1);
      expect(replacement.performanceNote, isNull);
      expect(replacement.sets.single.isCompleted, isFalse);
      expect(ready().collapsedExerciseIds, contains(first.id));

      await cubit.removeExercise(
        workoutId: workoutId,
        workoutExerciseId: first.id,
      );
      expect(memberships(), [null, null, 2, 2]);
      expect(ready().collapsedExerciseIds, isEmpty);
      expect(repository.sessions['a'], ready().session);
    },
  );

  test(
    'records changed fields once, respects barriers and derives progress',
    () async {
      final catalog = AssetExerciseCatalogRepository();
      final definitions = await catalog.loadAll();
      final weightRepsExercises = definitions.where(
        (definition) =>
            definition.trackingType == ExerciseTrackingType.weightReps,
      );
      final repository = TestWorkoutRepository(catalog: catalog);
      final cubit = ActiveWorkoutCubit(repository, 'a');
      addTearDown(cubit.close);
      await cubit.restore();
      await cubit.start(
        name: 'Workout',
        startedAt: DateTime(2026),
        bodyWeightKg: 72.5,
      );
      WorkoutReady ready() => cubit.state as WorkoutReady;
      final workoutId = ready().session!.id;
      await cubit.addExercises(
        workoutId: workoutId,
        exerciseIds: [
          weightRepsExercises.first.exerciseId,
          weightRepsExercises.last.exerciseId,
        ],
      );
      final exercise = ready().session!.exercises.first;
      final setId = exercise.sets.single.id;
      for (var index = 0; index < 4; index++) {
        await cubit.addSet(
          workoutId: workoutId,
          workoutExerciseId: exercise.id,
        );
      }
      List<WorkoutSet> sets() => ready().session!.exercises.first.sets;
      Future<bool> edit(String id, PlannedSetField field, num value) {
        return cubit.editSetValue(
          workoutId: workoutId,
          workoutExerciseId: exercise.id,
          setId: id,
          field: field,
          value: value,
        );
      }

      Future<bool> toggle(String id) {
        return cubit.toggleSetCompletion(
          workoutId: workoutId,
          workoutExerciseId: exercise.id,
          setId: id,
        );
      }

      final writes = repository.setWrites;
      await edit(setId, PlannedSetField.weightKg, 0);
      await toggle(setId);
      expect(repository.setWrites, writes);
      expect(sets().first.manuallyEditedFields, isEmpty);

      await edit(sets()[2].id, PlannedSetField.weightKg, 10);
      await edit(sets()[2].id, PlannedSetField.weightKg, 0);
      await edit(sets()[3].id, PlannedSetField.reps, 8);
      await toggle(sets()[3].id);
      final beforeFill = repository.setWrites;
      await edit(setId, PlannedSetField.weightKg, 25);
      expect(repository.setWrites, beforeFill + 1);
      expect(sets().map((set) => set.weightKg), [25, 25, 0, 0, 0]);
      expect(sets()[1].manuallyEditedFields, isEmpty);
      await edit(sets()[1].id, PlannedSetField.reps, 12);
      expect(sets().map((set) => set.reps), [0, 12, 12, 8, 8]);
      expect(ready().session!.completedSetCount, 1);
      await edit(sets()[3].id, PlannedSetField.reps, 0);
      expect(sets()[3].isCompleted, isTrue);
      expect(ready().session!.completedSetCount, 0);
      await edit(sets()[3].id, PlannedSetField.reps, 6);
      expect(ready().session!.completedSetCount, 1);
      await toggle(sets()[3].id);
      expect(ready().session!.completedSetCount, 0);
      expect(ready().session!.totalSetCount, 6);
      expect(ready().session!.exercises.last.sets.single.reps, 0);

      final confirmed = cubit.state;
      repository.failExerciseWrite = true;
      expect(await edit(setId, PlannedSetField.reps, 5), isFalse);
      expect(cubit.state, confirmed);
    },
  );

  test('saves Drop changes once and derives independent completion', () async {
    final catalog = AssetExerciseCatalogRepository();
    final definitions = await catalog.loadAll();
    final definition = definitions.firstWhere(
      (definition) =>
          definition.trackingType == ExerciseTrackingType.weightReps,
    );
    final repository = TestWorkoutRepository(catalog: catalog);
    final cubit = ActiveWorkoutCubit(repository, 'a');
    addTearDown(cubit.close);
    await cubit.restore();
    await cubit.start(
      name: 'Workout',
      startedAt: DateTime(2026),
      bodyWeightKg: 72.5,
    );
    final workoutId = (cubit.state as WorkoutReady).session!.id;
    await cubit.addExercises(
      workoutId: workoutId,
      exerciseIds: [definition.exerciseId],
    );
    final occurrence = (cubit.state as WorkoutReady).session!.exercises.single;
    final setId = occurrence.sets.single.id;
    final exerciseId = occurrence.id;

    List<WorkoutSet> sets() =>
        (cubit.state as WorkoutReady).session!.exercises.single.sets;
    List<WorkoutDrop> drops() => sets().first.drops;

    Future<bool> addDrop(String parentId) {
      return cubit.addDrop(
        workoutId: workoutId,
        workoutExerciseId: exerciseId,
        setId: parentId,
      );
    }

    Future<bool> editDrop({required String dropId, required int reps}) {
      return cubit.editDropValue(
        workoutId: workoutId,
        workoutExerciseId: exerciseId,
        setId: setId,
        dropId: dropId,
        field: PlannedSetField.reps,
        value: reps,
      );
    }

    Future<bool> toggleDrop({
      required String parentId,
      required String dropId,
    }) {
      return cubit.toggleDropCompletion(
        workoutId: workoutId,
        workoutExerciseId: exerciseId,
        setId: parentId,
        dropId: dropId,
      );
    }

    await cubit.editSetValue(
      workoutId: workoutId,
      workoutExerciseId: exerciseId,
      setId: setId,
      field: PlannedSetField.weightKg,
      value: 27.375,
    );
    var writes = repository.setWrites;
    expect(await addDrop(setId), isTrue);
    writes++;
    expect(repository.setWrites, writes);
    final firstDropId = drops().single.id;
    expect(drops().single, WorkoutDrop(id: firstDropId, weightKg: 27.375));
    await toggleDrop(parentId: setId, dropId: firstDropId);
    await editDrop(dropId: firstDropId, reps: 0);
    expect(repository.setWrites, writes);

    expect(await editDrop(dropId: firstDropId, reps: 7), isTrue);
    writes++;
    expect(repository.setWrites, writes);
    expect(await toggleDrop(parentId: setId, dropId: firstDropId), isTrue);
    writes++;
    expect(repository.setWrites, writes);
    expect(await addDrop(setId), isTrue);
    writes++;
    expect(repository.setWrites, writes);
    final secondDropId = drops().last.id;
    expect(secondDropId, isNot(firstDropId));
    expect(
      drops().last,
      WorkoutDrop(id: secondDropId, weightKg: 27.375, reps: 7),
    );
    expect(sets().first.reps, 0);
    expect(sets().first.isCompleted, isFalse);
    final partial = (cubit.state as WorkoutReady).session!;
    expect(partial.totalSetCount, 3);
    expect(partial.completedSetCount, 1);
    expect(partial.completedExerciseCount, 0);

    await editDrop(dropId: firstDropId, reps: 0);
    expect(drops().first.isCompleted, isTrue);
    final invalid = (cubit.state as WorkoutReady).session!;
    expect(invalid.completedSetCount, 0);
    expect(invalid.exercises.single.hasCompletionMarks, isTrue);
    await editDrop(dropId: firstDropId, reps: 6);
    await toggleDrop(parentId: setId, dropId: secondDropId);
    await cubit.editSetValue(
      workoutId: workoutId,
      workoutExerciseId: exerciseId,
      setId: setId,
      field: PlannedSetField.reps,
      value: 12,
    );
    await cubit.toggleSetCompletion(
      workoutId: workoutId,
      workoutExerciseId: exerciseId,
      setId: setId,
    );
    final complete = (cubit.state as WorkoutReady).session!;
    expect(complete.completedSetCount, 3);
    expect(complete.completedExerciseCount, 1);

    await toggleDrop(parentId: setId, dropId: firstDropId);
    expect(drops().first.reps, 6);
    expect(drops().last.isCompleted, isTrue);
    expect(sets().first.isCompleted, isTrue);

    await cubit.addSet(workoutId: workoutId, workoutExerciseId: exerciseId);
    final next = sets().last;
    expect(next, WorkoutSet(id: next.id, weightKg: 27.375, reps: 12));
    await addDrop(next.id);
    await toggleDrop(parentId: next.id, dropId: sets().last.drops.single.id);
    await cubit.editSetValue(
      workoutId: workoutId,
      workoutExerciseId: exerciseId,
      setId: setId,
      field: PlannedSetField.reps,
      value: 9,
    );
    expect(sets().last.reps, 9);
    expect(sets().last.drops.single.reps, 12);
    expect(drops().map((drop) => drop.reps), [6, 7]);

    final confirmed = cubit.state;
    repository.failExerciseWrite = true;
    expect(await editDrop(dropId: secondDropId, reps: 4), isFalse);
    expect(cubit.state, confirmed);
    repository.failExerciseWrite = false;

    writes = repository.setWrites;
    await cubit.removeDrop(
      workoutId: workoutId,
      workoutExerciseId: exerciseId,
      setId: setId,
      dropId: firstDropId,
    );
    writes++;
    expect(repository.setWrites, writes);
    expect(drops().single.id, secondDropId);
    final survivingSet = sets().last;
    await cubit.removeSet(
      workoutId: workoutId,
      workoutExerciseId: exerciseId,
      setId: setId,
    );
    writes++;
    expect(repository.setWrites, writes);
    expect(sets().single, survivingSet);
  });

  test(
    'copies last set values, removes by identity and preserves confirmed state',
    () async {
      final catalog = AssetExerciseCatalogRepository();
      final definition = (await catalog.loadAll()).first;
      final repository = TestWorkoutRepository(catalog: catalog);
      final started = await repository.start(
        uid: 'a',
        name: 'Workout',
        startedAt: DateTime(2026),
        bodyWeightKg: 72.5,
      );
      final workoutId = started.session.id;
      final exercise = (await repository.addExercises(
        uid: 'a',
        workoutId: workoutId,
        exerciseIds: [definition.exerciseId],
      )).single;
      const first = WorkoutSet(id: 'first', weightKg: 15, reps: 10);
      const middle = WorkoutSet(id: 'middle', weightKg: 5);
      const last = WorkoutSet(id: 'last', weightKg: 0, isCompleted: true);
      await repository.updateSets(
        uid: 'a',
        workoutId: workoutId,
        workoutExerciseId: exercise.id,
        sets: [first, middle, last],
        autoFillEnabled: true,
      );
      final cubit = ActiveWorkoutCubit(repository, 'a');
      addTearDown(cubit.close);
      await cubit.restore();
      cubit.toggleCollapsed(
        workoutId: workoutId,
        workoutExerciseId: exercise.id,
      );
      await cubit.updateTimer(workoutId: workoutId, isRunning: false);

      List<WorkoutSet> sets() =>
          (cubit.state as WorkoutReady).session!.exercises.single.sets;
      final before = cubit.state as WorkoutReady;
      final adding = cubit.addSet(
        workoutId: workoutId,
        workoutExerciseId: exercise.id,
      );
      expect(
        await cubit.addSet(
          workoutId: workoutId,
          workoutExerciseId: exercise.id,
        ),
        isFalse,
      );
      expect(await adding, isTrue);
      final copied = sets().last;
      expect(copied.id, isNot(last.id));
      expect(copied, WorkoutSet(id: copied.id, weightKg: 0));
      await cubit.addSet(workoutId: workoutId, workoutExerciseId: exercise.id);
      final next = sets().last;
      expect(next, WorkoutSet(id: next.id, weightKg: 0));
      expect(next.id, isNot(copied.id));
      await cubit.removeSet(
        workoutId: workoutId,
        workoutExerciseId: exercise.id,
        setId: middle.id,
      );
      expect(sets(), [first, last, copied, next]);
      final confirmed = cubit.state;
      repository.failExerciseWrite = true;
      expect(
        await cubit.removeSet(
          workoutId: workoutId,
          workoutExerciseId: exercise.id,
          setId: first.id,
        ),
        isFalse,
      );
      expect(cubit.state, confirmed);
      repository.failExerciseWrite = false;
      for (final set in [...sets()]) {
        expect(
          await cubit.removeSet(
            workoutId: workoutId,
            workoutExerciseId: exercise.id,
            setId: set.id,
          ),
          isTrue,
        );
      }
      expect(sets(), isEmpty);
      final writes = repository.setWrites;
      await cubit.removeSet(
        workoutId: workoutId,
        workoutExerciseId: exercise.id,
        setId: 'missing',
      );
      expect(repository.setWrites, writes);
      await cubit.addSet(workoutId: workoutId, workoutExerciseId: exercise.id);
      expect(sets().single, WorkoutSet(id: sets().single.id));
      expect(repository.reads, 1);
      expect(repository.setWrites, 10);
      final after = cubit.state as WorkoutReady;
      expect(after.collapsedExerciseIds, before.collapsedExerciseIds);
      expect(after.session!.pausedDuration, before.session!.pausedDuration);
    },
  );

  test(
    'maintains confirmed exercises, folding and timer through local writes',
    () async {
      final catalog = AssetExerciseCatalogRepository();
      final definitions = await catalog.loadAll();
      final repository = TestWorkoutRepository(catalog: catalog);
      final cubit = ActiveWorkoutCubit(repository, 'a');
      addTearDown(cubit.close);
      await cubit.restore();
      await cubit.start(
        name: 'Workout',
        startedAt: DateTime.now(),
        bodyWeightKg: 72.5,
      );
      final workoutId = (cubit.state as WorkoutReady).session!.id;
      final adding = cubit.addExercises(
        workoutId: workoutId,
        exerciseIds: [definitions.first.exerciseId],
      );
      expect(
        await cubit.addExercises(
          workoutId: workoutId,
          exerciseIds: [definitions.last.exerciseId],
        ),
        isFalse,
      );
      expect(await adding, isTrue);
      final occurrence =
          (cubit.state as WorkoutReady).session!.exercises.single;
      cubit.toggleCollapsed(
        workoutId: workoutId,
        workoutExerciseId: occurrence.id,
      );
      expect(
        await cubit.updateTimer(workoutId: workoutId, isRunning: false),
        isTrue,
      );
      expect(await cubit.rename(workoutId: workoutId, name: 'Renamed'), isTrue);
      expect(
        await cubit.updateTimer(
          workoutId: workoutId,
          isRunning: false,
          elapsed: const Duration(minutes: 15),
        ),
        isTrue,
      );
      final paused = cubit.state as WorkoutReady;
      expect(paused.session!.name, 'Renamed');
      expect(paused.session!.pausedDuration, const Duration(minutes: 15));
      expect(paused.session!.exercises, [occurrence]);
      expect(paused.collapsedExerciseIds, {occurrence.id});
      repository.failExerciseWrite = true;
      expect(
        await cubit.removeExercise(
          workoutId: workoutId,
          workoutExerciseId: occurrence.id,
        ),
        isFalse,
      );
      expect(cubit.state, paused);
      repository.failExerciseWrite = false;
      expect(
        await cubit.updatePerformanceNote(
          workoutId: workoutId,
          workoutExerciseId: occurrence.id,
          note: 'Note',
        ),
        isTrue,
      );
      expect(
        (cubit.state as WorkoutReady).session!.pausedDuration,
        paused.session!.pausedDuration,
      );
      expect(
        await cubit.replaceExercise(
          workoutId: workoutId,
          workoutExerciseId: occurrence.id,
          exerciseId: definitions.first.exerciseId,
        ),
        isTrue,
      );
      final replacement =
          (cubit.state as WorkoutReady).session!.exercises.single;
      expect(replacement, occurrence.copyWith(sets: replacement.sets));
      expect(replacement.sets.single.id, isNot(occurrence.sets.single.id));
      expect((cubit.state as WorkoutReady).collapsedExerciseIds, {
        occurrence.id,
      });
      expect(
        await cubit.updateTimer(workoutId: workoutId, isRunning: true),
        isTrue,
      );
      expect((cubit.state as WorkoutReady).session!.isTimerRunning, isTrue);
      expect(
        await cubit.removeExercise(
          workoutId: workoutId,
          workoutExerciseId: occurrence.id,
        ),
        isTrue,
      );
      expect((cubit.state as WorkoutReady).session!.exercises, isEmpty);
      expect((cubit.state as WorkoutReady).collapsedExerciseIds, isEmpty);
      expect(repository.reads, 1);
    },
  );
}
