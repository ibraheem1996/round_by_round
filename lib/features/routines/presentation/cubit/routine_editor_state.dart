import 'package:freezed_annotation/freezed_annotation.dart';

part 'routine_editor_state.freezed.dart';

enum RoutineSaveStatus { idle, invalid, saving, failed, saved }

@freezed
abstract class RoutineEditorState with _$RoutineEditorState {
  const factory RoutineEditorState.loading() = RoutineEditorLoading;
  const factory RoutineEditorState.loadFailed() = RoutineEditorLoadFailed;
  const factory RoutineEditorState.unavailable() = RoutineEditorUnavailable;
  const factory RoutineEditorState.editing({
    required String initialName,
    required String name,
    @Default([]) List<String> initialExerciseIds,
    @Default([]) List<String> exerciseIds,
    @Default(RoutineSaveStatus.idle) RoutineSaveStatus status,
  }) = RoutineEditing;
}
