import 'dart:math';

import 'package:injectable/injectable.dart';

import '../../../core/storage/training_database.dart';
import '../../authentication/auth_gateway.dart';
import '../../exercises/exercise_definition_reader.dart';
import '../../routines/domain/routine.dart';
import '../../routines/domain/routine_repository.dart';
import '../domain/source_routine_update.dart';
import '../domain/workout_repository.dart';
import '../domain/workout_session.dart';
import '../domain/workout_session_exercise.dart';
import '../domain/workout_set.dart';
import 'workout_local_data_source.dart';
import 'workout_session_exercise_mapper.dart';

@LazySingleton(as: WorkoutRepository)
class DriftWorkoutRepository implements WorkoutRepository {
  DriftWorkoutRepository({
    required this._local,
    required this._auth,
    required this._definitions,
    required this._database,
    required this._routines,
  });

  final WorkoutLocalDataSource _local;
  final AuthGateway _auth;
  final ExerciseDefinitionReader _definitions;
  final TrainingDatabase _database;
  final RoutineRepository _routines;

  static const _idCharacters =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';

  @override
  Future<WorkoutSession?> findActive(String uid) async {
    _requireActiveUser(uid);
    final session = await _local.findActive(uid);
    _requireActiveUser(uid);
    return session;
  }

  @override
  Future<({WorkoutSession session, bool created})> start({
    required String uid,
    required String name,
    required DateTime startedAt,
    required double bodyWeightKg,
    Routine? routine,
  }) async {
    _requireActiveUser(uid);
    final trimmedName = _requireName(name);
    final exercises = <WorkoutSessionExercise>[];
    if (routine != null && routine.exercises.isNotEmpty) {
      final definitions = await _definitions.watchById(uid: uid).first;
      for (final plannedExercise in routine.exercises) {
        final definition = definitions[plannedExercise.exerciseId];
        if (definition == null) throw const WorkoutRoutineExerciseUnavailable();
        exercises.add(
          WorkoutSessionExerciseMapper.fromPlannedExercise(
            plannedExercise: plannedExercise,
            definition: definition,
            workoutExerciseId: _newId('workout_exercise'),
          ),
        );
      }
    }

    final session = WorkoutSession(
      id: _newId('workout'),
      name: trimmedName,
      status: WorkoutStatus.active,
      source: routine == null ? WorkoutSource.empty : WorkoutSource.routine,
      sourceId: routine?.routineId,
      startedAt: startedAt,
      bodyWeightKg: bodyWeightKg,
      timerStartedAt: startedAt,
      exercises: exercises,
    );
    return _local.start(
      uid: uid,
      session: session,
      requireActiveUser: () => _requireActiveUser(uid),
    );
  }

  @override
  Future<String> rename({
    required String uid,
    required String workoutId,
    required String name,
  }) {
    _requireActiveUser(uid);
    final trimmedName = _requireName(name);
    return _local.rename(
      uid: uid,
      workoutId: workoutId,
      name: trimmedName,
      requireActiveUser: () => _requireActiveUser(uid),
    );
  }

  @override
  Future<DateTime> updateTimer({
    required String uid,
    required String workoutId,
    required DateTime timerStartedAt,
  }) {
    _requireActiveUser(uid);

    return _local.updateTimer(
      uid: uid,
      workoutId: workoutId,
      timerStartedAt: timerStartedAt,
      requireActiveUser: () => _requireActiveUser(uid),
    );
  }

  @override
  Future<SourceRoutineForFinish?> findSourceRoutine({
    required String uid,
    required WorkoutSession workout,
  }) async {
    final sourceId = workout.sourceId;
    if (workout.source != WorkoutSource.routine || sourceId == null) {
      return null;
    }

    final routine = await _routines.get(uid, sourceId);
    if (routine == null) return null;

    final deletedExerciseIds = await _routines.findDeletedExerciseIds(
      uid: uid,
      exerciseIds: {
        for (final exercise in routine.exercises) exercise.exerciseId,
        for (final exercise in workout.exercises) exercise.exerciseId,
      },
    );
    return (routine: routine, deletedExerciseIds: deletedExerciseIds);
  }

  @override
  Future<Set<String>> finish({
    required String uid,
    required WorkoutSession completedWorkout,
    required List<WorkoutSessionExercise> changedExercises,
    RoutineDraft? newRoutine,
    SourceRoutineUpdate? sourceUpdate,
  }) {
    _requireActiveUser(uid);
    if (sourceUpdate != null &&
        (newRoutine != null ||
            sourceUpdate.preparedWorkout.id != completedWorkout.id ||
            sourceUpdate.preparedWorkout.sourceId !=
                completedWorkout.sourceId ||
            completedWorkout.source != WorkoutSource.routine)) {
      throw ArgumentError('Invalid source routine update');
    }

    Future<Set<String>> saveWorkoutAndOptionalRoutine() async {
      final source = sourceUpdate == null
          ? null
          : await findSourceRoutine(
              uid: uid,
              workout: sourceUpdate.preparedWorkout,
            );

      // Completing the workout releases the routine lock in this transaction.
      await _local.finish(
        uid: uid,
        completedWorkout: completedWorkout,
        changedExercises: changedExercises,
        requireActiveUser: () => _requireActiveUser(uid),
      );

      if (newRoutine != null) {
        final excludedExerciseIds = await _routines.create(
          uid: uid,
          name: newRoutine.name,
          exercises: newRoutine.exercises,
        );
        _requireActiveUser(uid);
        return excludedExerciseIds;
      }

      if (source == null || sourceUpdate == null) return const {};

      final updatedRoutine = applyWorkoutToSourceRoutine(
        sourceRoutine: source.routine,
        preparedWorkout: sourceUpdate.preparedWorkout,
        updateValues: sourceUpdate.updateValues,
        updatePlan: sourceUpdate.updatePlan,
        deletedExerciseIds: source.deletedExerciseIds,
      );
      if (updatedRoutine != source.routine) {
        await _routines.update(
          uid: uid,
          routineId: updatedRoutine.routineId,
          name: updatedRoutine.name,
          exercises: updatedRoutine.exercises,
        );
      }
      _requireActiveUser(uid);
      return {
        for (final exercise in sourceUpdate.preparedWorkout.exercises)
          if (sourceUpdate.updatePlan &&
              source.deletedExerciseIds.contains(exercise.exerciseId))
            exercise.exerciseId,
        for (final exercise in source.routine.exercises)
          if (source.deletedExerciseIds.contains(exercise.exerciseId))
            exercise.exerciseId,
      };
    }

    if (newRoutine == null && sourceUpdate == null) {
      return saveWorkoutAndOptionalRoutine();
    }
    return _database.transaction(saveWorkoutAndOptionalRoutine);
  }

