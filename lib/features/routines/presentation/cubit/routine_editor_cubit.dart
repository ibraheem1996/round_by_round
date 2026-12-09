import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/routine_repository.dart';
import 'routine_editor_state.dart';

@injectable
final class RoutineEditorCubit extends Cubit<RoutineEditorState> {
  RoutineEditorCubit(
    this._repository,
    @factoryParam this._uid,
    @factoryParam this.routineId,
  ) : super(
        routineId == null
            ? const RoutineEditorState.editing(initialName: '', name: '')
            : const RoutineEditorState.loading(),
      );

  final RoutineRepository _repository;
  final String _uid;
  final String? routineId;
  bool _loadInProgress = false;

  Future<void> load() async {
    final routineId = this.routineId;
    if (routineId == null || isClosed || _loadInProgress) return;

    _loadInProgress = true;
    emit(const RoutineEditorState.loading());
    try {
      final routine = await _repository.get(_uid, routineId);
      if (isClosed) return;

      if (routine == null) {
        emit(const RoutineEditorState.unavailable());
      } else {
        emit(
          RoutineEditorState.editing(
            initialName: routine.name,
            name: routine.name,
            initialExerciseIds: routine.exerciseIds,
            exerciseIds: routine.exerciseIds,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) emit(const RoutineEditorState.loadFailed());
    } finally {
      _loadInProgress = false;
    }
  }

  bool get isSaving => switch (state) {
    RoutineEditing(:final status) => status == RoutineSaveStatus.saving,
    _ => false,
  };

  bool get hasUnsavedChanges => switch (state) {
    RoutineEditing draft =>
      draft.status != RoutineSaveStatus.saved &&
          (draft.name != draft.initialName ||
              !listEquals(draft.exerciseIds, draft.initialExerciseIds)),
    _ => false,
  };

  void changeName(String name) {
    final current = state;
    if (current is! RoutineEditing || isSaving) return;
    emit(current.copyWith(name: name, status: RoutineSaveStatus.idle));
  }

  void selectExercise({
    required String exerciseId,
    String? replacingExerciseId,
  }) {
    final current = state;
    if (current is! RoutineEditing ||
        isSaving ||
        current.exerciseIds.contains(exerciseId)) {
      return;
    }

    final exerciseIds = [...current.exerciseIds];
    if (replacingExerciseId == null) {
      exerciseIds.add(exerciseId);
    } else {
      final position = exerciseIds.indexOf(replacingExerciseId);
      if (position < 0) return;
      exerciseIds[position] = exerciseId;
    }
    emit(current.copyWith(exerciseIds: exerciseIds));
  }

  void removeExercise(String exerciseId) {
    final current = state;
    if (current is! RoutineEditing || isSaving) return;
    final exerciseIds = [...current.exerciseIds];
    if (!exerciseIds.remove(exerciseId)) return;
    emit(current.copyWith(exerciseIds: exerciseIds));
  }

  void moveExercise({required int fromIndex, required int toIndex}) {
    final current = state;
    if (current is! RoutineEditing || isSaving || fromIndex == toIndex) return;

    final exerciseIds = [...current.exerciseIds];
    final exerciseId = exerciseIds.removeAt(fromIndex);
    exerciseIds.insert(toIndex, exerciseId);
    emit(current.copyWith(exerciseIds: exerciseIds));
  }

  Future<void> save() async {
    final current = state;
    if (current is! RoutineEditing ||
        isSaving ||
        current.status == RoutineSaveStatus.saved) {
      return;
    }

    if (current.name.trim().isEmpty) {
      emit(current.copyWith(status: RoutineSaveStatus.invalid));
      return;
    }

    emit(current.copyWith(status: RoutineSaveStatus.saving));
    final routineId = this.routineId;
    try {
      if (routineId == null) {
        await _repository.create(
          uid: _uid,
          name: current.name,
          exerciseIds: current.exerciseIds,
        );
      } else {
        await _repository.update(
          uid: _uid,
          routineId: routineId,
          name: current.name,
          exerciseIds: current.exerciseIds,
        );
      }
    } catch (_) {
      if (!isClosed) emit(current.copyWith(status: RoutineSaveStatus.failed));
      return;
    }

    if (!isClosed) emit(current.copyWith(status: RoutineSaveStatus.saved));
  }
}
