import 'package:round_by_round/features/routines/domain/routine.dart';
import 'package:round_by_round/features/exercises/data/asset_exercise_catalog_repository.dart';
import 'package:round_by_round/features/exercises/domain/exercise_catalog_repository.dart';
import 'package:round_by_round/features/workouts/data/workout_session_exercise_mapper.dart';
import 'package:round_by_round/features/workouts/domain/workout_repository.dart';
import 'package:round_by_round/features/workouts/domain/workout_session.dart';
import 'package:round_by_round/features/workouts/domain/workout_session_exercise.dart';
import 'package:round_by_round/features/workouts/domain/workout_set.dart';

class TestWorkoutRepository implements WorkoutRepository {
  TestWorkoutRepository({ExerciseCatalogRepository? catalog})
    : _catalog = catalog ?? AssetExerciseCatalogRepository();

  final ExerciseCatalogRepository _catalog;
  final sessions = <String, WorkoutSession>{};
  int reads = 0;
  int startCalls = 0;
  int renameCalls = 0;
  bool failRename = false;
  bool failFinish = false;
  WorkoutSession? completedWorkout;
  RoutineDraft? savedRoutineDraft;
  Routine? sourceRoutine;
  SourceRoutineUpdate? savedSourceUpdate;
  Set<String> excludedExerciseIds = const {};
  bool failExerciseWrite = false;
  int reorderCalls = 0;
  int supersetWrites = 0;
  int noteCalls = 0;
  int _nextWorkoutExerciseId = 0;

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
    required double bodyWeightKg,
    Routine? routine,
  }) async {
    startCalls++;
    final existing = sessions[uid];
    if (existing != null) return (session: existing, created: false);
    final exercises = <WorkoutSessionExercise>[];
    if (routine != null && routine.exercises.isNotEmpty) {
      final catalog = await _catalog.loadAll();
      final definitions = {
        for (final exercise in catalog) exercise.exerciseId: exercise,
      };
      for (final plannedExercise in routine.exercises) {
        final definition = definitions[plannedExercise.exerciseId];
        if (definition == null) throw const WorkoutRoutineExerciseUnavailable();
        exercises.add(
          WorkoutSessionExerciseMapper.fromPlannedExercise(
            plannedExercise: plannedExercise,
            definition: definition,
            workoutExerciseId: 'occurrence_${_nextWorkoutExerciseId++}',
          ),
        );
      }
    }
    final session = WorkoutSession(
      id: 'workout_test',
      name: name,
      startedAt: startedAt,
      bodyWeightKg: bodyWeightKg,
      timerStartedAt: startedAt,
      status: WorkoutStatus.active,
      source: routine == null ? WorkoutSource.empty : WorkoutSource.routine,
      sourceId: routine?.routineId,
      exercises: exercises,
    );
    sessions[uid] = session;
    sourceRoutine = routine;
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
          workoutExerciseId: 'occurrence_${_nextWorkoutExerciseId++}',
          sets: [WorkoutSet.create()],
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
    required String workoutExerciseId,
    String? remainingSupersetMemberId,
  }) async {
    if (failExerciseWrite) throw StateError('Exercise write failed');
    final session = sessions[uid]!;
    sessions[uid] = session.copyWith(
      exercises: [
        for (final exercise in session.exercises)
          if (exercise.id != workoutExerciseId)
            exercise.id == remainingSupersetMemberId
                ? exercise.copyWith(supersetId: null)
                : exercise,
      ],
    );
  }

  @override
  Future<WorkoutSessionExercise> replaceExercise({
    required String uid,
    required String workoutId,
    required String workoutExerciseId,
    required String exerciseId,
    required int? supersetId,
  }) async {
    if (failExerciseWrite) throw StateError('Exercise write failed');
    final catalog = await _catalog.loadAll();
    final definition = catalog.firstWhere(
      (exercise) => exercise.exerciseId == exerciseId,
    );
    final replacement = WorkoutSessionExerciseMapper.fromDefinition(
      definition: definition,
      workoutExerciseId: workoutExerciseId,
      sets: [WorkoutSet.create()],
      supersetId: supersetId,
    );
    final session = sessions[uid]!;
    sessions[uid] = session.copyWith(
      exercises: [
        for (final exercise in session.exercises)
          if (exercise.id == workoutExerciseId) replacement else exercise,
      ],
    );
    return replacement;
  }

  @override
  Future<String?> updatePerformanceNote({
    required String uid,
    required String workoutId,
    required String workoutExerciseId,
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
          if (exercise.id == workoutExerciseId)
            exercise.copyWith(performanceNote: savedNote)
          else
            exercise,
      ],
    );
    return savedNote;
  }

  int setWrites = 0;

  @override
  Future<void> updateSets({
    required String uid,
    required String workoutId,
    required String workoutExerciseId,
    required List<WorkoutSet> sets,
    required bool autoFillEnabled,
  }) async {
    setWrites++;
    if (failExerciseWrite) throw StateError('Exercise write failed');
    final session = sessions[uid]!;
    if (session.id != workoutId ||
        !session.exercises.any(
          (exercise) => exercise.id == workoutExerciseId,
        )) {
      throw StateError('Workout exercise changed');
    }
    sessions[uid] = session.copyWith(
      exercises: [
        for (final exercise in session.exercises)
          if (exercise.id == workoutExerciseId)
            exercise.copyWith(sets: sets, autoFillEnabled: autoFillEnabled)
          else
            exercise,
      ],
    );
  }

  @override
  Future<void> updateSupersetMemberships({
    required String uid,
    required String workoutId,
    required Map<String, int?> memberships,
  }) async {
    supersetWrites++;
    if (failExerciseWrite) throw StateError('Exercise write failed');
    final session = sessions[uid]!;
    sessions[uid] = session.withSupersetMemberships(memberships: memberships);
  }

  @override
  Future<void> reorderExercises({
    required String uid,
    required String workoutId,
    required List<String> workoutExerciseIds,
  }) async {
    reorderCalls++;
    if (failExerciseWrite) throw StateError('Exercise write failed');
    final session = sessions[uid]!;
    final exercises = {
      for (final exercise in session.exercises) exercise.id: exercise,
    };
    sessions[uid] = session.copyWith(
      exercises: [for (final id in workoutExerciseIds) exercises[id]!],
    );
  }

  @override
  Future<SourceRoutineForFinish?> findSourceRoutine({
    required String uid,
    required WorkoutSession workout,
  }) async {
    final routine = sourceRoutine;
    if (routine == null) return null;
    return (routine: routine, deletedExerciseIds: excludedExerciseIds);
  }

  @override
  Future<Set<String>> finish({
    required String uid,
    required WorkoutSession completedWorkout,
    required List<WorkoutSessionExercise> changedExercises,
    RoutineDraft? newRoutine,
    SourceRoutineUpdate? sourceUpdate,
  }) async {
    if (failFinish) throw StateError('Finish failed');
    sessions.remove(uid);
    this.completedWorkout = completedWorkout;
    savedRoutineDraft = newRoutine;
    savedSourceUpdate = sourceUpdate;
    return newRoutine == null ? const {} : excludedExerciseIds;
  }

  @override
  Future<void> discard({required String uid, required String workoutId}) async {
    sessions.remove(uid);
  }
}
