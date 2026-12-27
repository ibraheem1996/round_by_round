import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/design_system/app_text_scale_value.dart';
import '../../../../shared/widgets/app_dialog.dart';
import '../../../../shared/widgets/app_exercise_thumbnail.dart';
import '../../../../shared/widgets/app_reorderable_sliver_list.dart';
import '../../../../shared/widgets/app_superset_badge.dart';
import '../../../exercises/domain/exercise_definition.dart';
import '../../../exercises/set_field_formatting.dart';
import '../../domain/workout_drop.dart';
import '../../domain/workout_session_exercise.dart';
import '../../domain/workout_set.dart';
import 'workout_set_value_field.dart';
import 'workout_progress_card.dart';
import '../cubit/active_workout_cubit.dart';
import '../cubit/active_workout_state.dart';
import '../discard_workout.dart';
import 'workout_exercise_card.dart';
import 'workout_name_field.dart';
import 'workout_performance_note_sheet.dart';
import 'workout_superset_target_sheet.dart';

class WorkoutContent extends StatefulWidget {
  const WorkoutContent({
    required this.ready,
    required this.onPickExercise,
    super.key,
  });

  final WorkoutReady ready;
  final Future<List<String>?> Function({
    required Set<String> excludedExerciseIds,
    required bool isReplacing,
  })
  onPickExercise;

  @override
  State<WorkoutContent> createState() => _WorkoutContentState();
}

class _WorkoutContentState extends State<WorkoutContent> {
  List<WorkoutSessionExercise>? _reorderDraft;
  bool _isOpeningEditor = false;
  bool _isFinishingOrder = false;

  bool get _canEdit => widget.ready.writing == null && !_isOpeningEditor;

  Future<bool> _unfocusName() async {
    final cubit = context.read<ActiveWorkoutCubit>();
    FocusManager.instance.primaryFocus?.unfocus();
    // Focus notifications are delivered after the current synchronous action.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || cubit.isClosed) return false;
    final state = cubit.state;
    if (state is WorkoutReady && state.writing == WorkoutWrite.rename) {
      await cubit.stream.firstWhere(
        (state) => state is! WorkoutReady || state.writing == null,
        orElse: () => const ActiveWorkoutState.loading(),
      );
    }
    if (!mounted || cubit.isClosed) return false;
    final ready = cubit.state;
    return ready is WorkoutReady &&
        ready.writing == null &&
        ready.session?.id == widget.ready.session?.id;
  }

  Future<void> _pickExercises({String? workoutExerciseId}) async {
    if (!_canEdit) return;
    setState(() => _isOpeningEditor = true);
    final cubit = context.read<ActiveWorkoutCubit>();
    final workoutId = widget.ready.session!.id;
    try {
      if (!await _unfocusName()) return;
      if (workoutExerciseId != null &&
          !await _confirmExerciseChange(
            workoutExerciseId: workoutExerciseId,
            isReplacing: true,
          )) {
        return;
      }
      if (!mounted || cubit.isClosed) return;
      final ready = cubit.state;
      if (ready is! WorkoutReady || ready.writing != null) return;
      final session = ready.session;
      if (session == null || session.id != workoutId) return;

      final selected = await widget.onPickExercise(
        excludedExerciseIds: {
          for (final exercise in session.exercises)
            if (exercise.id != workoutExerciseId) exercise.exerciseId,
        },
        isReplacing: workoutExerciseId != null,
      );
      if (!mounted || cubit.isClosed || selected == null || selected.isEmpty) {
        return;
      }

      if (!mounted || cubit.isClosed || widget.ready.session?.id != workoutId) {
        return;
      }
      final saved = workoutExerciseId == null
          ? await cubit.addExercises(
              workoutId: workoutId,
              exerciseIds: selected,
            )
          : await cubit.replaceExercise(
              workoutId: workoutId,
              workoutExerciseId: workoutExerciseId,
              exerciseId: selected.single,
            );
      await _showFailureIfNeeded(saved);
    } finally {
      if (mounted) setState(() => _isOpeningEditor = false);
    }
  }

