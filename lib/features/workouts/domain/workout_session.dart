import 'package:freezed_annotation/freezed_annotation.dart';

import 'workout_session_exercise.dart';

part 'workout_session.freezed.dart';

enum WorkoutStatus { active, completed }

enum WorkoutSource { empty, routine }

@freezed
abstract class WorkoutSession with _$WorkoutSession {
  const WorkoutSession._();

  const factory WorkoutSession({
    required String id,
    required String name,
    required WorkoutStatus status,
    required WorkoutSource source,
    String? sourceId,
    required DateTime startedAt,
    required double bodyWeightKg,
    DateTime? finishedAt,
    required DateTime timerStartedAt,
    Duration? pausedDuration,
    @Default([]) List<WorkoutSessionExercise> exercises,
  }) = _WorkoutSession;

  int get completedExerciseCount =>
      exercises.where((exercise) => exercise.isCompleted).length;

  int get totalSetCount =>
      exercises.fold(0, (count, exercise) => count + exercise.totalSetCount);

  int get completedSetCount => exercises.fold(
    0,
    (count, exercise) => count + exercise.completedSetCount,
  );

  Map<String, int?> membershipsForAddingToSuperset({
    required String workoutExerciseId,
    required String targetWorkoutExerciseId,
  }) {
    if (workoutExerciseId == targetWorkoutExerciseId) return {};

    final source = exercises
        .where((exercise) => exercise.id == workoutExerciseId)
        .firstOrNull;
    final target = exercises
        .where((exercise) => exercise.id == targetWorkoutExerciseId)
        .firstOrNull;
    if (source == null || source.supersetId != null || target == null) {
      return {};
    }

    final targetSupersetId = target.supersetId;
    if (targetSupersetId != null) return {source.id: targetSupersetId};

    final usedIds = {for (final exercise in exercises) exercise.supersetId};
    var availableId = 1;
    while (usedIds.contains(availableId)) {
      availableId++;
    }
    return {source.id: availableId, target.id: availableId};
  }

  Map<String, int?> membershipsForRemovingFromSuperset({
    required String workoutExerciseId,
  }) {
    final source = exercises
        .where((exercise) => exercise.id == workoutExerciseId)
        .firstOrNull;
    final supersetId = source?.supersetId;
    if (supersetId == null) return {};

    final remainingMembers = exercises
        .where(
          (exercise) =>
              exercise.id != workoutExerciseId &&
              exercise.supersetId == supersetId,
        )
        .take(2)
        .toList();
    return {
      workoutExerciseId: null,
      if (remainingMembers.length == 1) remainingMembers.single.id: null,
    };
  }

  WorkoutSession withSupersetMemberships({
    required Map<String, int?> memberships,
  }) {
    if (memberships.isEmpty) return this;

    return copyWith(
      exercises: [
        for (final exercise in exercises)
          if (memberships.containsKey(exercise.id))
            exercise.copyWith(supersetId: memberships[exercise.id])
          else
            exercise,
      ],
    );
  }

  bool get isTimerRunning =>
      status == WorkoutStatus.active && pausedDuration == null;

  Duration elapsedAt(DateTime now) {
    final end = finishedAt;
    if (end != null) return end.difference(startedAt);

    final elapsed = pausedDuration ?? now.difference(timerStartedAt);
    return elapsed.isNegative ? Duration.zero : elapsed;
  }
}
