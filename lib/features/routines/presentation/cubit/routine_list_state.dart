import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/routine.dart';

part 'routine_list_state.freezed.dart';

@freezed
sealed class RoutineListState with _$RoutineListState {
  const factory RoutineListState.loading() = RoutineListLoading;
  const factory RoutineListState.loadFailed() = RoutineListLoadFailed;
  const factory RoutineListState.ready(
    List<Routine> routines, {
    String? deletingId,
    @Default(false) bool deleteFailed,
  }) = RoutineListReady;
}