  Future<void> _removeExercise(String workoutExerciseId) async {
    if (!_canEdit) return;
    setState(() => _isOpeningEditor = true);
    try {
      if (!await _unfocusName()) return;
      if (!mounted) return;
      if (!await _confirmExerciseChange(
        workoutExerciseId: workoutExerciseId,
        isReplacing: false,
      )) {
        return;
      }
      if (!mounted) return;
      final saved = await context.read<ActiveWorkoutCubit>().removeExercise(
        workoutId: widget.ready.session!.id,
        workoutExerciseId: workoutExerciseId,
      );
      await _showFailureIfNeeded(saved);
    } finally {
      if (mounted) setState(() => _isOpeningEditor = false);
    }
  }

  Future<bool> _confirmExerciseChange({
    required String workoutExerciseId,
    required bool isReplacing,
  }) async {
    final exercise = widget.ready.session!.exercises.firstWhere(
      (exercise) => exercise.id == workoutExerciseId,
    );
    if (!exercise.hasCompletionMarks) return true;

    final strings = AppLocalizations.of(context)!;
    final action = isReplacing
        ? strings.activeWorkoutReplaceExercise
        : strings.activeWorkoutRemoveExercise;
    return AppDialog.confirm(
      context: context,
      title: action,
      message: strings.activeWorkoutLosePerformance,
      cancelLabel: strings.activeWorkoutCancel,
      confirmLabel: action,
    );
  }

  Future<void> _editSetValue({
    required WorkoutSessionExercise exercise,
    required WorkoutSet set,
    required PlannedSetField field,
  }) {
    return _editPerformanceValue(
      trackingType: exercise.trackingType,
      field: field,
      currentValue: set.valueFor(field),
      saveValue: ({required cubit, required workoutId, required value}) =>
          cubit.editSetValue(
            workoutId: workoutId,
            workoutExerciseId: exercise.id,
            setId: set.id,
            field: field,
            value: value,
          ),
    );
  }

  Future<void> _editDropValue({
    required WorkoutSessionExercise exercise,
    required String setId,
    required WorkoutDrop drop,
    required PlannedSetField field,
  }) {
    return _editPerformanceValue(
      trackingType: exercise.trackingType,
      field: field,
      currentValue: drop.valueFor(field),
      saveValue: ({required cubit, required workoutId, required value}) =>
          cubit.editDropValue(
            workoutId: workoutId,
            workoutExerciseId: exercise.id,
            setId: setId,
            dropId: drop.id,
            field: field,
            value: value,
          ),
    );
  }

  Future<void> _editPerformanceValue({
    required ExerciseTrackingType trackingType,
    required PlannedSetField field,
    required num currentValue,
    required Future<bool> Function({
      required ActiveWorkoutCubit cubit,
      required String workoutId,
      required num value,
    })
    saveValue,
  }) async {
    if (!_canEdit) return;
    final cubit = context.read<ActiveWorkoutCubit>();
    final workoutId = widget.ready.session!.id;
    setState(() => _isOpeningEditor = true);
    try {
      if (!await _unfocusName() || !mounted) return;
      final value = await showWorkoutSetValueSheet(
        context: context,
        field: field,
        trackingType: trackingType,
        label: setFieldLabel(
          strings: AppLocalizations.of(context)!,
          trackingType: trackingType,
          field: field,
        ),
        value: currentValue,
      );
      if (value == null ||
          !mounted ||
          cubit.isClosed ||
          widget.ready.session?.id != workoutId) {
        return;
      }
      final saved = await saveValue(
        cubit: cubit,
        workoutId: workoutId,
        value: value,
      );
      await _showFailureIfNeeded(saved);
    } finally {
      if (mounted) setState(() => _isOpeningEditor = false);
    }
  }

  Future<void> _toggleSetCompletion({
    required String workoutExerciseId,
    required String setId,
  }) async {
    if (!_canEdit) return;
    final cubit = context.read<ActiveWorkoutCubit>();
    final workoutId = widget.ready.session!.id;
    setState(() => _isOpeningEditor = true);
    try {
      if (!await _unfocusName() ||
          !mounted ||
          cubit.isClosed ||
          widget.ready.session?.id != workoutId) {
        return;
      }
      final saved = await cubit.toggleSetCompletion(
        workoutId: workoutId,
        workoutExerciseId: workoutExerciseId,
        setId: setId,
      );
      await _showFailureIfNeeded(saved);
    } finally {
      if (mounted) setState(() => _isOpeningEditor = false);
    }
  }