  @override
  Future<void> discard({required String uid, required String workoutId}) {
    _requireActiveUser(uid);
    return _local.discard(
      uid: uid,
      workoutId: workoutId,
      requireActiveUser: () => _requireActiveUser(uid),
    );
  }

  @override
  Future<List<WorkoutSessionExercise>> addExercises({
    required String uid,
    required String workoutId,
    required List<String> exerciseIds,
  }) async {
    _requireActiveUser(uid);
    final definitions = await _definitions.watchById(uid: uid).first;
    final exercises = <WorkoutSessionExercise>[];
    for (final exerciseId in exerciseIds) {
      final definition = definitions[exerciseId];
      if (definition == null) throw StateError('Exercise unavailable');
      exercises.add(
        WorkoutSessionExerciseMapper.fromDefinition(
          definition: definition,
          workoutExerciseId: _newId('workout_exercise'),
          sets: [WorkoutSet.create()],
        ),
      );
    }
    await _local.addExercises(
      uid: uid,
      workoutId: workoutId,
      exercises: exercises,
      requireActiveUser: () => _requireActiveUser(uid),
    );
    return exercises;
  }

  @override
  Future<void> removeExercise({
    required String uid,
    required String workoutId,
    required String workoutExerciseId,
    String? remainingSupersetMemberId,
  }) {
    return _local.removeExercise(
      uid: uid,
      workoutId: workoutId,
      workoutExerciseId: workoutExerciseId,
      remainingSupersetMemberId: remainingSupersetMemberId,
      requireActiveUser: () => _requireActiveUser(uid),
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
    _requireActiveUser(uid);
    final definitions = await _definitions.watchById(uid: uid).first;
    final definition = definitions[exerciseId];
    if (definition == null) throw StateError('Exercise unavailable');
    final replacement = WorkoutSessionExerciseMapper.fromDefinition(
      definition: definition,
      workoutExerciseId: workoutExerciseId,
      sets: [WorkoutSet.create()],
      supersetId: supersetId,
    );
    await _local.replaceExercise(
      uid: uid,
      workoutId: workoutId,
      exercise: replacement,
      requireActiveUser: () => _requireActiveUser(uid),
    );
    return replacement;
  }

  @override
  Future<String?> updatePerformanceNote({
    required String uid,
    required String workoutId,
    required String workoutExerciseId,
    required String? note,
  }) {
    final trimmedNote = note?.trim();
    return _local.updatePerformanceNote(
      uid: uid,
      workoutId: workoutId,
      workoutExerciseId: workoutExerciseId,
      note: trimmedNote == '' ? null : trimmedNote,
      requireActiveUser: () => _requireActiveUser(uid),
    );
  }

  @override
  Future<void> updateSets({
    required String uid,
    required String workoutId,
    required String workoutExerciseId,
    required List<WorkoutSet> sets,
    required bool autoFillEnabled,
  }) {
    return _local.updateSets(
      uid: uid,
      workoutId: workoutId,
      workoutExerciseId: workoutExerciseId,
      sets: sets,
      autoFillEnabled: autoFillEnabled,
      requireActiveUser: () => _requireActiveUser(uid),
    );
  }

  @override
  Future<void> updateSupersetMemberships({
    required String uid,
    required String workoutId,
    required Map<String, int?> memberships,
  }) {
    return _local.updateSupersetMemberships(
      uid: uid,
      workoutId: workoutId,
      memberships: memberships,
      requireActiveUser: () => _requireActiveUser(uid),
    );
  }

  @override
  Future<void> reorderExercises({
    required String uid,
    required String workoutId,
    required List<String> workoutExerciseIds,
  }) {
    return _local.reorderExercises(
      uid: uid,
      workoutId: workoutId,
      workoutExerciseIds: workoutExerciseIds,
      requireActiveUser: () => _requireActiveUser(uid),
    );
  }

  String _newId(String prefix) {
    final random = Random.secure();
    final suffix = List.generate(
      20,
      (_) => _idCharacters[random.nextInt(_idCharacters.length)],
    ).join();
    return '${prefix}_$suffix';
  }

  void _requireActiveUser(String uid) {
    if (_auth.currentUserId != uid) throw StateError('Account changed');
  }

  String _requireName(String name) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) throw ArgumentError('Workout name is required');
    return trimmedName;
  }
}
