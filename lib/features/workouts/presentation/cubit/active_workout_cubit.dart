import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/services/crashlytics_service.dart';
import '../../../exercises/domain/exercise_definition.dart';
import '../../../routines/domain/routine.dart';
import '../../domain/workout_finish.dart';
import '../../domain/workout_repository.dart';
import '../../domain/workout_routine_draft.dart';
import '../../domain/workout_session.dart';
import '../../domain/workout_session_exercise.dart';
import '../../domain/workout_set.dart';
import 'active_workout_state.dart';

enum WorkoutStartResult {
  started,
  alreadyActive,
  exerciseUnavailable,
  failed,
  ignored,
}

@injectable
class ActiveWorkoutCubit extends Cubit<ActiveWorkoutState> {
  ActiveWorkoutCubit(this._repository, @factoryParam this.uid)
    : super(const ActiveWorkoutState.loading());

  final WorkoutRepository _repository;
  final String uid;

  Future<void> restore() async {
    emit(const ActiveWorkoutState.loading());
    try {
      final session = await _repository.findActive(uid);
      if (!isClosed) emit(ActiveWorkoutState.ready(session: session));
    } catch (error, stack) {
      _report(error, stack, 'active_workout_read');
      if (!isClosed) emit(const ActiveWorkoutState.loadFailed());
    }
  }

  Future<WorkoutStartResult> start({
    required String name,
    required DateTime startedAt,
    required double bodyWeightKg,
    Routine? routine,
  }) async {
    final current = state;
    if (current is! WorkoutReady) return WorkoutStartResult.ignored;
    if (current.session != null) return WorkoutStartResult.alreadyActive;
    if (current.writing != null) return WorkoutStartResult.ignored;

    emit(current.copyWith(writing: WorkoutWrite.start));
    try {
      final started = await _repository.start(
        uid: uid,
        name: name,
        startedAt: startedAt,
        bodyWeightKg: bodyWeightKg,
        routine: routine,
      );
      if (isClosed) return WorkoutStartResult.ignored;
      emit(ActiveWorkoutState.ready(session: started.session));
      return started.created
          ? WorkoutStartResult.started
          : WorkoutStartResult.alreadyActive;
    } on WorkoutRoutineExerciseUnavailable {
      if (!isClosed) emit(current);
      return WorkoutStartResult.exerciseUnavailable;
    } catch (error, stack) {
      _report(error, stack, 'active_workout_start');
      if (!isClosed) emit(current);
      return WorkoutStartResult.failed;
    }
  }

  Future<bool> rename({required String workoutId, required String name}) async {
    final current = state;
    if (current is! WorkoutReady ||
        current.writing != null ||
        current.session?.id != workoutId) {
      return false;
    }

    emit(current.copyWith(writing: WorkoutWrite.rename));
    try {
      final savedName = await _repository.rename(
        uid: uid,
        workoutId: workoutId,
        name: name,
      );
      if (isClosed) return false;
      emit(
        current.copyWith(
          writing: null,
          session: current.session!.copyWith(name: savedName),
        ),
      );
      return true;
    } catch (error, stack) {
      _report(error, stack, 'active_workout_rename');
      if (!isClosed) emit(current);
      return false;
    }
  }

  Future<bool> updateTimer({
    required String workoutId,
    required bool isRunning,
    Duration? elapsed,
  }) async {
    final current = state;
    if (current is! WorkoutReady || current.writing != null) return false;
    final session = current.session;
    if (session == null || session.id != workoutId) return false;

    final now = DateTime.now();
    final duration = elapsed ?? session.elapsedAt(now);
    final pausedDuration = isRunning ? null : duration;

    if (elapsed == null && !isRunning) {
      emit(
        current.copyWith(session: session.copyWith(pausedDuration: duration)),
      );
      return true;
    }

    final timerStartedAt = now.subtract(duration);
    emit(current.copyWith(writing: WorkoutWrite.timer));
    try {
      final updated = await _repository.updateTimer(
        uid: uid,
        workoutId: workoutId,
        timerStartedAt: timerStartedAt,
      );
      if (isClosed) return false;
      emit(
        current.copyWith(
          writing: null,
          session: session.copyWith(
            timerStartedAt: updated,
            pausedDuration: pausedDuration,
          ),
        ),
      );
      return true;
    } catch (error, stack) {
      _report(error, stack, 'active_workout_timer');
      if (!isClosed) emit(current);
      return false;
    }
  }

