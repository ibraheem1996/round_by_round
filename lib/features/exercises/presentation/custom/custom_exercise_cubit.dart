import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/services/logger_service.dart';
import '../../domain/custom_exercise_repository.dart';
import '../../domain/exercise_definition.dart';

part 'custom_exercise_cubit.freezed.dart';

enum CustomExerciseAction { idle, working, completed, failed }

@freezed
abstract class CustomExerciseState with _$CustomExerciseState {
  const factory CustomExerciseState({
    ExerciseDefinition? exercise,
    @Default(false) bool loading,
    @Default(CustomExerciseAction.idle) CustomExerciseAction action,
  }) = _CustomExerciseState;
}

@injectable
class CustomExerciseCubit extends Cubit<CustomExerciseState> {
  CustomExerciseCubit(this._repository, @factoryParam this._uid)
    : super(const CustomExerciseState());

  final CustomExerciseRepository _repository;
  final String _uid;
  StreamSubscription<ExerciseDefinition?>? _subscription;
  String? _newId;
  DateTime? _createdAt;

  void load(String id) {
    emit(state.copyWith(loading: true));
    _subscription = _repository
        .watch(_uid, id)
        .listen(
          (exercise) =>
              emit(state.copyWith(exercise: exercise, loading: false)),
          onError: (Object error) {
            LoggerService.warning(
              'Custom exercise read failed (${error.runtimeType}).',
            );
            emit(state.copyWith(loading: false));
          },
        );
  }

  Future<void> save({
    required ExerciseDefinition? original,
    required String name,
    required ExerciseGroup group,
    required ExerciseTrackingType tracking,
    required Equipment? equipment,
    required String note,
  }) => _submit(() async {
    final definition = ExerciseDefinition(
      exerciseId: original?.exerciseId ?? (_newId ??= _repository.newId(_uid)),
      source: ExerciseSource.custom,
      customName: name.trim(),
      note: note.trim().isEmpty ? null : note.trim(),
      createdAt: original?.createdAt ?? (_createdAt ??= DateTime.now()),
      aliases: const [],
      activity: group.activity,
      trackingType: tracking,
      group: group,
      equipment: equipment,
      sortOrder: 0,
    );
    if (definition != original) {
      await _repository.save(_uid, definition, create: original == null);
    }
  });

  Future<void> remove(String id) => _submit(() => _repository.remove(_uid, id));

  Future<void> _submit(Future<void> Function() operation) async {
    if (state.action == CustomExerciseAction.working ||
        state.action == CustomExerciseAction.completed) {
      return;
    }
    emit(state.copyWith(action: CustomExerciseAction.working));
    try {
      await operation();
      if (!isClosed) {
        emit(state.copyWith(action: CustomExerciseAction.completed));
      }
    } on Object catch (error) {
      LoggerService.warning(
        'Custom exercise action failed (${error.runtimeType}).',
      );
      if (!isClosed) emit(state.copyWith(action: CustomExerciseAction.failed));
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
