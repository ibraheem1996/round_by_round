import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/services/crashlytics_service.dart';
import '../../domain/workout_repository.dart';
import '../../domain/workout_session.dart';
import 'active_workout_state.dart';

enum WorkoutStartResult { started, alreadyActive, failed, ignored }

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
  }) async {
    final current = state;
    if (current is! WorkoutReady || current.writing != null) {
      return WorkoutStartResult.ignored;
    }
    if (current.session != null) return WorkoutStartResult.alreadyActive;

    emit(current.copyWith(writing: WorkoutWrite.start));
    try {
      final started = await _repository.start(
        uid: uid,
        name: name,
        startedAt: startedAt,
      );
      if (isClosed) return WorkoutStartResult.ignored;
      emit(ActiveWorkoutState.ready(session: started.session));
      return started.created
          ? WorkoutStartResult.started
          : WorkoutStartResult.alreadyActive;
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
    required String occurrenceId,
  }) {
    final current = state;
    if (current is! WorkoutReady ||
        current.writing != null ||
        current.session?.id != workoutId ||
        !current.session!.exercises.any(
          (exercise) => exercise.id == occurrenceId,
        )) {
      return;
    }
    final collapsed = {...current.collapsedOccurrenceIds};
    if (!collapsed.remove(occurrenceId)) collapsed.add(occurrenceId);
    emit(current.copyWith(collapsedOccurrenceIds: collapsed));
  }

  Future<bool> addExercises({
    required String workoutId,
    required List<String> exerciseIds,
  }) {
    return _writeExercises(
      workoutId: workoutId,
      update: ({required current, required session}) async {
        if (exerciseIds.isEmpty) return current;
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
    required String occurrenceId,
  }) {
    return _writeExercises(
      workoutId: workoutId,
      update: ({required current, required session}) async {
        await _repository.removeExercise(
          uid: uid,
          workoutId: workoutId,
          occurrenceId: occurrenceId,
        );
        final remaining = session.exercises
            .where((exercise) => exercise.id != occurrenceId)
            .toList();
        final collapsed = {...current.collapsedOccurrenceIds}
          ..remove(occurrenceId);
        return current.copyWith(
          session: session.copyWith(exercises: remaining),
          collapsedOccurrenceIds: collapsed,
        );
      },
    );
  }

  Future<bool> replaceExercise({
    required String workoutId,
    required String occurrenceId,
    required String exerciseId,
  }) {
    return _writeExercises(
      workoutId: workoutId,
      update: ({required current, required session}) async {
        final replacement = await _repository.replaceExercise(
          uid: uid,
          workoutId: workoutId,
          occurrenceId: occurrenceId,
          exerciseId: exerciseId,
        );
        final exercises = [
          for (final exercise in session.exercises)
            if (exercise.id == occurrenceId) replacement else exercise,
        ];
        return current.copyWith(
          session: session.copyWith(exercises: exercises),
        );
      },
    );
  }

  Future<bool> updatePerformanceNote({
    required String workoutId,
    required String occurrenceId,
    required String? note,
  }) {
    return _writeExercises(
      workoutId: workoutId,
      update: ({required current, required session}) async {
        final savedNote = await _repository.updatePerformanceNote(
          uid: uid,
          workoutId: workoutId,
          occurrenceId: occurrenceId,
          note: note,
        );
        final exercises = [
          for (final exercise in session.exercises)
            if (exercise.id == occurrenceId)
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

  Future<bool> reorderExercises({
    required String workoutId,
    required List<String> occurrenceIds,
  }) {
    return _writeExercises(
      workoutId: workoutId,
      update: ({required current, required session}) async {
        await _repository.reorderExercises(
          uid: uid,
          workoutId: workoutId,
          occurrenceIds: occurrenceIds,
        );
        final exercisesById = {
          for (final exercise in session.exercises) exercise.id: exercise,
        };
        final reordered = [for (final id in occurrenceIds) exercisesById[id]!];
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
