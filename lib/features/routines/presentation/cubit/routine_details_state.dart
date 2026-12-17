import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/routine.dart';

part 'routine_details_state.freezed.dart';

@freezed
abstract class RoutineDetailsState with _$RoutineDetailsState {
  const factory RoutineDetailsState.loading() = RoutineDetailsLoading;
  const factory RoutineDetailsState.loadFailed() = RoutineDetailsLoadFailed;
  const factory RoutineDetailsState.unavailable() = RoutineDetailsUnavailable;
  const factory RoutineDetailsState.ready(Routine routine) =
      RoutineDetailsReady;
}