  Future<void> _addSet(String workoutExerciseId) async {
    if (!_canEdit) return;
    final cubit = context.read<ActiveWorkoutCubit>();
    final workoutId = widget.ready.session!.id;
    setState(() => _isOpeningEditor = true);
    try {
      if (!await _unfocusName() ||
          !mounted ||
          cubit.isClosed ||
          widget.ready.session?.id != workoutId) {
        return;
      }
      final saved = await cubit.addSet(
        workoutId: workoutId,
        workoutExerciseId: workoutExerciseId,
      );
      await _showFailureIfNeeded(saved);
    } finally {
      if (mounted) setState(() => _isOpeningEditor = false);
    }
  }

  Future<void> _removeSet({
    required String workoutExerciseId,
    required String setId,
  }) async {
    if (!_canEdit) return;
    final cubit = context.read<ActiveWorkoutCubit>();
    final workoutId = widget.ready.session!.id;
    setState(() => _isOpeningEditor = true);
    try {
      if (!await _unfocusName() ||
          !mounted ||
          cubit.isClosed ||
          widget.ready.session?.id != workoutId) {
        return;
      }
      final saved = await cubit.removeSet(
        workoutId: workoutId,
        workoutExerciseId: workoutExerciseId,
        setId: setId,
      );
      await _showFailureIfNeeded(saved);
    } finally {
      if (mounted) setState(() => _isOpeningEditor = false);
    }
  }

  Future<bool> _editSuperset({
    required ActiveWorkoutCubit cubit,
    required String workoutId,
    required WorkoutSessionExercise exercise,
    required Map<int, Color> supersetColors,
  }) async {
    if (exercise.supersetId != null) {
      return cubit.removeFromSuperset(
        workoutId: workoutId,
        workoutExerciseId: exercise.id,
      );
    }

    final targetId = await showWorkoutSupersetTarget(
      context: context,
      exercises: widget.ready.session!.exercises,
      sourceWorkoutExerciseId: exercise.id,
      supersetColors: supersetColors,
    );
    if (targetId == null ||
        !_isCurrentWorkout(cubit: cubit, workoutId: workoutId)) {
      return true;
    }

    return cubit.addToSuperset(
      workoutId: workoutId,
      workoutExerciseId: exercise.id,
      targetWorkoutExerciseId: targetId,
    );
  }

  bool _isCurrentWorkout({
    required ActiveWorkoutCubit cubit,
    required String workoutId,
  }) {
    if (!mounted ||
        cubit.isClosed ||
        !identical(context.read<ActiveWorkoutCubit>(), cubit)) {
      return false;
    }

    final ready = cubit.state;
    return ready is WorkoutReady && ready.session?.id == workoutId;
  }

  Future<void> _saveExerciseEdit(
    Future<bool> Function({
      required ActiveWorkoutCubit cubit,
      required String workoutId,
    })
    save,
  ) async {
    if (!_canEdit) return;
    final cubit = context.read<ActiveWorkoutCubit>();
    final workoutId = widget.ready.session!.id;
    setState(() => _isOpeningEditor = true);
    try {
      if (!await _unfocusName() ||
          !_isCurrentWorkout(cubit: cubit, workoutId: workoutId)) {
        return;
      }
      final saved = await save(cubit: cubit, workoutId: workoutId);
      await _showFailureIfNeeded(saved);
    } finally {
      if (mounted) setState(() => _isOpeningEditor = false);
    }
  }

  Future<void> _removeNote({required String workoutExerciseId}) async {
    if (!_canEdit) return;
    setState(() => _isOpeningEditor = true);
    try {
      if (!await _unfocusName() || !mounted) return;
      final saved = await context
          .read<ActiveWorkoutCubit>()
          .updatePerformanceNote(
            workoutId: widget.ready.session!.id,
            workoutExerciseId: workoutExerciseId,
            note: null,
          );
      await _showFailureIfNeeded(saved);
    } finally {
      if (mounted) setState(() => _isOpeningEditor = false);
    }
  }

  Future<void> _editNote(WorkoutSessionExercise exercise) async {
    if (!_canEdit) return;
    setState(() => _isOpeningEditor = true);
    try {
      if (!await _unfocusName()) return;
      if (!mounted) return;
      await showWorkoutPerformanceNote(
        context: context,
        workoutId: widget.ready.session!.id,
        exercise: exercise,
      );
    } finally {
      if (mounted) setState(() => _isOpeningEditor = false);
    }
  }

