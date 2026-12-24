import 'package:freezed_annotation/freezed_annotation.dart';

import '../../exercises/domain/exercise_definition.dart';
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
    @Default([]) List<WorkoutSet> sets,
  }) = _WorkoutSessionExercise;

  ExerciseActivity get activity => exerciseGroup.activity;

  int get completedSetCount {
    return sets
        .where((set) => set.isCompleted && set.isValidFor(trackingType))
        .length;
  }

  bool get isCompleted => sets.isNotEmpty && completedSetCount == sets.length;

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
    for (var nextIndex = index + 1; nextIndex < sets.length; nextIndex++) {
      final next = sets[nextIndex];
      if (next.isCompleted || next.manuallyEditedFields.contains(field)) break;
      updatedSets[nextIndex] = next.withValue(field: field, value: value);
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

  String displayName(String languageCode) {
    final preferred = languageCode == 'ar' ? nameAr : nameEn;
    return preferred.isNotEmpty
        ? preferred
        : (languageCode == 'ar' ? nameEn : nameAr);
  }
}
