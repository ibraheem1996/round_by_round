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
  static const _storedExerciseFields = {'sets', 'supersetId'};
  static const _remoteExerciseFields = {'exerciseId', ..._storedExerciseFields};
  static const _requiredValueFields = {'weightKg', 'reps', 'durationSeconds'};
  static const _requiredSetFields = {'setId', ..._requiredValueFields};
  static const _setFields = {..._requiredSetFields, 'distanceMeters', 'drops'};
  static const _requiredDropFields = {'dropId', ..._requiredValueFields};
  static const _dropFields = {..._requiredDropFields, 'distanceMeters'};

  bool isValidId(String routineId) {
    return routineId.length == 28 && _idPattern.hasMatch(routineId);
  }

  bool hasValidExercises({
    required List<PlannedExercise> exercises,
    required Map<String, ExerciseTrackingType> trackingTypes,
  }) {
    final exerciseIds = <String>{};
    final setIds = <String>{};
    final dropIds = <String>{};
    for (final exercise in exercises) {
      final exerciseId = exercise.exerciseId;
      if (!_exerciseIdPattern.hasMatch(exerciseId) ||
          !exerciseIds.add(exerciseId)) {
        return false;
      }

      final allowedFields = trackingTypes[exerciseId]?.setFields;

      for (final set in exercise.sets) {
        if (set.setId.trim().isEmpty ||
            !setIds.add(set.setId) ||
            !_hasValidValues(
              readValue: set.valueFor,
              allowedFields: allowedFields,
            )) {
          return false;
        }
        for (final drop in set.drops) {
          if (drop.dropId.trim().isEmpty ||
              !dropIds.add(drop.dropId) ||
              !_hasValidValues(
                readValue: drop.valueFor,
                allowedFields: allowedFields,
              )) {
            return false;
          }
        }
      }
    }
    return countSupersetMembers(exercises).entries
        .every((membership) => membership.key > 0 && membership.value >= 2);
  }

  bool _hasValidValues({
    required num? Function(PlannedSetField) readValue,
    required List<PlannedSetField>? allowedFields,
  }) {
    for (final field in PlannedSetField.values) {
      final value = readValue(field);
      if (value == null) continue;
      if (!value.isFinite ||
          value < 0 ||
          (allowedFields != null && !allowedFields.contains(field))) {
        return false;
      }
    }
    return true;
  }

  String encodeStoredContent(PlannedExercise exercise) {
    final sets = _encodeSets(exercise.sets);
    return jsonEncode({'sets': sets, 'supersetId': ?exercise.supersetId});
  }

  PlannedExercise decodeStoredExercise(StoredRoutineExercise storedExercise) {
    final content = jsonDecode(storedExercise.contentJson);
    if (content is! Map ||
        !content.keys.every(_storedExerciseFields.contains) ||
        !_hasValidSupersetId(content)) {
      throw const FormatException('Invalid stored routine exercise');
    }
    final sets = _decodeSets(content['sets']);
    if (sets == null) {
      throw const FormatException('Invalid stored routine sets');
    }
    return PlannedExercise(
      exerciseId: storedExercise.exerciseId,
      supersetId: content['supersetId'] as int?,
      sets: sets,
    );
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
            'supersetId': ?exercise.supersetId,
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
          !remoteExercise.keys.every(_remoteExerciseFields.contains) ||
          !_hasValidSupersetId(remoteExercise)) {
        return null;
      }
      final exerciseId = remoteExercise['exerciseId'];
      final sets = _decodeSets(remoteExercise['sets']);
      if (exerciseId is! String || sets == null) return null;
      exercises.add(
        PlannedExercise(
          exerciseId: exerciseId,
          supersetId: remoteExercise['supersetId'] as int?,
          sets: sets,
        ),
      );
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

  bool _hasValidSupersetId(Map<Object?, Object?> exercise) {
    if (!exercise.containsKey('supersetId')) return true;
    final supersetId = exercise['supersetId'];
    return supersetId is int && supersetId > 0;
  }

  List<Map<String, Object?>> _encodeSets(List<PlannedSet> sets) {
    return [
      for (final set in sets)
        {
          'setId': set.setId,
          ..._encodeValues(set.valueFor),
          if (set.drops.isNotEmpty)
            'drops': [
              for (final drop in set.drops)
                {'dropId': drop.dropId, ..._encodeValues(drop.valueFor)},
            ],
        },
    ];
  }

  Map<String, num?> _encodeValues(num? Function(PlannedSetField) readValue) {
    return {
      'weightKg': readValue(PlannedSetField.weightKg),
      'reps': readValue(PlannedSetField.reps),
      'durationSeconds': readValue(PlannedSetField.durationSeconds),
      'distanceMeters': ?readValue(PlannedSetField.distanceMeters),
    };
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
      final values = _decodeValues(storedSet);
      final drops = storedSet.containsKey('drops')
          ? _decodeDrops(storedSet['drops'])
          : const <PlannedDrop>[];
      if (setId is! String || values == null || drops == null) return null;

      sets.add(
        PlannedSet(
          setId: setId,
          weightKg: values.weightKg,
          reps: values.reps,
          durationSeconds: values.durationSeconds,
          distanceMeters: values.distanceMeters,
          drops: drops,
        ),
      );
    }
    return sets;
  }

  List<PlannedDrop>? _decodeDrops(Object? content) {
    if (content is! List<Object?>) return null;

    final drops = <PlannedDrop>[];
    for (final storedDrop in content) {
      if (storedDrop is! Map ||
          !_requiredDropFields.every(storedDrop.containsKey) ||
          !storedDrop.keys.every(_dropFields.contains)) {
        return null;
      }

      final dropId = storedDrop['dropId'];
      final values = _decodeValues(storedDrop);
      if (dropId is! String || values == null) return null;

      drops.add(
        PlannedDrop(
          dropId: dropId,
          weightKg: values.weightKg,
          reps: values.reps,
          durationSeconds: values.durationSeconds,
          distanceMeters: values.distanceMeters,
        ),
      );
    }
    return drops;
  }

  ({double? weightKg, int? reps, int? durationSeconds, double? distanceMeters})?
  _decodeValues(Map<Object?, Object?> storedValues) {
    final weightKg = storedValues['weightKg'];
    final reps = storedValues['reps'];
    final durationSeconds = storedValues['durationSeconds'];
    final distanceMeters = storedValues['distanceMeters'];
    if ((weightKg != null && weightKg is! num) ||
        (reps != null && reps is! int) ||
        (durationSeconds != null && durationSeconds is! int) ||
        (distanceMeters != null && distanceMeters is! num)) {
      return null;
    }

    return (
      weightKg: (weightKg as num?)?.toDouble(),
      reps: reps as int?,
      durationSeconds: durationSeconds as int?,
      distanceMeters: (distanceMeters as num?)?.toDouble(),
    );
  }

  DateTime _utcDateFromMicroseconds(int microseconds) =>
      DateTime.fromMicrosecondsSinceEpoch(microseconds, isUtc: true);
}
