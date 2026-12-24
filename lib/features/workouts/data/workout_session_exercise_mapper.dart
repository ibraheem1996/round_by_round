import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/storage/training_database.dart';
import '../../exercises/domain/exercise_definition.dart';
import '../domain/workout_session_exercise.dart';
import '../domain/workout_set.dart';

abstract final class WorkoutSessionExerciseMapper {
  static WorkoutSessionExercise fromDefinition({
    required ExerciseDefinition definition,
    required String workoutExerciseId,
    required List<WorkoutSet> sets,
  }) {
    return WorkoutSessionExercise(
      id: workoutExerciseId,
      exerciseId: definition.exerciseId,
      nameAr: definition.displayName('ar'),
      nameEn: definition.displayName('en'),
      trackingType: definition.trackingType,
      exerciseGroup: definition.group,
      primaryMuscle: definition.primaryMuscle,
      imageRef: definition.imageRef,
      note: definition.note,
      sets: sets,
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
      sets: _decodeSets(storedExercise.setsJson),
    );
  }

  static String encodeSets(List<WorkoutSet> sets) {
    final serializedSets = [
      for (final set in sets)
        {
          'id': set.id,
          'weightKg': set.weightKg,
          'reps': set.reps,
          'durationSeconds': set.durationSeconds,
          'distanceMeters': set.distanceMeters,
          'isCompleted': set.isCompleted,
          'manuallyEditedFields': [
            for (final field in set.manuallyEditedFields) field.name,
          ],
        },
    ];
    return jsonEncode(serializedSets);
  }

  static List<WorkoutSet> _decodeSets(String setsJson) {
    final serializedSets = jsonDecode(setsJson) as List<Object?>;
    final setRecords = serializedSets.cast<Map<String, Object?>>();
    return [
      for (final serializedSet in setRecords)
        WorkoutSet(
          id: serializedSet['id'] as String,
          weightKg: (serializedSet['weightKg'] as num).toDouble(),
          reps: serializedSet['reps'] as int,
          durationSeconds: serializedSet['durationSeconds'] as int,
          distanceMeters: (serializedSet['distanceMeters'] as num).toDouble(),
          isCompleted: serializedSet['isCompleted'] as bool,
          manuallyEditedFields: {
            for (final field in serializedSet['manuallyEditedFields'] as List)
              PlannedSetField.values.byName(field as String),
          },
        ),
    ];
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
      setsJson: Value(encodeSets(exercise.sets)),
    );
  }
}
