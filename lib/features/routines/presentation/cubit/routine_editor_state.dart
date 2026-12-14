import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/routine.dart';

part 'routine_editor_state.freezed.dart';

enum RoutineSaveStatus { idle, invalid, saving, failed, saved }

@freezed
abstract class RoutineDraft with _$RoutineDraft {
  const factory RoutineDraft({
    required String name,
    @Default([]) List<PlannedExercise> exercises,
  }) = _RoutineDraft;
}

@freezed
abstract class RoutineEditorState with _$RoutineEditorState {
  const factory RoutineEditorState.loading() = RoutineEditorLoading;
  const factory RoutineEditorState.loadFailed() = RoutineEditorLoadFailed;
  const factory RoutineEditorState.unavailable() = RoutineEditorUnavailable;
  const factory RoutineEditorState.editing({
    required RoutineDraft original,
    required RoutineDraft draft,
    @Default(RoutineSaveStatus.idle) RoutineSaveStatus status,
  }) = RoutineEditing;
}
