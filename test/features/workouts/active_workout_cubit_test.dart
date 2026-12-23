import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/features/exercises/data/asset_exercise_catalog_repository.dart';
import 'package:round_by_round/features/workouts/presentation/cubit/active_workout_cubit.dart';
import 'package:round_by_round/features/workouts/presentation/cubit/active_workout_state.dart';
import 'package:round_by_round/features/workouts/domain/workout_set.dart';

import '../../support/test_workout_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
