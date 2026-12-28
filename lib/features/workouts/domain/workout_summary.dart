import 'dart:math';

import '../../exercises/domain/exercise_definition.dart';
import 'workout_session.dart';
import 'workout_session_exercise.dart';

typedef WorkoutSummary = ({
  double volumeKg,
  int reps,
  int totalReps,
  int strengthMainSets,
  int totalStrengthMainSets,
  int cardioMainSets,
  int totalCardioMainSets,
  bool hasCardio,
  int cardioSeconds,
  double cardioMeters,
});

WorkoutSummary calculateWorkoutSummary(WorkoutSession session) {
  final accumulator = _WorkoutSummaryAccumulator();

  for (final exercise in session.exercises) {
    accumulator.addExercise(
      exercise: exercise,
      bodyWeightKg: session.bodyWeightKg,
    );
  }

  return accumulator.toSummary();
}

class _WorkoutSummaryAccumulator {
  double _completedVolumeKg = 0.0;

  int _completedReps = 0;
  int _totalReps = 0;

  int _completedStrengthMainSets = 0;
  int _totalStrengthMainSets = 0;

  int _completedCardioMainSets = 0;
  int _totalCardioMainSets = 0;

  bool _hasCompletedCardio = false;
  int _completedCardioSeconds = 0;
  double _completedCardioMeters = 0.0;

  void addExercise({
    required WorkoutSessionExercise exercise,
    required double bodyWeightKg,
  }) {
    final trackingType = exercise.trackingType;

    final isCardio =
        exercise.activity == ExerciseActivity.cardio;

    final tracksReps =
        !isCardio &&
        trackingType.setFields.contains(PlannedSetField.reps);

    for (final set in exercise.sets) {
      final isCompletedAndValid =
          set.isCompleted && set.isValidFor(trackingType);

      _countMainSet(
        isCardio: isCardio,
        isCompletedAndValid: isCompletedAndValid,
      );

      _addPerformance(
        trackingType: trackingType,
        isCardio: isCardio,
        tracksReps: tracksReps,
        isCompletedAndValid: isCompletedAndValid,
        bodyWeightKg: bodyWeightKg,
        weightKg: set.weightKg,
        repetitions: set.reps,
        durationSeconds: set.durationSeconds,
        distanceMeters: set.distanceMeters,
      );

      for (final drop in set.drops) {
        final isDropCompletedAndValid =
            drop.isCompleted && drop.isValidFor(trackingType);

        _addPerformance(
          trackingType: trackingType,
          isCardio: isCardio,
          tracksReps: tracksReps,
          isCompletedAndValid: isDropCompletedAndValid,
          bodyWeightKg: bodyWeightKg,
          weightKg: drop.weightKg,
          repetitions: drop.reps,
          durationSeconds: drop.durationSeconds,
          distanceMeters: drop.distanceMeters,
        );
      }
    }
  }

  void _countMainSet({
    required bool isCardio,
    required bool isCompletedAndValid,
  }) {
    if (isCardio) {
      _totalCardioMainSets++;

      if (isCompletedAndValid) {
        _completedCardioMainSets++;
      }

      return;
    }

    _totalStrengthMainSets++;

    if (isCompletedAndValid) {
      _completedStrengthMainSets++;
    }
  }

  void _addPerformance({
    required ExerciseTrackingType trackingType,
    required bool isCardio,
    required bool tracksReps,
    required bool isCompletedAndValid,
    required double bodyWeightKg,
    required double weightKg,
    required int repetitions,
    required int durationSeconds,
    required double distanceMeters,
  }) {
    if (tracksReps) {
      _totalReps += repetitions;
    }

    if (!isCompletedAndValid) {
      return;
    }

    if (isCardio) {
      _addCompletedCardioPerformance(
        trackingType: trackingType,
        durationSeconds: durationSeconds,
        distanceMeters: distanceMeters,
      );

      return;
    }

    _addCompletedStrengthPerformance(
      trackingType: trackingType,
      bodyWeightKg: bodyWeightKg,
      weightKg: weightKg,
      repetitions: repetitions,
    );
  }

  void _addCompletedCardioPerformance({
    required ExerciseTrackingType trackingType,
    required int durationSeconds,
    required double distanceMeters,
  }) {
    _hasCompletedCardio = true;

    _completedCardioSeconds += durationSeconds;

    if (trackingType == ExerciseTrackingType.durationDistance) {
      _completedCardioMeters += distanceMeters;
    }
  }

  void _addCompletedStrengthPerformance({
    required ExerciseTrackingType trackingType,
    required double bodyWeightKg,
    required double weightKg,
    required int repetitions,
  }) {
    switch (trackingType) {
      case ExerciseTrackingType.weightReps:
        _completedVolumeKg += weightKg * repetitions;
        _completedReps += repetitions;

      case ExerciseTrackingType.bodyweightAddedReps:
        final effectiveWeightKg = bodyWeightKg + weightKg;

        _completedVolumeKg += effectiveWeightKg * repetitions;
        _completedReps += repetitions;

      case ExerciseTrackingType.assistedReps:
        final effectiveWeightKg = max(
          0.0,
          bodyWeightKg - weightKg,
        );

        _completedVolumeKg += effectiveWeightKg * repetitions;
        _completedReps += repetitions;

      case ExerciseTrackingType.repsOnly:
        _completedReps += repetitions;

      case ExerciseTrackingType.durationOptionalWeight:
      case ExerciseTrackingType.duration:
      case ExerciseTrackingType.durationDistance:
        break;
    }
  }

  WorkoutSummary toSummary() {
    return (
      volumeKg: _completedVolumeKg,
      reps: _completedReps,
      totalReps: _totalReps,
      strengthMainSets: _completedStrengthMainSets,
      totalStrengthMainSets: _totalStrengthMainSets,
      cardioMainSets: _completedCardioMainSets,
      totalCardioMainSets: _totalCardioMainSets,
      hasCardio: _hasCompletedCardio,
      cardioSeconds: _completedCardioSeconds,
      cardioMeters: _completedCardioMeters,
    );
  }
}