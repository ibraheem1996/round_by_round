import '../../exercises/domain/exercise_definition.dart';
import '../../routines/domain/routine.dart';
import 'workout_drop.dart';
import 'workout_session.dart';
import 'workout_set.dart';

RoutineDraft routineDraftFromWorkout(WorkoutSession workout) {
  final exercises = <PlannedExercise>[];
  for (final exercise in workout.exercises) {
    final fields = exercise.trackingType.setFields;
    exercises.add(
      PlannedExercise(
        exerciseId: exercise.exerciseId,
        supersetId: exercise.supersetId,
        sets: [
          for (final set in exercise.sets)
            plannedSetFromWorkout(
              set: set,
              fields: fields,
              drops: [
                for (final drop in set.drops)
                  plannedDropFromWorkout(drop: drop, fields: fields),
              ],
            ),
        ],
      ),
    );
  }
  return RoutineDraft(name: workout.name, exercises: exercises);
}

PlannedSet plannedSetFromWorkout({
  required WorkoutSet set,
  required List<PlannedSetField> fields,
  required List<PlannedDrop> drops,
}) {
  return PlannedSet(
    setId: set.id,
    weightKg: fields.contains(PlannedSetField.weightKg) ? set.weightKg : null,
    reps: fields.contains(PlannedSetField.reps) ? set.reps : null,
    durationSeconds: fields.contains(PlannedSetField.durationSeconds)
        ? set.durationSeconds
        : null,
    distanceMeters: fields.contains(PlannedSetField.distanceMeters)
        ? set.distanceMeters
        : null,
    drops: drops,
  );
}

PlannedDrop plannedDropFromWorkout({
  required WorkoutDrop drop,
  required List<PlannedSetField> fields,
}) {
  return PlannedDrop(
    dropId: drop.id,
    weightKg: fields.contains(PlannedSetField.weightKg) ? drop.weightKg : null,
    reps: fields.contains(PlannedSetField.reps) ? drop.reps : null,
    durationSeconds: fields.contains(PlannedSetField.durationSeconds)
        ? drop.durationSeconds
        : null,
    distanceMeters: fields.contains(PlannedSetField.distanceMeters)
        ? drop.distanceMeters
        : null,
  );
}