  Future<void> _enterReordering() async {
    if (!_canEdit || widget.ready.session!.exercises.length < 2) return;
    setState(() => _isOpeningEditor = true);
    try {
      if (!await _unfocusName()) return;
      if (!mounted) return;
      setState(() => _reorderDraft = [...widget.ready.session!.exercises]);
    } finally {
      if (mounted) setState(() => _isOpeningEditor = false);
    }
  }

  void _moveExercise(int fromIndex, int toIndex) {
    if (_isFinishingOrder) return;
    setState(() {
      final exercise = _reorderDraft!.removeAt(fromIndex);
      _reorderDraft!.insert(toIndex, exercise);
    });
  }

  Future<void> _finishReordering() async {
    if (_isFinishingOrder || !_canEdit) return;
    final draftIds = _reorderDraft!.map((exercise) => exercise.id).toList();
    final session = widget.ready.session!;
    final storedIds = session.exercises.map((exercise) => exercise.id).toList();
    if (listEquals(draftIds, storedIds)) {
      setState(() => _reorderDraft = null);
      return;
    }
    setState(() => _isFinishingOrder = true);
    final saved = await context.read<ActiveWorkoutCubit>().reorderExercises(
      workoutId: session.id,
      workoutExerciseIds: draftIds,
    );
    if (!mounted) return;
    setState(() {
      _isFinishingOrder = false;
      if (saved) _reorderDraft = null;
    });
    await _showFailureIfNeeded(saved);
  }

  Future<void> _showFailureIfNeeded(bool saved) async {
    if (saved || !mounted || ModalRoute.of(context)?.isCurrent != true) return;
    final strings = AppLocalizations.of(context)!;
    await AppDialog.alert(
      context: context,
      title: strings.activeWorkoutSaveFailed,
      closeLabel: strings.activeWorkoutClose,
    );
  }

