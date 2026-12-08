import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../core/storage/training_database.dart';
import '../domain/routine.dart';

@lazySingleton
final class RoutineMapper {
  static final _idPattern = RegExp(r'^routine_[A-Za-z0-9]{20}$');
  static const _fields = {'name', 'createdAt', 'deletedAt'};

  bool isValidId(String id) => id.length == 28 && _idPattern.hasMatch(id);

  Routine toRoutine(RoutineRow row) =>
      Routine(routineId: row.routineId, name: row.name);

  Map<String, Object?> toSyncData(RoutineRow row) {
    final deletedAt = row.deletedAt;
    return {
      'name': row.name,
      'createdAt': _date(row.createdAt),
      'deletedAt': deletedAt == null ? null : _date(deletedAt),
    };
  }

  RoutinesCompanion? fromRemoteData(
    String uid,
    String id,
    Map<String, Object?> data,
  ) {
    if (!isValidId(id) ||
        data.length != _fields.length ||
        !_fields.every(data.containsKey)) {
      return null;
    }

    final name = data['name'];
    final createdAt = data['createdAt'];
    final deletedAt = data['deletedAt'];
    if (name is! String ||
        name.trim().isEmpty ||
        createdAt is! DateTime ||
        (deletedAt != null && deletedAt is! DateTime)) {
      return null;
    }

    return RoutinesCompanion.insert(
      uid: uid,
      routineId: id,
      name: name,
      createdAt: createdAt.microsecondsSinceEpoch,
      deletedAt: Value((deletedAt as DateTime?)?.microsecondsSinceEpoch),
    );
  }

  DateTime _date(int micros) =>
      DateTime.fromMicrosecondsSinceEpoch(micros, isUtc: true);
}
