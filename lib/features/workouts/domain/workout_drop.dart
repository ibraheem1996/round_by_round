import 'dart:math';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../exercises/domain/exercise_definition.dart';
import 'workout_set.dart';

part 'workout_drop.freezed.dart';

@freezed
abstract class WorkoutDrop with _$WorkoutDrop {
  const WorkoutDrop._();

  const factory WorkoutDrop({
    required String id,
    @Default(0) double weightKg,
    @Default(0) int reps,
    @Default(0) int durationSeconds,
    @Default(0) double distanceMeters,
    @Default(false) bool isCompleted,
  }) = _WorkoutDrop;

  factory WorkoutDrop.create({required WorkoutSet parentSet}) {
    final previousDrop = parentSet.drops.lastOrNull;
    final random = Random.secure();
    final id = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    return WorkoutDrop(
      id: id,
      weightKg: previousDrop?.weightKg ?? parentSet.weightKg,
      reps: previousDrop?.reps ?? parentSet.reps,
      durationSeconds:
          previousDrop?.durationSeconds ?? parentSet.durationSeconds,
      distanceMeters: previousDrop?.distanceMeters ?? parentSet.distanceMeters,
    );
  }

  num valueFor(PlannedSetField field) => switch (field) {
    PlannedSetField.weightKg => weightKg,
    PlannedSetField.reps => reps,
    PlannedSetField.durationSeconds => durationSeconds,
    PlannedSetField.distanceMeters => distanceMeters,
  };

  WorkoutDrop withValue({required PlannedSetField field, required num value}) {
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
