import 'package:drift/drift.dart';

import '../../../core/storage/training_database.dart';
import '../domain/workout_session.dart';
import '../domain/workout_session_exercise.dart';
import 'workout_session_exercise_mapper.dart';

abstract final class WorkoutMapper {
  static final _workoutIdPattern = RegExp(r'^workout_[A-Za-z0-9]{20}$');

  static Map<String, Object?> toDocument({
    required StoredWorkoutSession storedWorkout,
    required List<WorkoutSessionExercise> exercises,
  }) {
    return {
      'name': storedWorkout.name,
      'status': storedWorkout.status,
      'source': storedWorkout.source,
      'sourceId': storedWorkout.sourceId,
      'bodyWeightKg': storedWorkout.bodyWeightKg,
      'startedAt': DateTime.fromMicrosecondsSinceEpoch(storedWorkout.startedAt),
      'timerStartedAt': DateTime.fromMicrosecondsSinceEpoch(
        storedWorkout.timerStartedAt,
      ),
      'finishedAt': DateTime.fromMicrosecondsSinceEpoch(
        storedWorkout.finishedAt!,
      ),
      'createdAt': DateTime.fromMicrosecondsSinceEpoch(storedWorkout.createdAt),
      'deletedAt': null,
      'exercises': exercises
          .map(WorkoutSessionExerciseMapper.toDocument)
          .toList(),
    };
  }

  static ({
    WorkoutSessionsCompanion workout,
    List<WorkoutSessionExercise> exercises,
  })?
  fromDocument({
    required String uid,
    required String workoutId,
    required Map<String, Object?> document,
  }) {
    if (!_workoutIdPattern.hasMatch(workoutId) ||
        document['status'] != WorkoutStatus.completed.name ||
        document['deletedAt'] != null) {
      return null;
    }

    try {
      final name = document['name'] as String;
      final source = WorkoutSource.values.byName(document['source'] as String);
      final sourceId = document['sourceId'] as String?;
      final bodyWeightKg = (document['bodyWeightKg'] as num).toDouble();
      final startedAt = document['startedAt'] as DateTime;
      final finishedAt = document['finishedAt'] as DateTime;
      final createdAt = document['createdAt'] as DateTime;
      final timerStartedAt = document['timerStartedAt'] as DateTime;

      final hasValidSource = switch (source) {
        WorkoutSource.empty => sourceId == null,
        WorkoutSource.routine => sourceId != null && sourceId.trim().isNotEmpty,
      };
      if (name.trim().isEmpty ||
          !hasValidSource ||
          !bodyWeightKg.isFinite ||
          bodyWeightKg <= 0 ||
          finishedAt.isBefore(startedAt)) {
        return null;
      }

      final exerciseDocuments = document['exercises'] as List<Object?>;
      final exercises = <WorkoutSessionExercise>[];
      final exerciseIds = <String>{};
      for (final exerciseDocument in exerciseDocuments) {
        final exercise = WorkoutSessionExerciseMapper.fromDocument(
          exerciseDocument as Map<String, Object?>,
        );
        if (!exerciseIds.add(exercise.id)) return null;
        exercises.add(exercise);
      }

      final workout = WorkoutSessionsCompanion.insert(
        uid: uid,
        id: workoutId,
        name: name,
        status: WorkoutStatus.completed.name,
        source: source.name,
        sourceId: Value(sourceId),
        bodyWeightKg: bodyWeightKg,
        startedAt: startedAt.microsecondsSinceEpoch,
        timerStartedAt: timerStartedAt.microsecondsSinceEpoch,
        finishedAt: Value(finishedAt.microsecondsSinceEpoch),
        createdAt: createdAt.microsecondsSinceEpoch,
        deletedAt: const Value(null),
      );
      return (workout: workout, exercises: exercises);
    } on TypeError {
      return null;
    } on ArgumentError {
      return null;
    } on FormatException {
      return null;
    }
  }
}
