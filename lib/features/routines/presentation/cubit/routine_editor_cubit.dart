import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../exercises/domain/exercise_definition.dart';
import '../../domain/routine.dart';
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
            ? const RoutineEditorState.editing(
                original: RoutineDraft(name: ''),
                draft: RoutineDraft(name: ''),
              )
            : const RoutineEditorState.loading(),
      );

  final RoutineRepository _repository;
  final String _uid;
  final String? routineId;
  bool _loadInProgress = false;
  final _autofillByExerciseId = <String, Set<PlannedSetField>>{};
  final _random = Random.secure();

  void initializeCopy(RoutineDraft initialDraft) {
    if (routineId != null || isClosed) return;
    emit(
      RoutineEditorState.editing(original: initialDraft, draft: initialDraft),
    );
  }

  Future<void> load() async {
    final routineId = this.routineId;
    if (routineId == null || isClosed || _loadInProgress) return;

    _loadInProgress = true;
    _autofillByExerciseId.clear();
    emit(const RoutineEditorState.loading());
    try {
      final routine = await _repository.get(_uid, routineId);
      if (isClosed) return;

      if (routine == null) {
        emit(const RoutineEditorState.unavailable());
      } else {
        final draft = RoutineDraft(
          name: routine.name,
          exercises: routine.exercises,
        );
        emit(RoutineEditorState.editing(original: draft, draft: draft));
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
    RoutineEditing(:final original, :final draft, :final status) =>
      status != RoutineSaveStatus.saved && draft != original,
    _ => false,
  };

  void changeName(String name) {
    final current = state;
    if (current is! RoutineEditing || isSaving) return;
    emit(
      current.copyWith(
        draft: current.draft.copyWith(name: name),
        status: RoutineSaveStatus.idle,
      ),
    );
  }

  void selectExercises({
    required Map<String, ExerciseTrackingType> trackingTypesByExerciseId,
    String? replacingExerciseId,
  }) {
    final current = state;
    if (current is! RoutineEditing ||
        isSaving ||
        trackingTypesByExerciseId.isEmpty) {
      return;
    }

    final exercises = [...current.draft.exercises];
    if (exercises.any(
      (exercise) => trackingTypesByExerciseId.containsKey(exercise.exerciseId),
    )) {
      return;
    }
    final position = replacingExerciseId == null
        ? exercises.length
        : exercises.indexWhere(
            (exercise) => exercise.exerciseId == replacingExerciseId,
          );
    if (position < 0 ||
        (replacingExerciseId != null &&
            trackingTypesByExerciseId.length != 1)) {
      return;
    }

    final selectedExercises = <PlannedExercise>[];
    for (final MapEntry(key: exerciseId, value: trackingType)
        in trackingTypesByExerciseId.entries) {
      final fields = trackingType.setFields;
      selectedExercises.add(
        PlannedExercise(exerciseId: exerciseId, sets: [_newSet()]),
      );
      _autofillByExerciseId[exerciseId] = fields.toSet();
    }
    if (replacingExerciseId == null) {
      exercises.addAll(selectedExercises);
    } else {
      _autofillByExerciseId.remove(replacingExerciseId);
      exercises[position] = selectedExercises.single.copyWith(
        supersetId: exercises[position].supersetId,
      );
    }
    emit(current.copyWith(draft: current.draft.copyWith(exercises: exercises)));
  }

  void removeExercise(String exerciseId) {
    final current = state;
    if (current is! RoutineEditing || isSaving) return;
    final exercises = current.draft.exercises
        .where((exercise) => exercise.exerciseId != exerciseId)
        .toList();
    _autofillByExerciseId.remove(exerciseId);
    emit(
      current.copyWith(
        draft: current.draft.copyWith(
          exercises: clearSingletonSupersets(exercises),
        ),
      ),
    );
  }

  void addToSuperset({
    required String exerciseId,
    required String targetExerciseId,
  }) {
    final current = state;
    if (current is! RoutineEditing ||
        isSaving ||
        exerciseId == targetExerciseId) {
      return;
    }

    final exercises = [...current.draft.exercises];
    final sourceIndex = exercises.indexWhere(
      (exercise) => exercise.exerciseId == exerciseId,
    );
    final targetIndex = exercises.indexWhere(
      (exercise) => exercise.exerciseId == targetExerciseId,
    );
    if (sourceIndex < 0 ||
        targetIndex < 0 ||
        exercises[sourceIndex].supersetId != null) {
      return;
    }

    final target = exercises[targetIndex];
    var supersetId = target.supersetId;
    if (supersetId == null) {
      final usedIds = countSupersetMembers(exercises);
      var availableId = 1;
      while (usedIds.containsKey(availableId)) {
        availableId++;
      }
      supersetId = availableId;
      exercises[targetIndex] = target.copyWith(supersetId: supersetId);
    }
    exercises[sourceIndex] = exercises[sourceIndex].copyWith(
      supersetId: supersetId,
    );
    emit(current.copyWith(draft: current.draft.copyWith(exercises: exercises)));
  }

  void removeFromSuperset(String exerciseId) {
    final current = state;
    if (current is! RoutineEditing || isSaving) return;

    final exercises = [
      for (final exercise in current.draft.exercises)
        if (exercise.exerciseId == exerciseId)
          exercise.copyWith(supersetId: null)
        else
          exercise,
    ];
    emit(
      current.copyWith(
        draft: current.draft.copyWith(
          exercises: clearSingletonSupersets(exercises),
        ),
      ),
    );
  }

  void moveExercise({required int fromIndex, required int toIndex}) {
    final current = state;
    if (current is! RoutineEditing || isSaving || fromIndex == toIndex) return;

    final exercises = [...current.draft.exercises];
    final exercise = exercises.removeAt(fromIndex);
    exercises.insert(toIndex, exercise);
    emit(current.copyWith(draft: current.draft.copyWith(exercises: exercises)));
  }

  void addSet({
    required String exerciseId,
    required ExerciseTrackingType trackingType,
  }) {
    final fields = trackingType.setFields;

    _editSets(
      exerciseId: exerciseId,
      edit: (sets) {
        final previous = sets.lastOrNull;
        if (previous == null) {
          _autofillByExerciseId[exerciseId] = fields.toSet();
        }
        sets.add(_newSet(copying: previous));
      },
    );
  }

  void removeSet({required String exerciseId, required String setId}) {
    _editSets(
      exerciseId: exerciseId,
      edit: (sets) {
        sets.removeWhere((set) => set.setId == setId);
        if (sets.isEmpty) _autofillByExerciseId.remove(exerciseId);
      },
    );
  }

  void changeSetValue({
    required String exerciseId,
    required String setId,
    required PlannedSetField field,
    required num? value,
    String? dropId,
  }) {
    if (value != null && (!value.isFinite || value < 0)) return;

    _editSets(
      exerciseId: exerciseId,
      edit: (sets) {
        final index = sets.indexWhere((set) => set.setId == setId);
        if (index < 0) return;

        final set = sets[index];
        if (dropId != null) {
          final drops = [...set.drops];
          final dropIndex = drops.indexWhere((drop) => drop.dropId == dropId);
          if (dropIndex < 0) return;
          drops[dropIndex] = drops[dropIndex].withValue(
            field: field,
            value: value,
          );
          sets[index] = set.copyWith(drops: drops);
          return;
        }

        sets[index] = set.withValue(field: field, value: value);
        final autofilledFields = _autofillByExerciseId[exerciseId];
        if (index > 0) {
          autofilledFields?.remove(field);
        } else if (autofilledFields?.contains(field) == true) {
          for (var following = 1; following < sets.length; following++) {
            sets[following] = sets[following].withValue(
              field: field,
              value: value,
            );
          }
        }
      },
    );
  }

  void addDrop({required String exerciseId, required String setId}) {
    _editDrops(
      exerciseId: exerciseId,
      setId: setId,
      edit: (set) {
        final dropId = _newSetEntryId();
        final previous = set.drops.lastOrNull;
        final drop =
            previous?.copyWith(dropId: dropId) ??
            PlannedDrop(
              dropId: dropId,
              weightKg: set.weightKg,
              reps: set.reps,
              durationSeconds: set.durationSeconds,
              distanceMeters: set.distanceMeters,
            );
        return [...set.drops, drop];
      },
    );
  }

  void removeDrop({
    required String exerciseId,
    required String setId,
    required String dropId,
  }) {
    _editDrops(
      exerciseId: exerciseId,
      setId: setId,
      edit: (set) => [
        for (final drop in set.drops)
          if (drop.dropId != dropId) drop,
      ],
    );
  }

  void _editDrops({
    required String exerciseId,
    required String setId,
    required List<PlannedDrop> Function(PlannedSet set) edit,
  }) {
    _editSets(
      exerciseId: exerciseId,
      edit: (sets) {
        final index = sets.indexWhere((set) => set.setId == setId);
        if (index < 0) return;

        final set = sets[index];
        final drops = edit(set);
        sets[index] = set.copyWith(drops: drops);
      },
    );
  }

  void _editSets({
    required String exerciseId,
    required void Function(List<PlannedSet> sets) edit,
  }) {
    final current = state;
    if (isClosed || current is! RoutineEditing || isSaving) return;
    final exercises = [...current.draft.exercises];
    final position = exercises.indexWhere(
      (exercise) => exercise.exerciseId == exerciseId,
    );
    if (position < 0) return;

    final exercise = exercises[position];
    final sets = [...exercise.sets];
    edit(sets);
    exercises[position] = exercise.copyWith(sets: sets);
    emit(current.copyWith(draft: current.draft.copyWith(exercises: exercises)));
  }

  PlannedSet _newSet({PlannedSet? copying}) {
    final setId = _newSetEntryId();
    return copying?.copyWith(setId: setId, drops: []) ??
        PlannedSet(setId: setId);
  }

  String _newSetEntryId() {
    return List.generate(
      16,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  Future<void> save() async {
    final current = state;
    if (current is! RoutineEditing ||
        isSaving ||
        current.status == RoutineSaveStatus.saved) {
      return;
    }

    if (current.draft.name.trim().isEmpty) {
      emit(current.copyWith(status: RoutineSaveStatus.invalid));
      return;
    }

    emit(current.copyWith(status: RoutineSaveStatus.saving));
    final routineId = this.routineId;
    try {
      if (routineId == null) {
        await _repository.create(
          uid: _uid,
          name: current.draft.name,
          exercises: current.draft.exercises,
        );
      } else {
        await _repository.update(
          uid: _uid,
          routineId: routineId,
          name: current.draft.name,
          exercises: current.draft.exercises,
        );
      }
    } catch (_) {
      if (!isClosed) emit(current.copyWith(status: RoutineSaveStatus.failed));
      return;
    }

    if (!isClosed) emit(current.copyWith(status: RoutineSaveStatus.saved));
  }
}
