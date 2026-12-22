import 'package:freezed_annotation/freezed_annotation.dart';

part 'exercise_definition.freezed.dart';

enum ExerciseSource { builtIn, custom }

enum ExerciseActivity { strength, cardio }

enum PlannedSetField { weightKg, reps, durationSeconds, distanceMeters }

enum ExerciseTrackingType {
  weightReps,
  repsOnly,
  bodyweightAddedReps,
  assistedReps,
  durationOptionalWeight,
  duration,
  durationDistance;

  List<PlannedSetField> get setFields => switch (this) {
    weightReps ||
    bodyweightAddedReps ||
    assistedReps => const [PlannedSetField.weightKg, PlannedSetField.reps],
    repsOnly => const [PlannedSetField.reps],
    durationOptionalWeight => const [
      PlannedSetField.durationSeconds,
      PlannedSetField.weightKg,
    ],
    duration => const [PlannedSetField.durationSeconds],
    durationDistance => const [
      PlannedSetField.durationSeconds,
      PlannedSetField.distanceMeters,
    ],
  };
}

enum ExerciseGroup {
  chest,
  back,
  legs,
  biceps,
  triceps,
  shoulders,
  other,
  cardio;

  ExerciseActivity get activity =>
      this == cardio ? ExerciseActivity.cardio : ExerciseActivity.strength;

  List<ExerciseTrackingType> get trackingTypes => this == cardio
      ? const [
          ExerciseTrackingType.duration,
          ExerciseTrackingType.durationDistance,
        ]
      : const [
          ExerciseTrackingType.weightReps,
          ExerciseTrackingType.repsOnly,
          ExerciseTrackingType.bodyweightAddedReps,
          ExerciseTrackingType.assistedReps,
          ExerciseTrackingType.durationOptionalWeight,
        ];
}

enum Equipment {
  machines,
  noEquipment,
  dumbbell,
  barbell,
  resistanceBand,
  kettlebell,
  other,
}

@freezed
abstract class ExerciseDefinition with _$ExerciseDefinition {
  const ExerciseDefinition._();

  const factory ExerciseDefinition({
    required String exerciseId,
    required ExerciseSource source,
    String? nameAr,
    String? nameEn,
    String? customName,
    String? note,
    DateTime? createdAt,
    required List<String> aliases,
    required ExerciseActivity activity,
    required ExerciseTrackingType trackingType,
    required ExerciseGroup group,
    String? primaryMuscle,
    Equipment? equipment,
    String? imageRef,
    required int sortOrder,
  }) = _ExerciseDefinition;

  String displayName(String languageCode) =>
      customName ??
      (languageCode == 'ar' ? nameAr ?? nameEn : nameEn ?? nameAr) ??
      exerciseId;
}
