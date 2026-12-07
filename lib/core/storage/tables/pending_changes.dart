import 'package:drift/drift.dart';

enum PendingChangeStatus { pending, blocked }

class PendingChanges extends Table {
  TextColumn get uid => text()();
  TextColumn get collection => text()();
  TextColumn get documentId => text()();
  TextColumn get payload => text()();
  TextColumn get revision => text()();
  TextColumn get status => textEnum<PendingChangeStatus>()();

  @override
  Set<Column<Object>> get primaryKey => {uid, collection, documentId};
}
