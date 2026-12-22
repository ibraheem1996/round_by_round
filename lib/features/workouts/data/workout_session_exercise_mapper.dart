import 'package:drift/drift.dart';

import '../../../core/storage/training_database.dart';
import '../../exercises/domain/exercise_definition.dart';
import '../domain/workout_session_exercise.dart';

abstract final class WorkoutSessionExerciseMapper {
  static WorkoutSessionExercise fromDefinition({
    required ExerciseDefinition definition,
    required String occurrenceId,
  }) {
    return WorkoutSessionExercise(
      id: occurrenceId,
      exerciseId: definition.exerciseId,
      nameAr: definition.displayName('ar'),
      nameEn: definition.displayName('en'),
      trackingType: definition.trackingType,
      exerciseGroup: definition.group,
      primaryMuscle: definition.primaryMuscle,
      imageRef: definition.imageRef,
      note: definition.note,
    );
  }

  static WorkoutSessionExercise fromStored(
    StoredWorkoutSessionExercise storedExercise,
  ) {
    return WorkoutSessionExercise(
      id: storedExercise.id,
      exerciseId: storedExercise.exerciseId,
      nameAr: storedExercise.nameAr,
      nameEn: storedExercise.nameEn,
      trackingType: ExerciseTrackingType.values.byName(
        storedExercise.trackingType,
      ),
      exerciseGroup: ExerciseGroup.values.byName(storedExercise.exerciseGroup),
      primaryMuscle: storedExercise.primaryMuscle,
      imageRef: storedExercise.imageRef,
      note: storedExercise.note,
      performanceNote: storedExercise.performanceNote,
    );
  }

  static WorkoutSessionExercisesCompanion toCompanion(
    WorkoutSessionExercise exercise,
  ) {
    return WorkoutSessionExercisesCompanion(
      id: Value(exercise.id),
      exerciseId: Value(exercise.exerciseId),
      nameAr: Value(exercise.nameAr),
      nameEn: Value(exercise.nameEn),
      trackingType: Value(exercise.trackingType.name),
      exerciseGroup: Value(exercise.exerciseGroup.name),
      primaryMuscle: Value(exercise.primaryMuscle),
      imageRef: Value(exercise.imageRef),
      note: Value(exercise.note),
      performanceNote: Value(exercise.performanceNote),
    );
  }
}
