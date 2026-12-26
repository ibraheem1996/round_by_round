import 'package:drift/drift.dart';

@DataClassName('StoredWorkoutSession')
@TableIndex.sql("""
CREATE UNIQUE INDEX workout_sessions_one_active_per_uid
ON workout_sessions (uid) WHERE status = 'active' AND deleted_at IS NULL
""")
class WorkoutSessions extends Table {
  TextColumn get uid => text()();
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get status => text()();
  TextColumn get source => text()();
  TextColumn get sourceId => text().nullable()();
  RealColumn get bodyWeightKg => real()();
  IntColumn get startedAt => integer()();
  IntColumn get timerStartedAt => integer()();
  IntColumn get finishedAt => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {uid, id};

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('active', 'completed'))",
    "CHECK (status != 'active' OR (finished_at IS NULL AND deleted_at IS NULL))",
  ];
}
