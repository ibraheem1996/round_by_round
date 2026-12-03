import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:injectable/injectable.dart';

import 'tables/custom_exercises.dart';

part 'training_database.g.dart';

/// The installation's training database. Every feature scopes data by account.
@lazySingleton
@DriftDatabase(tables: [CustomExercises])
final class TrainingDatabase extends _$TrainingDatabase {
  TrainingDatabase(super.executor);

  @factoryMethod
  TrainingDatabase.open() : this(driftDatabase(name: 'training'));

  @override
  int get schemaVersion => 1;

  @override
  @disposeMethod
  Future<void> close() => super.close();
}
