import 'package:freezed_annotation/freezed_annotation.dart';

import '../../exercises/domain/exercise_definition.dart';

part 'routine.freezed.dart';

@freezed
abstract class Routine with _$Routine {
  const factory Routine({
    required String routineId,
    required String name,
    @Default([]) List<PlannedExercise> exercises,
  }) = _Routine;
}

@freezed
abstract class RoutineDraft with _$RoutineDraft {
  const factory RoutineDraft({
    required String name,
    @Default([]) List<PlannedExercise> exercises,
  }) = _RoutineDraft;
}

@freezed
abstract class PlannedExercise with _$PlannedExercise {
  const factory PlannedExercise({
    required String exerciseId,
    int? supersetId,
    @Default([]) List<PlannedSet> sets,
  }) = _PlannedExercise;
}

@freezed
abstract class PlannedSet with _$PlannedSet {
  const PlannedSet._();

  const factory PlannedSet({
    required String setId,
    double? weightKg,
    int? reps,
    int? durationSeconds,
    double? distanceMeters,
    @Default([]) List<PlannedDrop> drops,
  }) = _PlannedSet;

  num? valueFor(PlannedSetField field) => switch (field) {
    PlannedSetField.weightKg => weightKg,
    PlannedSetField.reps => reps,
    PlannedSetField.durationSeconds => durationSeconds,
    PlannedSetField.distanceMeters => distanceMeters,
  };

  PlannedSet withValue({required PlannedSetField field, required num? value}) {
    return switch (field) {
      PlannedSetField.weightKg => copyWith(weightKg: value?.toDouble()),
      PlannedSetField.reps => copyWith(reps: value as int?),
      PlannedSetField.durationSeconds => copyWith(
        durationSeconds: value as int?,
      ),
      PlannedSetField.distanceMeters => copyWith(
        distanceMeters: value?.toDouble(),
      ),
    };
  }
}

@freezed
abstract class PlannedDrop with _$PlannedDrop {
  const PlannedDrop._();

  const factory PlannedDrop({
    required String dropId,
    double? weightKg,
    int? reps,
    int? durationSeconds,
    double? distanceMeters,
  }) = _PlannedDrop;

  num? valueFor(PlannedSetField field) => switch (field) {
    PlannedSetField.weightKg => weightKg,
    PlannedSetField.reps => reps,
    PlannedSetField.durationSeconds => durationSeconds,
    PlannedSetField.distanceMeters => distanceMeters,
  };

  PlannedDrop withValue({required PlannedSetField field, required num? value}) {
    return switch (field) {
      PlannedSetField.weightKg => copyWith(weightKg: value?.toDouble()),
      PlannedSetField.reps => copyWith(reps: value as int?),
      PlannedSetField.durationSeconds => copyWith(
        durationSeconds: value as int?,
      ),
      PlannedSetField.distanceMeters => copyWith(
        distanceMeters: value?.toDouble(),
      ),
    };
  }
}

List<PlannedExercise> clearSingletonSupersets(List<PlannedExercise> exercises) {
  final membershipCounts = countSupersetMembers(exercises);
  return [
    for (final exercise in exercises)
      if (membershipCounts[exercise.supersetId] == 1)
        exercise.copyWith(supersetId: null)
      else
        exercise,
  ];
}

Map<int, int> countSupersetMembers(List<PlannedExercise> exercises) {
  final membershipCounts = <int, int>{};
  for (final exercise in exercises) {
    if (exercise.supersetId case final supersetId?) {
      membershipCounts.update(
        supersetId,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
  }
  return membershipCounts;
}

List<PlannedExercise> excludeDeletedRoutineExercises({
  required List<PlannedExercise> exercises,
  required Set<String> deletedExerciseIds,
}) {
  return clearSingletonSupersets([
    for (final exercise in exercises)
      if (!deletedExerciseIds.contains(exercise.exerciseId)) exercise,
  ]);
}
