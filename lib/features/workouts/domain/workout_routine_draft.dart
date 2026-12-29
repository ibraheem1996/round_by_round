import '../../exercises/domain/exercise_definition.dart';
import '../../routines/domain/routine.dart';
import 'workout_session.dart';

RoutineDraft routineDraftFromWorkout(WorkoutSession workout) {
  final exercises = <PlannedExercise>[];
  for (final exercise in workout.exercises) {
    final fields = exercise.trackingType.setFields;
    final hasWeight = fields.contains(PlannedSetField.weightKg);
    final hasReps = fields.contains(PlannedSetField.reps);
    final hasDuration = fields.contains(PlannedSetField.durationSeconds);
    final hasDistance = fields.contains(PlannedSetField.distanceMeters);

    exercises.add(
      PlannedExercise(
        exerciseId: exercise.exerciseId,
        supersetId: exercise.supersetId,
        sets: [
          for (final set in exercise.sets)
            PlannedSet(
              setId: set.id,
              weightKg: hasWeight ? set.weightKg : null,
              reps: hasReps ? set.reps : null,
              durationSeconds: hasDuration ? set.durationSeconds : null,
              distanceMeters: hasDistance ? set.distanceMeters : null,
              drops: [
                for (final drop in set.drops)
                  PlannedDrop(
                    dropId: drop.id,
                    weightKg: hasWeight ? drop.weightKg : null,
                    reps: hasReps ? drop.reps : null,
                    durationSeconds: hasDuration ? drop.durationSeconds : null,
                    distanceMeters: hasDistance ? drop.distanceMeters : null,
                  ),
              ],
            ),
        ],
      ),
    );
  }
  return RoutineDraft(name: workout.name, exercises: exercises);
}