  Widget _buildReorderList({
    required List<WorkoutSessionExercise> exercises,
    required String handleLabel,
    required Map<int, Color> supersetColors,
  }) {
    return AppReorderableSliverList(
      itemCount: exercises.length,
      handleLabel: handleLabel,
      onReorder: _moveExercise,
      itemBuilder: (context, index, handle) {
        final exercise = exercises[index];
        return _WorkoutReorderCard(
          key: ValueKey(exercise.id),
          exercise: exercise,
          handle: handle,
          supersetColor: supersetColors[exercise.supersetId],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final session = widget.ready.session!;
    final draft = _reorderDraft;
    final supersetIds = session.exercises.map(
      (exercise) => exercise.supersetId,
    );
    final supersetColors = AppSupersetBadge.colorsFor(
      supersetIds: supersetIds.nonNulls,
      brightness: Theme.of(context).brightness,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (draft != null)
          FilledButton(
            onPressed: _canEdit && !_isFinishingOrder
                ? _finishReordering
                : null,
            child: Text(strings.activeWorkoutDone),
          ),
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Offstage(
                  offstage: draft != null,
                  child: WorkoutNameField(
                    key: ValueKey(session.id),
                    session: session,
                    isWriting: widget.ready.writing != null,
                  ),
                ),
              ),
              if (draft != null)
                _buildReorderList(
                  exercises: draft,
                  handleLabel: strings.activeWorkoutReorder,
                  supersetColors: supersetColors,
                )
              else ...[
                SliverToBoxAdapter(
                  child: WorkoutProgressCard(session: session),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppSpacing.sectionGap),
                ),
                if (session.exercises.isEmpty)
                  SliverToBoxAdapter(
                    child: Text(
                      strings.activeWorkoutEmpty,
                      textAlign: TextAlign.center,
                      style: context.appTypography.supportingBody,
                    ),
                  ),
                SliverList.builder(
                  itemCount: session.exercises.length,
                  itemBuilder: (context, index) {
                    final exercise = session.exercises[index];
                    final canChangeSuperset =
                        exercise.supersetId != null ||
                        session.exercises.length > 1;
                    return WorkoutExerciseCard(
                      key: ValueKey(exercise.id),
                      exercise: exercise,
                      isCollapsed: widget.ready.collapsedExerciseIds.contains(
                        exercise.id,
                      ),
                      canEdit: _canEdit,
                      onToggle: () =>
                          context.read<ActiveWorkoutCubit>().toggleCollapsed(
                            workoutId: session.id,
                            workoutExerciseId: exercise.id,
                          ),
                      onReplace: () =>
                          _pickExercises(workoutExerciseId: exercise.id),
                      onRemove: () => _removeExercise(exercise.id),
                      onReorder: session.exercises.length > 1
                          ? _enterReordering
                          : null,
                      supersetColor: supersetColors[exercise.supersetId],
                      onSupersetAction: canChangeSuperset
                          ? () => _saveExerciseEdit(
                              ({required cubit, required workoutId}) =>
                                  _editSuperset(
                                    cubit: cubit,
                                    workoutId: workoutId,
                                    exercise: exercise,
                                    supersetColors: supersetColors,
                                  ),
                            )
                          : null,
                      onEditNote: () => _editNote(exercise),
                      onRemoveNote: () =>
                          _removeNote(workoutExerciseId: exercise.id),
                      onAddSet: () => _addSet(exercise.id),
                      onEditValue: ({required set, required field}) =>
                          _editSetValue(
                            exercise: exercise,
                            set: set,
                            field: field,
                          ),
                      onToggleCompletion: (setId) => _toggleSetCompletion(
                        workoutExerciseId: exercise.id,
                        setId: setId,
                      ),
                      onRemoveSet: (setId) => _removeSet(
                        workoutExerciseId: exercise.id,
                        setId: setId,
                      ),
                      onAddDrop: (setId) => _saveExerciseEdit(
                        ({required cubit, required workoutId}) => cubit.addDrop(
                          workoutId: workoutId,
                          workoutExerciseId: exercise.id,
                          setId: setId,
                        ),
                      ),
                      onEditDropValue:
                          ({required setId, required drop, required field}) =>
                              _editDropValue(
                                exercise: exercise,
                                setId: setId,
                                drop: drop,
                                field: field,
                              ),
                      onToggleDropCompletion:
                          ({required setId, required dropId}) =>
                              _saveExerciseEdit(
                                ({required cubit, required workoutId}) =>
                                    cubit.toggleDropCompletion(
                                      workoutId: workoutId,
                                      workoutExerciseId: exercise.id,
                                      setId: setId,
                                      dropId: dropId,
                                    ),
                              ),
                      onRemoveDrop: ({required setId, required dropId}) =>
                          _saveExerciseEdit(
                            ({required cubit, required workoutId}) =>
                                cubit.removeDrop(
                                  workoutId: workoutId,
                                  workoutExerciseId: exercise.id,
                                  setId: setId,
                                  dropId: dropId,
                                ),
                          ),
                    );
                  },
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sectionGap),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _canEdit ? () => _pickExercises() : null,
                          icon: const Icon(Icons.add),
                          label: Text(strings.activeWorkoutAddExercise),
                        ),
                        const SizedBox(height: AppSpacing.sectionGap),
                        TextButton(
                          onPressed: _canEdit
                              ? () => confirmDiscardWorkout(
                                  context: context,
                                  workoutId: session.id,
                                )
                              : null,
                          style: TextButton.styleFrom(
                            foregroundColor: Theme.of(context)
                                .colorScheme
                                .error,
                          ),
                          child: Text(strings.activeWorkoutDiscard),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _WorkoutReorderCard extends StatelessWidget {
  const _WorkoutReorderCard({
    required this.exercise,
    required this.handle,
    required this.supersetColor,
    super.key,
  });

  final WorkoutSessionExercise exercise;
  final Widget handle;
  final Color? supersetColor;

  @override
  Widget build(BuildContext context) {
    final supersetColor = this.supersetColor;
    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.compactItemGap,
      children: [
        Text(
          exercise.displayName(Localizations.localeOf(context).languageCode),
          style: context.appTypography.catalogCardTitle,
        ),
        if (supersetColor != null) AppSupersetBadge(color: supersetColor),
      ],
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.relatedItemGap),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final useStackedCard =
                constraints.maxWidth < 320 ||
                AppTextScaleValue.isLargeOrHigher(context);
            final thumbnail = useStackedCard
                ? AppExerciseThumbnail(
                    imageRef: exercise.imageRef,
                    availableWidth: constraints.maxWidth,
                  )
                : AppExerciseThumbnail.compact(
                    imageRef: exercise.imageRef,
                    availableWidth: constraints.maxWidth,
                  );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.compactItemGap,
              children: [
                if (useStackedCard) name,
                Row(
                  spacing: AppSpacing.relatedItemGap,
                  children: [
                    thumbnail,
                    if (useStackedCard)
                      const Spacer()
                    else
                      Expanded(child: name),
                    handle,
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
