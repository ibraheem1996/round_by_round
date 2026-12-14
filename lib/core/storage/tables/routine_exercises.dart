import 'package:drift/drift.dart';

// Drift resolves the table named by the composite foreign key through this import.
// ignore: unused_import
import 'routines.dart';

@DataClassName('StoredRoutineExercise')
@TableIndex(name: 'routine_exercises_by_exercise', columns: {#uid, #exerciseId})
class RoutineExercises extends Table {
  TextColumn get uid => text()();
  TextColumn get routineId => text()();
  TextColumn get exerciseId => text()();
  TextColumn get contentJson => text()();
  IntColumn get position => integer()();

  @override
  Set<Column<Object>> get primaryKey => {uid, routineId, exerciseId};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (uid, routine_id) REFERENCES routines (uid, routine_id)',
  ];
}
