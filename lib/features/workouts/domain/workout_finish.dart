import '../../exercises/domain/exercise_definition.dart';
import 'workout_session.dart';
import 'workout_session_exercise.dart';
import 'workout_set.dart';

sealed class WorkoutFinishResult {
  const WorkoutFinishResult();
}

final class WorkoutFinishNeedsCorrection extends WorkoutFinishResult {
  const WorkoutFinishNeedsCorrection();
}

final class WorkoutFinishWithoutPerformance extends WorkoutFinishResult {
  const WorkoutFinishWithoutPerformance();
}

final class WorkoutFinishReady extends WorkoutFinishResult {
  const WorkoutFinishReady({
    required this.session,
    required this.incompleteMainSets,
    required this.incompleteDrops,
  });

  final WorkoutSession session;
  final int incompleteMainSets;
  final int incompleteDrops;

  WorkoutSession complete({
    required String name,
    required DateTime startedAt,
    required Duration duration,
    required bool removeIncomplete,
  }) {
    if (name.trim().isEmpty || duration.isNegative) {
      throw ArgumentError('Invalid workout name or duration');
    }

    final exercises = removeIncomplete
        ? session.exercises.map(_removeIncompleteSets).toList()
        : session.exercises;
    return session.copyWith(
      name: name,
      status: WorkoutStatus.completed,
      startedAt: startedAt,
      finishedAt: startedAt.add(duration),
      pausedDuration: null,
      exercises: exercises,
    );
  }
}

WorkoutSessionExercise _removeIncompleteSets(WorkoutSessionExercise exercise) {
  final sets = [
    for (final set in exercise.sets)
      if (set.isCompleted)
        set.copyWith(
          drops: set.drops.where((drop) => drop.isCompleted).toList(),
        ),
  ];
  return exercise.copyWith(
    sets: sets,
    autoFillEnabled: sets.isEmpty || exercise.autoFillEnabled,
  );
}

bool hasCompletedValidDrop({
  required WorkoutSet set,
  required ExerciseTrackingType trackingType,
}) {
  return set.drops.any(
    (drop) => drop.isCompleted && drop.isValidFor(trackingType),
  );
}

WorkoutFinishResult prepareWorkoutFinish(WorkoutSession session) {
  var hasCompletedMainSet = false;
  var incompleteMainSets = 0;
  var incompleteDrops = 0;
  final exercises = session.exercises.toList();

  for (var index = 0; index < exercises.length; index++) {
    final exercise = exercises[index];
    final trackingType = exercise.trackingType;
    final sets = <WorkoutSet>[];

    for (final set in exercise.sets) {
      var hasEligibleDrop = false;
      for (final drop in set.drops) {
        if (!drop.isCompleted) {
          incompleteDrops++;
        } else if (!drop.isValidFor(trackingType)) {
          return const WorkoutFinishNeedsCorrection();
        } else {
          hasEligibleDrop = true;
        }
      }

      final shouldComplete = set.isCompleted || hasEligibleDrop;
      if (shouldComplete && !set.isValidFor(trackingType)) {
        return const WorkoutFinishNeedsCorrection();
      }

      if (shouldComplete) {
        hasCompletedMainSet = true;
      } else {
        incompleteMainSets++;
      }
      sets.add(
        shouldComplete && !set.isCompleted
            ? set.copyWith(isCompleted: true)
            : set,
      );
    }
    exercises[index] = exercise.copyWith(sets: sets);
  }

  if (!hasCompletedMainSet) return const WorkoutFinishWithoutPerformance();

  return WorkoutFinishReady(
    session: session.copyWith(exercises: exercises),
    incompleteMainSets: incompleteMainSets,
    incompleteDrops: incompleteDrops,
  );
}
