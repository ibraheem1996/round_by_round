import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/storage/training_database.dart';
import '../../exercises/domain/exercise_definition.dart';
import '../../routines/domain/routine.dart';
import '../domain/workout_drop.dart';
import '../domain/workout_session_exercise.dart';
import '../domain/workout_set.dart';

abstract final class WorkoutSessionExerciseMapper {
  static WorkoutSessionExercise fromDefinition({
    required ExerciseDefinition definition,
    required String workoutExerciseId,
    required List<WorkoutSet> sets,
    int? supersetId,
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
      supersetId: supersetId,
      sets: sets,
    );
  }

  static WorkoutSessionExercise fromPlannedExercise({
    required PlannedExercise plannedExercise,
    required ExerciseDefinition definition,
    required String workoutExerciseId,
  }) {
    final sets = [
      if (plannedExercise.sets.isEmpty) WorkoutSet.create(),
      for (final plannedSet in plannedExercise.sets)
        WorkoutSet(
          id: plannedSet.setId,
          weightKg: plannedSet.weightKg ?? 0,
          reps: plannedSet.reps ?? 0,
          durationSeconds: plannedSet.durationSeconds ?? 0,
          distanceMeters: plannedSet.distanceMeters ?? 0,
          drops: [
            for (final plannedDrop in plannedSet.drops)
              WorkoutDrop(
                id: plannedDrop.dropId,
                weightKg: plannedDrop.weightKg ?? 0,
                reps: plannedDrop.reps ?? 0,
                durationSeconds: plannedDrop.durationSeconds ?? 0,
                distanceMeters: plannedDrop.distanceMeters ?? 0,
              ),
          ],
        ),
    ];
    final hasValidMainSet = sets.any(
      (set) => set.isValidFor(definition.trackingType),
    );
    final exercise = fromDefinition(
      definition: definition,
      workoutExerciseId: workoutExerciseId,
      sets: sets,
      supersetId: plannedExercise.supersetId,
    );
    return exercise.copyWith(autoFillEnabled: !hasValidMainSet);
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
      supersetId: storedExercise.supersetId,
      sets: _decodeSets(storedExercise.setsJson),
      autoFillEnabled: storedExercise.autoFillEnabled,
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
          'drops': [
            for (final drop in set.drops)
              {
                'id': drop.id,
                'weightKg': drop.weightKg,
                'reps': drop.reps,
                'durationSeconds': drop.durationSeconds,
                'distanceMeters': drop.distanceMeters,
                'isCompleted': drop.isCompleted,
              },
          ],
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
          drops: _decodeDrops(serializedSet['drops'] as List<Object?>),
          manuallyEditedFields: {
            for (final field in serializedSet['manuallyEditedFields'] as List)
              PlannedSetField.values.byName(field as String),
          },
        ),
    ];
  }

  static List<WorkoutDrop> _decodeDrops(List<Object?> serializedDrops) {
    final dropRecords = serializedDrops.cast<Map<String, Object?>>();
    return [
      for (final drop in dropRecords)
        WorkoutDrop(
          id: drop['id'] as String,
          weightKg: (drop['weightKg'] as num).toDouble(),
          reps: drop['reps'] as int,
          durationSeconds: drop['durationSeconds'] as int,
          distanceMeters: (drop['distanceMeters'] as num).toDouble(),
          isCompleted: drop['isCompleted'] as bool,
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
      supersetId: Value(exercise.supersetId),
      setsJson: Value(encodeSets(exercise.sets)),
      autoFillEnabled: Value(exercise.autoFillEnabled),
    );
  }
}
