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

  String displayName(String languageCode) {
    final preferred = languageCode == 'ar' ? nameAr : nameEn;
    return preferred.isNotEmpty
        ? preferred
        : (languageCode == 'ar' ? nameEn : nameAr);
  }
}
