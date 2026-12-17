import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/routine.dart';
import '../../domain/routine_repository.dart';
import 'routine_details_state.dart';

@injectable
final class RoutineDetailsCubit extends Cubit<RoutineDetailsState> {
  RoutineDetailsCubit(
    this._repository,
    @factoryParam this._uid,
    @factoryParam this._routineId,
  ) : super(const RoutineDetailsState.loading());

  final RoutineRepository _repository;
  final String _uid;
  final String _routineId;
  StreamSubscription<Routine?>? _subscription;

  Future<void> load() async {
    if (isClosed) return;
    emit(const RoutineDetailsState.loading());
    await _subscription?.cancel();
    if (isClosed) return;

    _subscription = _repository
        .watch(uid: _uid, routineId: _routineId)
        .listen(
          (routine) {
            if (isClosed) return;

            if (routine == null) {
              emit(const RoutineDetailsState.unavailable());
            } else {
              emit(RoutineDetailsState.ready(routine));
            }
          },
          onError: (Object _) {
            if (!isClosed) emit(const RoutineDetailsState.loadFailed());
          },
        );
  }

  Future<void> remove() {
    return _repository.remove(_uid, _routineId);
  }

  @override
  Future<void> close() async {
    final cancellation = _subscription?.cancel();
    await Future.wait<void>([super.close(), ?cancellation]);
  }
}
