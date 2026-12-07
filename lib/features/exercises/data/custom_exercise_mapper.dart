import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../core/storage/training_database.dart';
import '../domain/exercise_definition.dart';

@lazySingleton
final class CustomExerciseMapper {
  static final _idPattern = RegExp(r'^custom_[A-Za-z0-9]{20}$');
  static const _fields = {
    'name',
    'group',
    'trackingType',
    'equipment',
    'note',
    'createdAt',
    'deletedAt',
  };

  bool isValidId(String id) => _idPattern.hasMatch(id);

  ExerciseDefinition toDefinition(CustomExerciseRow row) {
    final group = ExerciseGroup.values.byName(row.exerciseGroup);
    final equipment = row.equipment;
    return ExerciseDefinition(
      exerciseId: row.exerciseId,
      source: ExerciseSource.custom,
      customName: row.name,
      note: row.note,
      createdAt: _date(row.createdAt),
      aliases: const [],
      activity: group.activity,
      trackingType: ExerciseTrackingType.values.byName(row.trackingType),
      group: group,
      equipment: equipment == null ? null : Equipment.values.byName(equipment),
      sortOrder: 0,
    );
  }

  Map<String, Object?> toSyncData(CustomExerciseRow row) {
    final deletedAt = row.deletedAt;
    return {
      'name': row.name,
      'group': row.exerciseGroup,
      'trackingType': row.trackingType,
      'equipment': row.equipment,
      'note': row.note,
      'createdAt': _date(row.createdAt),
      'deletedAt': deletedAt == null ? null : _date(deletedAt),
    };
  }

  CustomExercisesCompanion? fromRemoteData(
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
    final note = data['note'];
    final equipment = data['equipment'];
    final createdAt = data['createdAt'];
    final deletedAt = data['deletedAt'];
    final group = ExerciseGroup.values
        .where((value) => value.name == data['group'])
        .firstOrNull;
    final trackingType = group?.trackingTypes
        .where((value) => value.name == data['trackingType'])
        .firstOrNull;

    if (name is! String ||
        name.trim().isEmpty ||
        group == null ||
        trackingType == null ||
        createdAt is! DateTime ||
        (deletedAt != null && deletedAt is! DateTime) ||
        (note != null && note is! String) ||
        (equipment != null &&
            !Equipment.values.any((value) => value.name == equipment))) {
      return null;
    }

    return CustomExercisesCompanion.insert(
      uid: uid,
      exerciseId: id,
      name: name,
      exerciseGroup: group.name,
      trackingType: trackingType.name,
      equipment: Value(equipment as String?),
      note: Value(note as String?),
      createdAt: createdAt.microsecondsSinceEpoch,
      deletedAt: Value((deletedAt as DateTime?)?.microsecondsSinceEpoch),
    );
  }

  DateTime _date(int micros) =>
      DateTime.fromMicrosecondsSinceEpoch(micros, isUtc: true);
}
