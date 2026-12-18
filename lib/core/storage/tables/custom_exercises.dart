import 'package:drift/drift.dart';

@DataClassName('StoredCustomExercise')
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

  @override
  Set<Column<Object>> get primaryKey => {uid, exerciseId};
}
