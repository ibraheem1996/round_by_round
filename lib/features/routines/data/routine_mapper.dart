import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../core/storage/training_database.dart';

@lazySingleton
final class RoutineMapper {
  static final _idPattern = RegExp(r'^routine_[A-Za-z0-9]{20}$');
  static final _exerciseIdPattern = RegExp(
    r'^(builtin:[a-z0-9_]+|custom_[A-Za-z0-9]{20})$',
  );
  static const _requiredFields = {'name', 'createdAt', 'deletedAt'};
  static const _allowedFields = {..._requiredFields, 'exerciseIds'};

  bool isValidId(String routineId) {
    return routineId.length == 28 && _idPattern.hasMatch(routineId);
  }

  bool hasValidExerciseIds(List<Object?> exerciseIds) {
    return exerciseIds.toSet().length == exerciseIds.length &&
        exerciseIds.every(
          (exerciseId) =>
              exerciseId is String && _exerciseIdPattern.hasMatch(exerciseId),
        );
  }

  Map<String, Object?> toSyncPayload({
    required StoredRoutine routine,
    required List<String> exerciseIds,
  }) {
    final deletedAt = routine.deletedAt;
    return {
      'name': routine.name,
      'createdAt': _utcDateFromMicroseconds(routine.createdAt),
      'deletedAt': deletedAt == null
          ? null
          : _utcDateFromMicroseconds(deletedAt),
      'exerciseIds': exerciseIds,
    };
  }

  ({RoutinesCompanion routine, List<String> exerciseIds})? decodeRemoteRoutine({
    required String uid,
    required String routineId,
    required Map<String, Object?> documentData,
  }) {
    if (!isValidId(routineId) ||
        !_requiredFields.every(documentData.containsKey) ||
        !documentData.keys.every(_allowedFields.contains)) {
      return null;
    }

    final name = documentData['name'];
    final createdAt = documentData['createdAt'];
    final deletedAt = documentData['deletedAt'];
    final exerciseIds = documentData.containsKey('exerciseIds')
        ? documentData['exerciseIds']
        : const <String>[];
    if (name is! String ||
        name.trim().isEmpty ||
        createdAt is! DateTime ||
        (deletedAt != null && deletedAt is! DateTime) ||
        exerciseIds is! List<Object?> ||
        !hasValidExerciseIds(exerciseIds) ||
        (deletedAt != null && exerciseIds.isNotEmpty)) {
      return null;
    }

    final routine = RoutinesCompanion.insert(
      uid: uid,
      routineId: routineId,
      name: name,
      createdAt: createdAt.microsecondsSinceEpoch,
      deletedAt: Value((deletedAt as DateTime?)?.microsecondsSinceEpoch),
    );
    return (
      routine: routine,
      exerciseIds: List<String>.of(exerciseIds.cast<String>()),
    );
  }

  DateTime _utcDateFromMicroseconds(int microseconds) =>
      DateTime.fromMicrosecondsSinceEpoch(microseconds, isUtc: true);
}
