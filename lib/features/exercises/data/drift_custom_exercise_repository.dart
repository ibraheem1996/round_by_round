import 'dart:math';

import 'package:drift/drift.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';

import '../../../core/storage/tables/custom_exercises.dart';
import '../../../core/storage/training_database.dart';
import '../domain/custom_exercise_repository.dart';
import '../domain/exercise_definition.dart';

/// Stores the user's changes and their pending sync state in the same commit.
@LazySingleton(as: CustomExerciseRepository)
final class DriftCustomExerciseRepository implements CustomExerciseRepository {
  DriftCustomExerciseRepository(this._database, this._auth);

  static final _idPattern = RegExp(r'^custom_[A-Za-z0-9]{20}$');
  static const _idCharacters =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';

  final TrainingDatabase _database;
  final FirebaseAuth _auth;

  @override
  String newId(String uid) {
    _requireActiveUser(uid);
    final random = Random.secure();
    final suffix = List.generate(
      20,
      (_) => _idCharacters[random.nextInt(_idCharacters.length)],
    ).join();
    return 'custom_$suffix';
  }

  @override
  Stream<List<ExerciseDefinition>> watchAll(String uid) async* {
    _requireActiveUser(uid);
    final query = _database.select(_database.customExercises)
      ..where((table) => table.uid.equals(uid) & table.deletedAt.isNull());
    await for (final rows in query.watch()) {
      _requireActiveUser(uid);
      final definitions = rows.map(_definition).toList(growable: false);
      yield definitions;
    }
  }

  @override
  Stream<ExerciseDefinition?> watch(String uid, String exerciseId) async* {
    _requireActiveUser(uid);
    final query = _database.select(_database.customExercises)
      ..where(
        (row) =>
            row.uid.equals(uid) &
            row.exerciseId.equals(exerciseId) &
            row.deletedAt.isNull(),
      );
    await for (final row in query.watchSingleOrNull()) {
      _requireActiveUser(uid);
      yield row == null ? null : _definition(row);
    }
  }

  @override
  Future<void> save(
    String uid,
    ExerciseDefinition exercise, {
    required bool create,
  }) async {
    _requireActiveUser(uid);
    final name = exercise.customName?.trim();
    final createdAt = exercise.createdAt;
    if (exercise.source != ExerciseSource.custom ||
        !_idPattern.hasMatch(exercise.exerciseId) ||
        name == null ||
        name.isEmpty ||
        createdAt == null ||
        !exercise.group.trackingTypes.contains(exercise.trackingType)) {
      throw ArgumentError('Invalid custom exercise');
    }

    await _database.transaction(() async {
      _requireActiveUser(uid);
      final fields = CustomExercisesCompanion(
        name: Value(name),
        exerciseGroup: Value(exercise.group.name),
        trackingType: Value(exercise.trackingType.name),
        equipment: Value(exercise.equipment?.name),
        note: Value(exercise.note),
        syncState: const Value(ExerciseSyncState.pending),
      );
      if (create) {
        await _database
            .into(_database.customExercises)
            .insert(
              fields.copyWith(
                uid: Value(uid),
                exerciseId: Value(exercise.exerciseId),
                createdAt: Value(createdAt.microsecondsSinceEpoch),
                revision: const Value(1),
              ),
            );
        return;
      }
      await _updateActive(uid, exercise.exerciseId, fields);
    });
  }

  @override
  Future<void> remove(String uid, String exerciseId) async {
    _requireActiveUser(uid);
    await _database.transaction(
      () => _updateActive(
        uid,
        exerciseId,
        CustomExercisesCompanion(
          deletedAt: Value(DateTime.now().microsecondsSinceEpoch),
          syncState: const Value(ExerciseSyncState.pending),
        ),
      ),
    );
  }

  Future<void> _updateActive(
    String uid,
    String exerciseId,
    CustomExercisesCompanion fields,
  ) async {
    _requireActiveUser(uid);
    final table = _database.customExercises;
    final query = _database.select(table)
      ..where((row) => row.uid.equals(uid) & row.exerciseId.equals(exerciseId));
    final current = await query.getSingleOrNull();
    _requireActiveUser(uid);
    if (current == null || current.deletedAt != null) {
      throw StateError('Custom exercise is no longer available');
    }
    await (_database.update(table)..where(
          (row) => row.uid.equals(uid) & row.exerciseId.equals(exerciseId),
        ))
        .write(fields.copyWith(revision: Value(current.revision + 1)));
  }

  ExerciseDefinition _definition(CustomExerciseRow row) {
    final group = ExerciseGroup.values.byName(row.exerciseGroup);
    final equipment = row.equipment;
    return ExerciseDefinition(
      exerciseId: row.exerciseId,
      source: ExerciseSource.custom,
      customName: row.name,
      note: row.note,
      createdAt: DateTime.fromMicrosecondsSinceEpoch(
        row.createdAt,
        isUtc: true,
      ),
      aliases: const [],
      activity: group.activity,
      trackingType: ExerciseTrackingType.values.byName(row.trackingType),
      group: group,
      equipment: equipment == null ? null : Equipment.values.byName(equipment),
      sortOrder: 0,
    );
  }

  void _requireActiveUser(String uid) {
    if (_auth.currentUser?.uid != uid) throw StateError('Account changed');
  }
}
