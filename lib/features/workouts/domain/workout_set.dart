import 'dart:math';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../exercises/domain/exercise_definition.dart';

import 'workout_drop.dart';

part 'workout_set.freezed.dart';

@freezed
abstract class WorkoutSet with _$WorkoutSet {
  const WorkoutSet._();

  const factory WorkoutSet({
    required String id,
    @Default(0) double weightKg,
    @Default(0) int reps,
    @Default(0) int durationSeconds,
    @Default(0) double distanceMeters,
    @Default(false) bool isCompleted,
    @Default({}) Set<PlannedSetField> manuallyEditedFields,
    @Default([]) List<WorkoutDrop> drops,
  }) = _WorkoutSet;

  factory WorkoutSet.create({WorkoutSet? copying}) {
    final random = Random.secure();
    final id = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    return WorkoutSet(
      id: id,
      weightKg: copying?.weightKg ?? 0,
      reps: copying?.reps ?? 0,
      durationSeconds: copying?.durationSeconds ?? 0,
      distanceMeters: copying?.distanceMeters ?? 0,
    );
  }

  num valueFor(PlannedSetField field) => switch (field) {
    PlannedSetField.weightKg => weightKg,
    PlannedSetField.reps => reps,
    PlannedSetField.durationSeconds => durationSeconds,
    PlannedSetField.distanceMeters => distanceMeters,
  };

  WorkoutSet withValue({required PlannedSetField field, required num value}) {
    return switch (field) {
      PlannedSetField.weightKg => copyWith(weightKg: value.toDouble()),
      PlannedSetField.reps => copyWith(reps: value.toInt()),
      PlannedSetField.durationSeconds => copyWith(
        durationSeconds: value.toInt(),
      ),
      PlannedSetField.distanceMeters => copyWith(
        distanceMeters: value.toDouble(),
      ),
    };
  }

  bool isValidFor(ExerciseTrackingType trackingType) {
    return trackingType.setFields.every(
      (field) => field == PlannedSetField.weightKg || valueFor(field) > 0,
    );
  }
}