  void toggleCollapsed({
    required String workoutId,
    required String workoutExerciseId,
  }) {
    final current = state;
    if (current is! WorkoutReady ||
        current.writing != null ||
        current.session?.id != workoutId ||
        !current.session!.exercises.any(
          (exercise) => exercise.id == workoutExerciseId,
        )) {
      return;
    }
    final collapsed = {...current.collapsedExerciseIds};
    if (!collapsed.remove(workoutExerciseId)) collapsed.add(workoutExerciseId);
    emit(current.copyWith(collapsedExerciseIds: collapsed));
  }

  Future<bool> addExercises({
    required String workoutId,
    required List<String> exerciseIds,
  }) {
    return _writeExercises(
      workoutId: workoutId,
      update: ({required current, required session}) async {
        if (exerciseIds.isEmpty) return current;
        final usedExerciseIds = {
          for (final exercise in session.exercises) exercise.exerciseId,
        };
        for (final exerciseId in exerciseIds) {
          if (!usedExerciseIds.add(exerciseId)) return current;
        }

        final added = await _repository.addExercises(
          uid: uid,
          workoutId: workoutId,
          exerciseIds: exerciseIds,
        );
        return current.copyWith(
          session: session.copyWith(
            exercises: [...session.exercises, ...added],
          ),
        );
      },
    );
  }

  Future<bool> removeExercise({
    required String workoutId,
    required String workoutExerciseId,
  }) {
    return _writeExercises(
      workoutId: workoutId,
      update: ({required current, required session}) async {
        final memberships = session.membershipsForRemovingFromSuperset(
          workoutExerciseId: workoutExerciseId,
        );
        memberships.remove(workoutExerciseId);
        await _repository.removeExercise(
          uid: uid,
          workoutId: workoutId,
          workoutExerciseId: workoutExerciseId,
          remainingSupersetMemberId: memberships.keys.singleOrNull,
        );
        final remaining = session.exercises
            .where((exercise) => exercise.id != workoutExerciseId)
            .toList();
        final collapsed = {...current.collapsedExerciseIds}
          ..remove(workoutExerciseId);
        return current.copyWith(
          session: session
              .copyWith(exercises: remaining)
              .withSupersetMemberships(memberships: memberships),
          collapsedExerciseIds: collapsed,
        );
      },
    );
  }

  Future<bool> replaceExercise({
    required String workoutId,
    required String workoutExerciseId,
    required String exerciseId,
  }) {
    return _writeExercises(
      workoutId: workoutId,
      update: ({required current, required session}) async {
        final isUsedByAnotherExercise = session.exercises.any((exercise) {
          return exercise.id != workoutExerciseId &&
              exercise.exerciseId == exerciseId;
        });
        if (isUsedByAnotherExercise) return current;

        final exercise = session.exercises.firstWhere(
          (exercise) => exercise.id == workoutExerciseId,
        );
        final replacement = await _repository.replaceExercise(
          uid: uid,
          workoutId: workoutId,
          workoutExerciseId: workoutExerciseId,
          exerciseId: exerciseId,
          supersetId: exercise.supersetId,
        );
        final exercises = [
          for (final exercise in session.exercises)
            if (exercise.id == workoutExerciseId) replacement else exercise,
        ];
        return current.copyWith(
          session: session.copyWith(exercises: exercises),
        );
      },
    );
  }

  Future<bool> updatePerformanceNote({
    required String workoutId,
    required String workoutExerciseId,
    required String? note,
  }) {
    return _writeExercises(
      workoutId: workoutId,
      update: ({required current, required session}) async {
        final savedNote = await _repository.updatePerformanceNote(
          uid: uid,
          workoutId: workoutId,
          workoutExerciseId: workoutExerciseId,
          note: note,
        );
        final exercises = [
          for (final exercise in session.exercises)
            if (exercise.id == workoutExerciseId)
              exercise.copyWith(performanceNote: savedNote)
            else
              exercise,
        ];
        return current.copyWith(
          session: session.copyWith(exercises: exercises),
        );
      },
    );
  }

  Future<bool> addSet({
    required String workoutId,
    required String workoutExerciseId,
  }) {
    return _writeSetChange(
      workoutId: workoutId,
      workoutExerciseId: workoutExerciseId,
      changeExercise: (exercise) {
        final previousSet = exercise.sets.lastOrNull;
        final newSet = WorkoutSet.create(copying: previousSet);
        return exercise.copyWith(sets: [...exercise.sets, newSet]);
      },
    );
  }

