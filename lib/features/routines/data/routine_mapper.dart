import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../core/storage/training_database.dart';
import '../domain/routine.dart';

@lazySingleton
final class RoutineMapper {
  static final _idPattern = RegExp(r'^routine_[A-Za-z0-9]{20}$');
  static const _fields = {'name', 'createdAt', 'deletedAt'};

  bool isValidId(String routineId) {
    return routineId.length == 28 && _idPattern.hasMatch(routineId);
  }

  Routine toRoutine(StoredRoutine storedRoutine) =>
      Routine(routineId: storedRoutine.routineId, name: storedRoutine.name);

  Map<String, Object?> toSyncPayload(StoredRoutine storedRoutine) {
    final deletedAt = storedRoutine.deletedAt;
    return {
      'name': storedRoutine.name,
      'createdAt': _utcDateFromMicroseconds(storedRoutine.createdAt),
      'deletedAt': deletedAt == null
          ? null
          : _utcDateFromMicroseconds(deletedAt),
    };
  }

  RoutinesCompanion? decodeRemoteRoutine({
    required String uid,
    required String routineId,
    required Map<String, Object?> documentData,
  }) {
    if (!isValidId(routineId) ||
        documentData.length != _fields.length ||
        !_fields.every(documentData.containsKey)) {
      return null;
    }

    final name = documentData['name'];
    final createdAt = documentData['createdAt'];
    final deletedAt = documentData['deletedAt'];
    if (name is! String ||
        name.trim().isEmpty ||
        createdAt is! DateTime ||
        (deletedAt != null && deletedAt is! DateTime)) {
      return null;
    }

    return RoutinesCompanion.insert(
      uid: uid,
      routineId: routineId,
      name: name,
      createdAt: createdAt.microsecondsSinceEpoch,
      deletedAt: Value((deletedAt as DateTime?)?.microsecondsSinceEpoch),
    );
  }

  DateTime _utcDateFromMicroseconds(int microseconds) =>
      DateTime.fromMicrosecondsSinceEpoch(microseconds, isUtc: true);
}
