import '../../exercises/domain/exercise_definition.dart';
import '../../routines/domain/routine.dart';
import 'workout_routine_draft.dart';
import 'workout_session.dart';
import 'workout_session_exercise.dart';
import 'workout_set.dart';

List<PlannedExercise> applyWorkoutToSourceRoutine({
  required Routine sourceRoutine,
  required WorkoutSession completedWorkout,
  required bool updateRoutineValues,
  required bool updateRoutinePlan,
}) {
  if (updateRoutinePlan) {
    final sourceExercisesById = {
      for (final exercise in sourceRoutine.exercises)
        exercise.exerciseId: exercise,
    };
    return [
      for (final workoutExercise in completedWorkout.exercises)
        PlannedExercise(
          exerciseId: workoutExercise.exerciseId,
          supersetId: workoutExercise.supersetId,
          sets: _mergeSets(
            sourceExercise: sourceExercisesById[workoutExercise.exerciseId],
            workoutExercise: workoutExercise,
            updateRoutineValues: updateRoutineValues,
            updateRoutinePlan: true,
          ),
        ),
    ];
  }
  if (!updateRoutineValues) return sourceRoutine.exercises;

  final workoutExercisesById = {
    for (final exercise in completedWorkout.exercises)
      exercise.exerciseId: exercise,
  };
  final exercises = <PlannedExercise>[];
  for (final sourceExercise in sourceRoutine.exercises) {
    final workoutExercise = workoutExercisesById[sourceExercise.exerciseId];
    if (workoutExercise == null) {
      exercises.add(sourceExercise);
      continue;
    }
    final sets = _mergeSets(
      sourceExercise: sourceExercise,
      workoutExercise: workoutExercise,
      updateRoutineValues: true,
      updateRoutinePlan: false,
    );
    exercises.add(sourceExercise.copyWith(sets: sets));
  }
  return exercises;
}

List<PlannedSet> _mergeSets({
  required PlannedExercise? sourceExercise,
  required WorkoutSessionExercise workoutExercise,
  required bool updateRoutineValues,
  required bool updateRoutinePlan,
}) {
  final fields = workoutExercise.trackingType.setFields;
  final sourceSets = sourceExercise?.sets ?? const <PlannedSet>[];
  if (updateRoutinePlan) {
    final sourceSetsById = {for (final set in sourceSets) set.setId: set};
    final sets = <PlannedSet>[];
    for (final workoutSet in workoutExercise.sets) {
      final sourceSet = sourceSetsById[workoutSet.id];
      if (sourceSet == null && !workoutSet.isCompleted) continue;

      sets.add(
        _mergeSet(
          sourceSet: sourceSet,
          workoutSet: workoutSet,
          fields: fields,
          updateRoutineValues: updateRoutineValues,
          updateRoutinePlan: true,
        ),
      );
    }
    return sets;
  }

  final workoutSetsById = {for (final set in workoutExercise.sets) set.id: set};
  final sets = <PlannedSet>[];
  for (final sourceSet in sourceSets) {
    final workoutSet = workoutSetsById[sourceSet.setId];
    if (workoutSet == null) {
      sets.add(sourceSet);
      continue;
    }

    sets.add(
      _mergeSet(
        sourceSet: sourceSet,
        workoutSet: workoutSet,
        fields: fields,
        updateRoutineValues: true,
        updateRoutinePlan: false,
      ),
    );
  }
  return sets;
}

PlannedSet _mergeSet({
  required PlannedSet? sourceSet,
  required WorkoutSet workoutSet,
  required List<PlannedSetField> fields,
  required bool updateRoutineValues,
  required bool updateRoutinePlan,
}) {
  final sourceDrops = sourceSet?.drops ?? const <PlannedDrop>[];
  final drops = <PlannedDrop>[];
  if (updateRoutinePlan) {
    final sourceDropsById = {for (final drop in sourceDrops) drop.dropId: drop};
    for (final workoutDrop in workoutSet.drops) {
      final sourceDrop = sourceDropsById[workoutDrop.id];
      final shouldCopyValues = sourceDrop == null || updateRoutineValues;
      if (shouldCopyValues && workoutDrop.isCompleted) {
        drops.add(plannedDropFromWorkout(drop: workoutDrop, fields: fields));
      } else if (sourceDrop != null) {
        drops.add(sourceDrop);
      }
    }
  } else {
    final workoutDropsById = {
      for (final drop in workoutSet.drops) drop.id: drop,
    };
    for (final sourceDrop in sourceDrops) {
      final workoutDrop = workoutDropsById[sourceDrop.dropId];
      if (workoutDrop != null && workoutDrop.isCompleted) {
        drops.add(plannedDropFromWorkout(drop: workoutDrop, fields: fields));
      } else {
        drops.add(sourceDrop);
      }
    }
  }

  if (sourceSet == null || (updateRoutineValues && workoutSet.isCompleted)) {
    return plannedSetFromWorkout(set: workoutSet, fields: fields, drops: drops);
  }
  return sourceSet.copyWith(drops: drops);
}