  Future<bool> removeSet({
    required String workoutId,
    required String workoutExerciseId,
    required String setId,
  }) {
    return _writeSetChange(
      workoutId: workoutId,
      workoutExerciseId: workoutExerciseId,
      changeExercise: (exercise) {
        final sets = exercise.sets.where((set) => set.id != setId).toList();
        if (sets.length == exercise.sets.length) return exercise;
        return exercise.copyWith(
          sets: sets,
          autoFillEnabled: sets.isEmpty || exercise.autoFillEnabled,
        );
      },
    );
  }

  Future<bool> editSetValue({
    required String workoutId,
    required String workoutExerciseId,
    required String setId,
    required PlannedSetField field,
    required num value,
  }) {
    return _writeSetChange(
      workoutId: workoutId,
      workoutExerciseId: workoutExerciseId,
      changeExercise: (exercise) =>
          exercise.editSetValue(setId: setId, field: field, value: value),
    );
  }

  Future<bool> toggleSetCompletion({
    required String workoutId,
    required String workoutExerciseId,
    required String setId,
  }) {
    return _writeSetChange(
      workoutId: workoutId,
      workoutExerciseId: workoutExerciseId,
      changeExercise: (exercise) => exercise.toggleSetCompletion(setId: setId),
    );
  }

  Future<bool> addDrop({
    required String workoutId,
    required String workoutExerciseId,
    required String setId,
  }) {
    return _writeSetChange(
      workoutId: workoutId,
      workoutExerciseId: workoutExerciseId,
      changeExercise: (exercise) => exercise.addDrop(setId: setId),
    );
  }

  Future<bool> removeDrop({
    required String workoutId,
    required String workoutExerciseId,
    required String setId,
    required String dropId,
  }) {
    return _writeSetChange(
      workoutId: workoutId,
      workoutExerciseId: workoutExerciseId,
      changeExercise: (exercise) =>
          exercise.removeDrop(setId: setId, dropId: dropId),
    );
  }

  Future<bool> editDropValue({
    required String workoutId,
    required String workoutExerciseId,
    required String setId,
    required String dropId,
    required PlannedSetField field,
    required num value,
  }) {
    return _writeSetChange(
      workoutId: workoutId,
      workoutExerciseId: workoutExerciseId,
      changeExercise: (exercise) => exercise.editDropValue(
        setId: setId,
        dropId: dropId,
        field: field,
        value: value,
      ),
    );
  }

  Future<bool> toggleDropCompletion({
    required String workoutId,
    required String workoutExerciseId,
    required String setId,
    required String dropId,
  }) {
    return _writeSetChange(
      workoutId: workoutId,
      workoutExerciseId: workoutExerciseId,
      changeExercise: (exercise) =>
          exercise.toggleDropCompletion(setId: setId, dropId: dropId),
    );
  }

  Future<bool> _writeSetChange({
    required String workoutId,
    required String workoutExerciseId,
    required WorkoutSessionExercise Function(WorkoutSessionExercise exercise)
    changeExercise,
  }) {
    return _writeExercises(
      workoutId: workoutId,
      update: ({required current, required session}) async {
        final index = session.exercises.indexWhere(
          (exercise) => exercise.id == workoutExerciseId,
        );
        if (index == -1) return current;

        final exercise = session.exercises[index];
        final updatedExercise = changeExercise(exercise);
        if (updatedExercise == exercise) return current;

        await _repository.updateSets(
          uid: uid,
          workoutId: workoutId,
          workoutExerciseId: workoutExerciseId,
          sets: updatedExercise.sets,
          autoFillEnabled: updatedExercise.autoFillEnabled,
        );
        final exercises = [...session.exercises];
        exercises[index] = updatedExercise;
        return current.copyWith(
          session: session.copyWith(exercises: exercises),
        );
      },
    );
  }

  Future<bool> addToSuperset({
    required String workoutId,
    required String workoutExerciseId,
    required String targetWorkoutExerciseId,
  }) {
    return _saveSupersetMemberships(
      workoutId: workoutId,
      calculateMemberships: (session) => session.membershipsForAddingToSuperset(
        workoutExerciseId: workoutExerciseId,
        targetWorkoutExerciseId: targetWorkoutExerciseId,
      ),
    );
  }

  Future<bool> removeFromSuperset({
    required String workoutId,
    required String workoutExerciseId,
  }) {
    return _saveSupersetMemberships(
      workoutId: workoutId,
      calculateMemberships: (session) =>
          session.membershipsForRemovingFromSuperset(
            workoutExerciseId: workoutExerciseId,
          ),
    );
  }

