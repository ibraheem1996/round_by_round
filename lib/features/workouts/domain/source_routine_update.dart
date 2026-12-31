import '../../routines/domain/routine.dart';
import 'workout_routine_draft.dart';
import 'workout_session.dart';
import 'workout_session_exercise.dart';

Routine applyWorkoutToSourceRoutine({
  required Routine sourceRoutine,
  required WorkoutSession preparedWorkout,
  required bool updateValues,
  required bool updatePlan,
  required Set<String> deletedExerciseIds,
}) {
  if (!updateValues && !updatePlan) return sourceRoutine;

  final originalExercises = {
    for (final exercise in sourceRoutine.exercises)
      exercise.exerciseId: exercise,
  };
  final workoutExercises = {
    for (final exercise in preparedWorkout.exercises)
      exercise.exerciseId: exercise,
  };
  final workoutPlan = routineDraftFromWorkout(preparedWorkout);
  final performedPlans = {
    for (final exercise in workoutPlan.exercises) exercise.exerciseId: exercise,
  };
  final orderedExercises = updatePlan
      ? workoutPlan.exercises
      : sourceRoutine.exercises;

  final exercises = <PlannedExercise>[];
  for (final exercise in orderedExercises) {
    final exerciseId = exercise.exerciseId;
    final workoutExercise = workoutExercises[exerciseId];
    if (workoutExercise == null) {
      exercises.add(exercise);
      continue;
    }

    final original = originalExercises[exerciseId];
    final performed = performedPlans[exerciseId]!;
    final sets = _mergeSets(
      original: original?.sets ?? const [],
      performed: performed.sets,
      workoutExercise: workoutExercise,
      updateValues: updateValues,
      updatePlan: updatePlan,
    );
    exercises.add(exercise.copyWith(sets: sets));
  }

  return sourceRoutine.copyWith(
    exercises: excludeDeletedRoutineExercises(
      exercises: exercises,
      deletedExerciseIds: deletedExerciseIds,
    ),
  );
}

List<PlannedSet> _mergeSets({
  required List<PlannedSet> original,
  required List<PlannedSet> performed,
  required WorkoutSessionExercise workoutExercise,
  required bool updateValues,
  required bool updatePlan,
}) {
  final originalSets = {for (final set in original) set.setId: set};
  final performedSets = {for (final set in performed) set.setId: set};
  final workoutSets = {for (final set in workoutExercise.sets) set.id: set};
  final orderedSets = updatePlan ? performed : original;

  final sets = <PlannedSet>[];
  for (final set in orderedSets) {
    final originalSet = originalSets[set.setId];
    final workoutSet = workoutSets[set.setId];
    if (workoutSet == null) {
      sets.add(set);
      continue;
    }
    if (originalSet == null && !workoutSet.isCompleted) continue;

    final performedSet = performedSets[set.setId]!;
    final setWithValues =
        originalSet == null || (updateValues && workoutSet.isCompleted)
        ? performedSet
        : originalSet;
    final originalDrops = {
      for (final drop in originalSet?.drops ?? const <PlannedDrop>[])
        drop.dropId: drop,
    };
    final performedDrops = {
      for (final drop in performedSet.drops) drop.dropId: drop,
    };
    final completedDropIds = {
      for (final drop in workoutSet.drops)
        if (drop.isCompleted) drop.id,
    };
    final orderedDrops = updatePlan ? performedSet.drops : originalSet!.drops;
    final drops = <PlannedDrop>[];
    for (final drop in orderedDrops) {
      final originalDrop = originalDrops[drop.dropId];
      final isCompleted = completedDropIds.contains(drop.dropId);
      if (originalDrop == null && !isCompleted) continue;

      final dropWithValues =
          originalDrop == null || (updateValues && isCompleted)
          ? performedDrops[drop.dropId]!
          : originalDrop;
      drops.add(dropWithValues);
    }
    sets.add(setWithValues.copyWith(drops: drops));
  }
  return sets;
}
