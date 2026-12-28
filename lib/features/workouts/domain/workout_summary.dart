import 'dart:math';

import '../../exercises/domain/exercise_definition.dart';
import 'workout_session.dart';

typedef WorkoutSummary = ({
  double volumeKg,
  int reps,
  int strengthMainSets,
  bool hasCardio,
  int cardioSeconds,
  double cardioMeters,
});

WorkoutSummary calculateWorkoutSummary(WorkoutSession session) {
  var volumeKg = 0.0;
  var reps = 0;
  var strengthMainSets = 0;
  var hasCardio = false;
  var cardioSeconds = 0;
  var cardioMeters = 0.0;

  for (final exercise in session.exercises) {
    final trackingType = exercise.trackingType;
    final isCardio = exercise.activity == ExerciseActivity.cardio;

    void addPerformance({
      required double weightKg,
      required int repetitions,
      required int durationSeconds,
      required double distanceMeters,
    }) {
      if (isCardio) {
        hasCardio = true;
        cardioSeconds += durationSeconds;
        if (trackingType == ExerciseTrackingType.durationDistance) {
          cardioMeters += distanceMeters;
        }
        return;
      }

      switch (trackingType) {
        case ExerciseTrackingType.weightReps:
          volumeKg += weightKg * repetitions;
          reps += repetitions;
        case ExerciseTrackingType.bodyweightAddedReps:
          volumeKg += (session.bodyWeightKg + weightKg) * repetitions;
          reps += repetitions;
        case ExerciseTrackingType.assistedReps:
          volumeKg += max(0.0, session.bodyWeightKg - weightKg) * repetitions;
          reps += repetitions;
        case ExerciseTrackingType.repsOnly:
          reps += repetitions;
        case ExerciseTrackingType.durationOptionalWeight:
        case ExerciseTrackingType.duration:
        case ExerciseTrackingType.durationDistance:
          break;
      }
    }

    for (final set in exercise.sets) {
      if (set.isCompleted && set.isValidFor(trackingType)) {
        if (!isCardio) strengthMainSets++;
        addPerformance(
          weightKg: set.weightKg,
          repetitions: set.reps,
          durationSeconds: set.durationSeconds,
          distanceMeters: set.distanceMeters,
        );
      }

      for (final drop in set.drops) {
        if (!drop.isCompleted || !drop.isValidFor(trackingType)) continue;
        addPerformance(
          weightKg: drop.weightKg,
          repetitions: drop.reps,
          durationSeconds: drop.durationSeconds,
          distanceMeters: drop.distanceMeters,
        );
      }
    }
  }

  return (
    volumeKg: volumeKg,
    reps: reps,
    strengthMainSets: strengthMainSets,
    hasCardio: hasCardio,
    cardioSeconds: cardioSeconds,
    cardioMeters: cardioMeters,
  );
}
