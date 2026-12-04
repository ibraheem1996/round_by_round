import 'package:drift/drift.dart';

@DataClassName('SyncMetadataRow')
class SyncMetadata extends Table {
  TextColumn get uid => text()();
  TextColumn get collection => text()();

  /// UTC microseconds since epoch, as returned by Firestore.
  IntColumn get lastPulledAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {uid, collection};
}
