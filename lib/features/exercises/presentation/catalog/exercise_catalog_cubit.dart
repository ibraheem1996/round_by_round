import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/services/crashlytics_service.dart';
import '../../../../core/services/logger_service.dart';
import '../../domain/custom_exercise_repository.dart';
import '../../domain/exercise_catalog_query.dart';
import '../../domain/exercise_catalog_repository.dart';
import '../../domain/exercise_definition.dart';

part 'exercise_catalog_cubit.freezed.dart';

@freezed
abstract class ExerciseCatalogState with _$ExerciseCatalogState {
  const ExerciseCatalogState._();
  const factory ExerciseCatalogState({
    @Default(true) bool loading,
    @Default(false) bool failed,
    @Default('') String search,
    @Default({}) Set<ExerciseGroup> groups,
    @Default({}) Set<Equipment> equipment,
    @Default([]) List<ExerciseDefinition> results,
  }) = _ExerciseCatalogState;

  bool get grouped =>
      search.trim().isEmpty && groups.isEmpty && equipment.isEmpty;
}

@injectable
class ExerciseCatalogCubit extends Cubit<ExerciseCatalogState> {
  ExerciseCatalogCubit(this._repository, this._custom, @factoryParam this.uid)
    : super(const ExerciseCatalogState());

  final ExerciseCatalogRepository _repository;
  final CustomExerciseRepository _custom;
  final String uid;
  List<ExerciseDefinition> _definitions = const [];
  List<ExerciseDefinition> _customDefinitions = const [];
  StreamSubscription<List<ExerciseDefinition>>? _subscription;

  Future<void> load() async {
    _subscription ??= _custom
        .watchAll(uid)
        .listen(
          (definitions) {
            _customDefinitions = definitions;
            if (!isClosed) _update(state);
          },
          onError: (Object error) {
            LoggerService.warning(
              'Custom catalog read failed (${error.runtimeType}).',
            );
          },
          onDone: () => _subscription = null,
        );
    emit(state.copyWith(loading: true, failed: false));
    var catalogLoaded = false;
    try {
      _definitions = await _repository.loadAll();
      catalogLoaded = true;
      if (!isClosed) _update(state.copyWith(loading: false));
    } catch (error, stack) {
      if (!catalogLoaded) {
        unawaited(
          CrashlyticsService.recordHandledError(
            error,
            stack,
            reason: 'exercise_catalog_asset_load_failed',
          ),
        );
      }
      if (!isClosed) emit(state.copyWith(loading: false, failed: true));
    }
  }

  void search(String text) => _update(state.copyWith(search: text));

  void toggleGroup(ExerciseGroup value) {
    final selected = {...state.groups};
    if (!selected.remove(value)) selected.add(value);
    _update(state.copyWith(groups: selected));
  }

  void toggleEquipment(Equipment value) {
    final selected = {...state.equipment};
    if (!selected.remove(value)) selected.add(value);
    _update(state.copyWith(equipment: selected));
  }

  void _update(ExerciseCatalogState next) => emit(
    next.copyWith(
      results: queryCatalog(
        [..._customDefinitions, ..._definitions],
        search: next.search,
        groups: next.groups,
        equipment: next.equipment,
      ),
    ),
  );

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
