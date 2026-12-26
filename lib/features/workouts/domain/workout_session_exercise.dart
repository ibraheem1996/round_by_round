import 'package:freezed_annotation/freezed_annotation.dart';

import '../../exercises/domain/exercise_definition.dart';
import 'workout_drop.dart';
import 'workout_set.dart';

part 'workout_session_exercise.freezed.dart';

@freezed
abstract class WorkoutSessionExercise with _$WorkoutSessionExercise {
  const WorkoutSessionExercise._();

  const factory WorkoutSessionExercise({
    required String id,
    required String exerciseId,
    required String nameAr,
    required String nameEn,
    required ExerciseTrackingType trackingType,
    required ExerciseGroup exerciseGroup,
    String? primaryMuscle,
    String? imageRef,
    String? note,
    String? performanceNote,
    int? supersetId,
    @Default([]) List<WorkoutSet> sets,
    @Default(true) bool autoFillEnabled,
  }) = _WorkoutSessionExercise;

  ExerciseActivity get activity => exerciseGroup.activity;

  int get totalSetCount =>
      sets.fold(0, (count, set) => count + 1 + set.drops.length);

  int get completedSetCount {
    var count = 0;
    for (final set in sets) {
      if (set.isCompleted && set.isValidFor(trackingType)) count++;
      count += set.drops
          .where((drop) => drop.isCompleted && drop.isValidFor(trackingType))
          .length;
    }
    return count;
  }

  bool get isCompleted => sets.isNotEmpty && completedSetCount == totalSetCount;

  bool get hasCompletionMarks => sets.any(
    (set) => set.isCompleted || set.drops.any((drop) => drop.isCompleted),
  );

  WorkoutSessionExercise editSetValue({
    required String setId,
    required PlannedSetField field,
    required num value,
  }) {
    final index = sets.indexWhere((set) => set.id == setId);
    if (index == -1 || sets[index].valueFor(field) == value) return this;

    final updatedSets = [...sets];
    final source = sets[index];
    updatedSets[index] = source
        .withValue(field: field, value: value)
        .copyWith(
          manuallyEditedFields: {...source.manuallyEditedFields, field},
        );
    if (autoFillEnabled) {
      for (var nextIndex = index + 1; nextIndex < sets.length; nextIndex++) {
        final next = sets[nextIndex];
        if (next.isCompleted || next.manuallyEditedFields.contains(field)) {
          break;
        }
        updatedSets[nextIndex] = next.withValue(field: field, value: value);
      }
    }
    return copyWith(sets: updatedSets);
  }

  WorkoutSessionExercise toggleSetCompletion({required String setId}) {
    final index = sets.indexWhere((set) => set.id == setId);
    if (index == -1) return this;
    final set = sets[index];
    if (!set.isCompleted && !set.isValidFor(trackingType)) return this;

    final updatedSets = [...sets];
    updatedSets[index] = set.copyWith(isCompleted: !set.isCompleted);
    return copyWith(sets: updatedSets);
  }

  WorkoutSessionExercise addDrop({required String setId}) {
    final setIndex = sets.indexWhere((set) => set.id == setId);
    if (setIndex == -1) return this;

    final set = sets[setIndex];
    final drop = WorkoutDrop.create(parentSet: set);
    return _replaceDrops(setIndex: setIndex, drops: [...set.drops, drop]);
  }

  WorkoutSessionExercise removeDrop({
    required String setId,
    required String dropId,
  }) {
    final setIndex = sets.indexWhere((set) => set.id == setId);
    if (setIndex == -1) return this;

    final drops = sets[setIndex].drops;
    final remaining = drops.where((drop) => drop.id != dropId).toList();
    if (remaining.length == drops.length) return this;

    return _replaceDrops(setIndex: setIndex, drops: remaining);
  }

  WorkoutSessionExercise editDropValue({
    required String setId,
    required String dropId,
    required PlannedSetField field,
    required num value,
  }) {
    final setIndex = sets.indexWhere((set) => set.id == setId);
    if (setIndex == -1) return this;

    final drops = sets[setIndex].drops;
    final dropIndex = drops.indexWhere((drop) => drop.id == dropId);
    if (dropIndex == -1) return this;
    final drop = drops[dropIndex];
    if (drop.valueFor(field) == value) return this;

    final updatedDrops = [...drops];
    updatedDrops[dropIndex] = drop.withValue(field: field, value: value);
    return _replaceDrops(setIndex: setIndex, drops: updatedDrops);
  }

  WorkoutSessionExercise toggleDropCompletion({
    required String setId,
    required String dropId,
  }) {
    final setIndex = sets.indexWhere((set) => set.id == setId);
    if (setIndex == -1) return this;

    final drops = sets[setIndex].drops;
    final dropIndex = drops.indexWhere((drop) => drop.id == dropId);
    if (dropIndex == -1) return this;
    final drop = drops[dropIndex];
    if (!drop.isCompleted && !drop.isValidFor(trackingType)) return this;

    final updatedDrops = [...drops];
    updatedDrops[dropIndex] = drop.copyWith(isCompleted: !drop.isCompleted);
    return _replaceDrops(setIndex: setIndex, drops: updatedDrops);
  }

  WorkoutSessionExercise _replaceDrops({
    required int setIndex,
    required List<WorkoutDrop> drops,
  }) {
    final updatedSets = [...sets];
    updatedSets[setIndex] = sets[setIndex].copyWith(drops: drops);
    return copyWith(sets: updatedSets);
  }

  String displayName(String languageCode) {
    final preferred = languageCode == 'ar' ? nameAr : nameEn;
    return preferred.isNotEmpty
        ? preferred
        : (languageCode == 'ar' ? nameEn : nameAr);
  }
}
