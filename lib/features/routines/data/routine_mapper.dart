import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../core/storage/training_database.dart';
import '../../exercises/domain/exercise_definition.dart';
import '../domain/routine.dart';

@lazySingleton
final class RoutineMapper {
  static final _idPattern = RegExp(r'^routine_[A-Za-z0-9]{20}$');
  static final _exerciseIdPattern = RegExp(
    r'^(builtin:[a-z0-9_]+|custom_[A-Za-z0-9]{20})$',
  );
  static const _routineFields = {'name', 'createdAt', 'deletedAt', 'exercises'};
  static const _exerciseFields = {'exerciseId', 'sets'};
  static const _requiredSetFields = {
    'setId',
    'weightKg',
    'reps',
    'durationSeconds',
  };
  static const _setFields = {..._requiredSetFields, 'distanceMeters'};

  bool isValidId(String routineId) {
    return routineId.length == 28 && _idPattern.hasMatch(routineId);
  }

  bool hasValidExercises({
    required List<PlannedExercise> exercises,
    required Map<String, ExerciseTrackingType> trackingTypes,
  }) {
    final exerciseIds = <String>{};
    final setIds = <String>{};
    for (final exercise in exercises) {
      final exerciseId = exercise.exerciseId;
      if (!_exerciseIdPattern.hasMatch(exerciseId) ||
          !exerciseIds.add(exerciseId)) {
        return false;
      }

      final allowedFields = trackingTypes[exerciseId]?.setFields;

      for (final set in exercise.sets) {
        if (set.setId.trim().isEmpty || !setIds.add(set.setId)) return false;
        for (final field in PlannedSetField.values) {
          final value = set.valueFor(field);
          if (value == null) continue;
          if (!value.isFinite ||
              value < 0 ||
              (allowedFields != null && !allowedFields.contains(field))) {
            return false;
          }
        }
      }
    }
    return true;
  }

  String encodeStoredContent(PlannedExercise exercise) {
    final sets = _encodeSets(exercise.sets);
    return jsonEncode({'sets': sets});
  }

  PlannedExercise decodeStoredExercise(StoredRoutineExercise storedExercise) {
    final content = jsonDecode(storedExercise.contentJson);
    if (content is! Map ||
        content.length != 1 ||
        !content.containsKey('sets')) {
      throw const FormatException('Invalid stored routine exercise');
    }
    final sets = _decodeSets(content['sets']);
    if (sets == null) {
      throw const FormatException('Invalid stored routine sets');
    }
    return PlannedExercise(exerciseId: storedExercise.exerciseId, sets: sets);
  }

  Map<String, Object?> toSyncPayload({
    required StoredRoutine routine,
    required List<PlannedExercise> exercises,
  }) {
    final deletedAt = routine.deletedAt;
    return {
      'name': routine.name,
      'createdAt': _utcDateFromMicroseconds(routine.createdAt),
      'deletedAt': deletedAt == null
          ? null
          : _utcDateFromMicroseconds(deletedAt),
      'exercises': [
        for (final exercise in exercises)
          {
            'exerciseId': exercise.exerciseId,
            'sets': _encodeSets(exercise.sets),
          },
      ],
    };
  }

  Future<({RoutinesCompanion routine, List<PlannedExercise> exercises})?>
  decodeRemoteRoutine({
    required String uid,
    required String routineId,
    required Map<String, Object?> documentData,
    required Future<Map<String, ExerciseTrackingType>> Function(
      List<PlannedExercise> exercises,
    )
    readTrackingTypes,
  }) async {
    if (!isValidId(routineId) ||
        documentData.length != _routineFields.length ||
        !_routineFields.every(documentData.containsKey)) {
      return null;
    }

    final name = documentData['name'];
    final createdAt = documentData['createdAt'];
    final deletedAt = documentData['deletedAt'];
    final remoteExercises = documentData['exercises'];
    if (name is! String ||
        name.trim().isEmpty ||
        createdAt is! DateTime ||
        (deletedAt != null && deletedAt is! DateTime) ||
        remoteExercises is! List<Object?> ||
        (deletedAt != null && remoteExercises.isNotEmpty)) {
      return null;
    }

    final exercises = <PlannedExercise>[];
    for (final remoteExercise in remoteExercises) {
      if (remoteExercise is! Map ||
          remoteExercise.length != _exerciseFields.length ||
          !_exerciseFields.every(remoteExercise.containsKey)) {
        return null;
      }
      final exerciseId = remoteExercise['exerciseId'];
      final sets = _decodeSets(remoteExercise['sets']);
      if (exerciseId is! String || sets == null) return null;
      exercises.add(PlannedExercise(exerciseId: exerciseId, sets: sets));
    }

    final trackingTypes = await readTrackingTypes(exercises);
    if (!hasValidExercises(
      exercises: exercises,
      trackingTypes: trackingTypes,
    )) {
      return null;
    }

    final routine = RoutinesCompanion.insert(
      uid: uid,
      routineId: routineId,
      name: name,
      createdAt: createdAt.microsecondsSinceEpoch,
      deletedAt: Value((deletedAt as DateTime?)?.microsecondsSinceEpoch),
    );
    return (routine: routine, exercises: exercises);
  }

  List<Map<String, Object?>> _encodeSets(List<PlannedSet> sets) {
    return [
      for (final set in sets)
        {
          'setId': set.setId,
          'weightKg': set.weightKg,
          'reps': set.reps,
          'durationSeconds': set.durationSeconds,
          'distanceMeters': ?set.distanceMeters,
        },
    ];
  }

  List<PlannedSet>? _decodeSets(Object? content) {
    if (content is! List<Object?>) return null;

    final sets = <PlannedSet>[];
    for (final storedSet in content) {
      if (storedSet is! Map ||
          !_requiredSetFields.every(storedSet.containsKey) ||
          !storedSet.keys.every(_setFields.contains)) {
        return null;
      }
      final setId = storedSet['setId'];
      final weightKg = storedSet['weightKg'];
      final reps = storedSet['reps'];
      final durationSeconds = storedSet['durationSeconds'];
      final distanceMeters = storedSet['distanceMeters'];
      if (setId is! String ||
          (weightKg != null && weightKg is! num) ||
          (reps != null && reps is! int) ||
          (durationSeconds != null && durationSeconds is! int) ||
          (distanceMeters != null && distanceMeters is! num)) {
        return null;
      }
      sets.add(
        PlannedSet(
          setId: setId,
          weightKg: (weightKg as num?)?.toDouble(),
          reps: reps as int?,
          durationSeconds: durationSeconds as int?,
          distanceMeters: (distanceMeters as num?)?.toDouble(),
        ),
      );
    }
    return sets;
  }

  DateTime _utcDateFromMicroseconds(int microseconds) =>
      DateTime.fromMicrosecondsSinceEpoch(microseconds, isUtc: true);
}
