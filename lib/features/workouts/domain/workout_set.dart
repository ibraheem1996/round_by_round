import 'dart:math';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'workout_set.freezed.dart';

@freezed
abstract class WorkoutSet with _$WorkoutSet {
  const factory WorkoutSet({
    required String id,
    double? weightKg,
    int? reps,
    int? durationSeconds,
    double? distanceMeters,
    @Default(false) bool isCompleted,
  }) = _WorkoutSet;

  factory WorkoutSet.create({WorkoutSet? copying}) {
    final random = Random.secure();
    final id = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    return WorkoutSet(
      id: id,
      weightKg: copying?.weightKg,
      reps: copying?.reps,
      durationSeconds: copying?.durationSeconds,
      distanceMeters: copying?.distanceMeters,
    );
  }
}