  Future<bool> _saveSupersetMemberships({
    required String workoutId,
    required Map<String, int?> Function(WorkoutSession) calculateMemberships,
  }) {
    return _writeExercises(
      workoutId: workoutId,
      update: ({required current, required session}) async {
        final memberships = calculateMemberships(session);
        if (memberships.isEmpty) return current;

        await _repository.updateSupersetMemberships(
          uid: uid,
          workoutId: workoutId,
          memberships: memberships,
        );
        return current.copyWith(
          session: session.withSupersetMemberships(memberships: memberships),
        );
      },
    );
  }

  Future<bool> reorderExercises({
    required String workoutId,
    required List<String> workoutExerciseIds,
  }) {
    return _writeExercises(
      workoutId: workoutId,
      update: ({required current, required session}) async {
        await _repository.reorderExercises(
          uid: uid,
          workoutId: workoutId,
          workoutExerciseIds: workoutExerciseIds,
        );
        final exercisesById = {
          for (final exercise in session.exercises) exercise.id: exercise,
        };
        final reordered = [
          for (final id in workoutExerciseIds) exercisesById[id]!,
        ];
        return current.copyWith(
          session: session.copyWith(exercises: reordered),
        );
      },
    );
  }

  Future<bool> _writeExercises({
    required String workoutId,
    required Future<WorkoutReady> Function({
      required WorkoutReady current,
      required WorkoutSession session,
    })
    update,
  }) async {
    final current = state;
    if (current is! WorkoutReady || current.writing != null) return false;
    final session = current.session;
    if (session == null || session.id != workoutId) return false;
    emit(current.copyWith(writing: WorkoutWrite.exercises));
    try {
      final updated = await update(current: current, session: session);
      if (isClosed) return false;
      emit(updated);
      return true;
    } catch (error, stack) {
      _report(error, stack, 'active_workout_exercises');
      if (!isClosed) emit(current);
      return false;
    }
  }

  Future<SourceRoutineForFinish?> findSourceRoutine(
    WorkoutSession workout,
  ) async {
    try {
      return await _repository.findSourceRoutine(uid: uid, workout: workout);
    } catch (error, stack) {
      _report(error, stack, 'active_workout_read_source_routine');
      return null;
    }
  }

  Future<Set<String>?> finish({
    required WorkoutFinishReady workout,
    required String name,
    required DateTime startedAt,
    required Duration duration,
    required bool removeIncomplete,
    required bool saveAsRoutine,
    bool updateRoutineValues = false,
    bool updateRoutinePlan = false,
  }) async {
    final current = state;
    if (current is! WorkoutReady || current.writing != null) return null;
    final session = current.session;
    if (session == null ||
        session.id != workout.session.id ||
        (saveAsRoutine && session.source != WorkoutSource.empty)) {
      return null;
    }

    final shouldUpdateSource = updateRoutineValues || updateRoutinePlan;
    if (shouldUpdateSource && session.source != WorkoutSource.routine) {
      return null;
    }

    emit(current.copyWith(writing: WorkoutWrite.finish));
    try {
      final completedWorkout = workout.complete(
        name: name,
        startedAt: startedAt,
        duration: duration,
        removeIncomplete: removeIncomplete,
      );
      final changedExercises = [
        for (final (index, exercise) in completedWorkout.exercises.indexed)
          if (exercise != session.exercises[index]) exercise,
      ];
      final newRoutine = saveAsRoutine
          ? routineDraftFromWorkout(completedWorkout)
          : null;
      final excludedExerciseIds = await _repository.finish(
        uid: uid,
        completedWorkout: completedWorkout,
        changedExercises: changedExercises,
        newRoutine: newRoutine,
        sourceUpdate: shouldUpdateSource
            ? (
                preparedWorkout: workout.session,
                updateValues: updateRoutineValues,
                updatePlan: updateRoutinePlan,
              )
            : null,
      );
      if (isClosed) return null;
      emit(const ActiveWorkoutState.ready());
      return excludedExerciseIds;
    } catch (error, stack) {
      _report(error, stack, 'active_workout_finish');
      if (!isClosed) emit(current);
      return null;
    }
  }

  Future<bool> discard(String workoutId) async {
    final current = state;
    if (current is! WorkoutReady ||
        current.writing != null ||
        current.session?.id != workoutId) {
      return false;
    }

    emit(current.copyWith(writing: WorkoutWrite.discard));
    try {
      await _repository.discard(uid: uid, workoutId: workoutId);
      if (isClosed) return false;
      emit(const ActiveWorkoutState.ready());
      return true;
    } catch (error, stack) {
      _report(error, stack, 'active_workout_discard');
      if (!isClosed) emit(current);
      return false;
    }
  }

  void _report(Object error, StackTrace stack, String reason) {
    unawaited(
      CrashlyticsService.recordHandledError(error, stack, reason: reason),
    );
  }
}
