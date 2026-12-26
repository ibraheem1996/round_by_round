import 'package:drift/drift.dart';

// Drift resolves the composite foreign key through this import.
// ignore: unused_import
import 'workout_sessions.dart';

@DataClassName('StoredWorkoutSessionExercise')
@TableIndex(
  name: 'workout_session_exercises_by_position',
  columns: {#uid, #workoutId, #position},
)
@TableIndex(
  name: 'workout_session_exercises_by_exercise',
  columns: {#uid, #exerciseId},
)
class WorkoutSessionExercises extends Table {
  TextColumn get uid => text()();
  TextColumn get id => text()();
  TextColumn get workoutId => text()();
  TextColumn get exerciseId => text()();
  IntColumn get position => integer()();
  TextColumn get nameAr => text()();
  TextColumn get nameEn => text()();
  TextColumn get trackingType => text()();
  TextColumn get exerciseGroup => text()();
  TextColumn get primaryMuscle => text().nullable()();
  TextColumn get imageRef => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get setsJson => text()();
  BoolColumn get autoFillEnabled => boolean()();
  TextColumn get performanceNote => text().nullable()();
  IntColumn get supersetId => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {uid, id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (uid, workout_id) REFERENCES workout_sessions (uid, id) ON DELETE CASCADE',
  ];
}
