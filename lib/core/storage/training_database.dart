import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

import 'tables/custom_exercises.dart';
import 'tables/pending_changes.dart';
import 'tables/routine_exercises.dart';
import 'tables/routines.dart';
import 'tables/sync_metadata.dart';
import 'tables/workout_session_exercises.dart';
import 'tables/workout_sessions.dart';

part 'training_database.g.dart';

/// The installation's training database. Every feature scopes data by account.
@lazySingleton
@DriftDatabase(
  tables: [
    CustomExercises,
    PendingChanges,
    SyncMetadata,
    Routines,
    RoutineExercises,
    WorkoutSessions,
    WorkoutSessionExercises,
  ],
)
final class TrainingDatabase extends _$TrainingDatabase {
  TrainingDatabase(super.executor);

  @factoryMethod
  TrainingDatabase.open() : this(driftDatabase(name: 'training'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  @override
  @disposeMethod
  Future<void> close() => super.close();
}

Future<void> resetDatabase() async {
  if (!kDebugMode) return;

  final directory = await getApplicationDocumentsDirectory();
  final path = '${directory.path}/training.sqlite';

  for (final suffix in ['', '-wal', '-shm', '-journal']) {
    final file = File('$path$suffix');

    if (await file.exists()) {
      await file.delete();
    }
  }
}
