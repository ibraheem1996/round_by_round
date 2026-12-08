import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/routine.dart';
import '../../domain/routine_repository.dart';
import 'routine_list_state.dart';

@injectable
final class RoutineListCubit extends Cubit<RoutineListState> {
  RoutineListCubit(this._repository, @factoryParam this._uid)
    : super(const RoutineListState.loading());

  final RoutineRepository _repository;
  final String _uid;
  StreamSubscription<List<Routine>>? _subscription;

  Future<void> load() async {
    if (state is RoutineListLoading && _subscription != null) return;
    emit(const RoutineListState.loading());
    await _subscription?.cancel();
    if (isClosed) return;

    _subscription = _repository
        .watchAll(_uid)
        .listen(
          (routines) {
            if (isClosed) return;
            final current = state;
            if (current is RoutineListReady) {
              emit(current.copyWith(routines: routines));
            } else {
              emit(RoutineListState.ready(routines));
            }
          },
          onError: (Object _) {
            if (!isClosed) emit(const RoutineListState.loadFailed());
          },
        );
  }

  Future<void> remove(String routineId) async {
    final current = state;
    if (current is! RoutineListReady || current.deletingId != null) return;
    emit(current.copyWith(deletingId: routineId, deleteFailed: false));

    var failed = false;
    try {
      await _repository.remove(_uid, routineId);
    } catch (_) {
      failed = true;
    }

    final latest = state;
    if (!isClosed && latest is RoutineListReady) {
      emit(latest.copyWith(deletingId: null, deleteFailed: failed));
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
