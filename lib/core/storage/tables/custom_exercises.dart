import 'package:drift/drift.dart';

/// Tracks whether the current local revision has reached Firestore.
enum ExerciseSyncState { pending, synced, blocked }

@DataClassName('CustomExerciseRow')
class CustomExercises extends Table {
  TextColumn get uid => text()();
  TextColumn get exerciseId => text()();
  TextColumn get name => text()();
  TextColumn get exerciseGroup => text()();
  TextColumn get trackingType => text()();
  TextColumn get equipment => text().nullable()();
  TextColumn get note => text().nullable()();

  // Store epoch microseconds to preserve the timestamps already in Firestore.
  IntColumn get createdAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  IntColumn get revision => integer()();
  TextColumn get syncState => textEnum<ExerciseSyncState>()();

  @override
  Set<Column<Object>> get primaryKey => {uid, exerciseId};
}
