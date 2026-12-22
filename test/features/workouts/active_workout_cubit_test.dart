import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/features/exercises/data/asset_exercise_catalog_repository.dart';
import 'package:round_by_round/features/workouts/presentation/cubit/active_workout_cubit.dart';
import 'package:round_by_round/features/workouts/presentation/cubit/active_workout_state.dart';

import '../../support/test_workout_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'maintains confirmed exercises, folding and timer through local writes',
    () async {
      final catalog = AssetExerciseCatalogRepository();
      final definitions = await catalog.loadAll();
      final repository = TestWorkoutRepository(catalog: catalog);
      final cubit = ActiveWorkoutCubit(repository, 'a');
      addTearDown(cubit.close);
      await cubit.restore();
      await cubit.start(name: 'Workout', startedAt: DateTime.now());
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
      cubit.toggleCollapsed(workoutId: workoutId, occurrenceId: occurrence.id);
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
      expect(paused.collapsedOccurrenceIds, {occurrence.id});
      repository.failExerciseWrite = true;
      expect(
        await cubit.removeExercise(
          workoutId: workoutId,
          occurrenceId: occurrence.id,
        ),
        isFalse,
      );
      expect(cubit.state, paused);
      repository.failExerciseWrite = false;
      expect(
        await cubit.updatePerformanceNote(
          workoutId: workoutId,
          occurrenceId: occurrence.id,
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
          occurrenceId: occurrence.id,
          exerciseId: definitions.first.exerciseId,
        ),
        isTrue,
      );
      expect(
        (cubit.state as WorkoutReady).session!.exercises.single,
        occurrence,
      );
      expect((cubit.state as WorkoutReady).collapsedOccurrenceIds, {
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
          occurrenceId: occurrence.id,
        ),
        isTrue,
      );
      expect((cubit.state as WorkoutReady).session!.exercises, isEmpty);
      expect((cubit.state as WorkoutReady).collapsedOccurrenceIds, isEmpty);
      expect(repository.reads, 1);
    },
  );
}
