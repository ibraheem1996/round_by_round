import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/routine.dart';

part 'routine_list_state.freezed.dart';

@freezed
abstract class RoutineListState with _$RoutineListState {
  const factory RoutineListState.loading() = RoutineListLoading;
  const factory RoutineListState.loadFailed() = RoutineListLoadFailed;
  const factory RoutineListState.ready({
    required List<Routine> routines,
    String? deletingId,
    @Default(false) bool deleteFailed,
  }) = RoutineListReady;
}
