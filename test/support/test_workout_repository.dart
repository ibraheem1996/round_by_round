import 'package:round_by_round/features/workouts/domain/workout_repository.dart';
import 'package:round_by_round/features/workouts/domain/workout_session.dart';
import 'package:round_by_round/features/workouts/domain/workout_session_exercise.dart';
import 'package:round_by_round/features/workouts/data/workout_session_exercise_mapper.dart';
import 'package:round_by_round/features/exercises/data/asset_exercise_catalog_repository.dart';
import 'package:round_by_round/features/exercises/domain/exercise_catalog_repository.dart';

class TestWorkoutRepository implements WorkoutRepository {
  TestWorkoutRepository({ExerciseCatalogRepository? catalog})
    : _catalog = catalog ?? AssetExerciseCatalogRepository();

  final ExerciseCatalogRepository _catalog;
  final sessions = <String, WorkoutSession>{};
  int reads = 0;
  int renameCalls = 0;
  bool failRename = false;
  bool failExerciseWrite = false;
  int reorderCalls = 0;
  int noteCalls = 0;
  int _nextOccurrenceId = 0;

  @override
  Future<WorkoutSession?> findActive(String uid) async {
    reads++;
    return sessions[uid];
  }

  @override
  Future<({WorkoutSession session, bool created})> start({
    required String uid,
    required String name,
    required DateTime startedAt,
  }) async {
    final existing = sessions[uid];
    if (existing != null) return (session: existing, created: false);
    final session = WorkoutSession(
      id: 'workout_test',
      name: name,
      startedAt: startedAt,
      timerStartedAt: startedAt,
      status: WorkoutStatus.active,
    );
    sessions[uid] = session;
    return (session: session, created: true);
  }

  @override
  Future<String> rename({
    required String uid,
    required String workoutId,
    required String name,
  }) async {
    renameCalls++;
    if (failRename) throw StateError('Rename failed');
    final session = sessions[uid]!.copyWith(name: name);
    sessions[uid] = session;
    return session.name;
  }

  @override
  Future<DateTime> updateTimer({
    required String uid,
    required String workoutId,
    required DateTime timerStartedAt,
  }) async {
    final session = sessions[uid]!.copyWith(timerStartedAt: timerStartedAt);
    sessions[uid] = session;
    return session.timerStartedAt;
  }

  @override
  Future<List<WorkoutSessionExercise>> addExercises({
    required String uid,
    required String workoutId,
    required List<String> exerciseIds,
  }) async {
    if (failExerciseWrite) throw StateError('Exercise write failed');
    final catalog = await _catalog.loadAll();
    final added = [
      for (final exerciseId in exerciseIds)
        WorkoutSessionExerciseMapper.fromDefinition(
          definition: catalog.firstWhere(
            (exercise) => exercise.exerciseId == exerciseId,
          ),
          occurrenceId: 'occurrence_${_nextOccurrenceId++}',
        ),
    ];
    final session = sessions[uid]!;
    sessions[uid] = session.copyWith(
      exercises: [...session.exercises, ...added],
    );
    return added;
  }

  @override
  Future<void> removeExercise({
    required String uid,
    required String workoutId,
    required String occurrenceId,
  }) async {
    if (failExerciseWrite) throw StateError('Exercise write failed');
    final session = sessions[uid]!;
    sessions[uid] = session.copyWith(
      exercises: session.exercises
          .where((exercise) => exercise.id != occurrenceId)
          .toList(),
    );
  }

  @override
  Future<WorkoutSessionExercise> replaceExercise({
    required String uid,
    required String workoutId,
    required String occurrenceId,
    required String exerciseId,
  }) async {
    if (failExerciseWrite) throw StateError('Exercise write failed');
    final catalog = await _catalog.loadAll();
    final definition = catalog.firstWhere(
      (exercise) => exercise.exerciseId == exerciseId,
    );
    final replacement = WorkoutSessionExerciseMapper.fromDefinition(
      definition: definition,
      occurrenceId: occurrenceId,
    );
    final session = sessions[uid]!;
    sessions[uid] = session.copyWith(
      exercises: [
        for (final exercise in session.exercises)
          if (exercise.id == occurrenceId) replacement else exercise,
      ],
    );
    return replacement;
  }

  @override
  Future<String?> updatePerformanceNote({
    required String uid,
    required String workoutId,
    required String occurrenceId,
    required String? note,
  }) async {
    noteCalls++;
    if (failExerciseWrite) throw StateError('Exercise write failed');
    final session = sessions[uid]!;
    final trimmed = note?.trim();
    final savedNote = trimmed == '' ? null : trimmed;
    sessions[uid] = session.copyWith(
      exercises: [
        for (final exercise in session.exercises)
          if (exercise.id == occurrenceId)
            exercise.copyWith(performanceNote: savedNote)
          else
            exercise,
      ],
    );
    return savedNote;
  }

  @override
  Future<void> reorderExercises({
    required String uid,
    required String workoutId,
    required List<String> occurrenceIds,
  }) async {
    reorderCalls++;
    if (failExerciseWrite) throw StateError('Exercise write failed');
    final session = sessions[uid]!;
    final exercises = {
      for (final exercise in session.exercises) exercise.id: exercise,
    };
    sessions[uid] = session.copyWith(
      exercises: [for (final id in occurrenceIds) exercises[id]!],
    );
  }

  @override
  Future<void> discard({required String uid, required String workoutId}) async {
    sessions.remove(uid);
  }
}
