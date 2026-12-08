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
    final id = routineId;
    if (id == null || isClosed || _loadInProgress) return;

    _loadInProgress = true;
    emit(const RoutineEditorState.loading());
    try {
      final routine = await _repository.get(_uid, id);
      if (isClosed) return;

      if (routine == null) {
        emit(const RoutineEditorState.unavailable());
      } else {
        emit(
          RoutineEditorState.editing(
            initialName: routine.name,
            name: routine.name,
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
    RoutineEditing(:final name, :final initialName, :final status) =>
      name != initialName && status != RoutineSaveStatus.saved,
    _ => false,
  };

  void changeName(String value) {
    final current = state;
    if (current is! RoutineEditing || isSaving) return;
    emit(current.copyWith(name: value, status: RoutineSaveStatus.idle));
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
    final id = routineId;
    try {
      if (id == null) {
        await _repository.create(_uid, current.name);
      } else {
        await _repository.rename(_uid, id, current.name);
      }
    } catch (_) {
      if (!isClosed) emit(current.copyWith(status: RoutineSaveStatus.failed));
      return;
    }

    if (!isClosed) emit(current.copyWith(status: RoutineSaveStatus.saved));
  }
}
