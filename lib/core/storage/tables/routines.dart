import 'package:drift/drift.dart';

@DataClassName('StoredRoutine')
class Routines extends Table {
  TextColumn get uid => text()();
  TextColumn get routineId => text()();
  TextColumn get name => text()();

  // Epoch microseconds preserve the precision used by the sync layer.
  IntColumn get createdAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {uid, routineId};
}
