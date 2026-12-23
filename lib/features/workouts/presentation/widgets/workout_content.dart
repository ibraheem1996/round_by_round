import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/widgets/app_dialog.dart';
import '../../../../shared/widgets/app_exercise_thumbnail.dart';
import '../../../../shared/widgets/app_reorderable_sliver_list.dart';
import '../../domain/workout_session_exercise.dart';
import '../cubit/active_workout_cubit.dart';
import '../cubit/active_workout_state.dart';
import '../discard_workout.dart';
import 'workout_exercise_card.dart';
import 'workout_name_field.dart';
import 'workout_performance_note_sheet.dart';

class WorkoutContent extends StatefulWidget {
  const WorkoutContent({
    required this.ready,
    required this.onPickExercise,
    super.key,
  });

  final WorkoutReady ready;
  final Future<List<String>?> Function({required bool isReplacing})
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
      final selected = await widget.onPickExercise(
        isReplacing: workoutExerciseId != null,
      );
      if (!mounted || cubit.isClosed || selected == null || selected.isEmpty) {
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
      final saved = await context.read<ActiveWorkoutCubit>().removeExercise(
        workoutId: widget.ready.session!.id,
        workoutExerciseId: workoutExerciseId,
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

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final session = widget.ready.session!;
    final draft = _reorderDraft;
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
                AppReorderableSliverList(
                  itemCount: draft.length,
                  handleLabel: strings.activeWorkoutReorder,
                  onReorder: _moveExercise,
                  itemBuilder: (context, index, handle) {
                    final exercise = draft[index];
                    return Card(
                      key: ValueKey(exercise.id),
                      child: Padding(
                        padding: const EdgeInsets.all(
                          AppSpacing.relatedItemGap,
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return Row(
                              children: [
                                AppExerciseThumbnail.compact(
                                  imageRef: exercise.imageRef,
                                  availableWidth: constraints.maxWidth,
                                ),
                                const SizedBox(
                                  width: AppSpacing.relatedItemGap,
                                ),
                                Expanded(
                                  child: Text(
                                    exercise.displayName(
                                      Localizations.localeOf(context)
                                          .languageCode,
                                    ),
                                    style:
                                        context.appTypography.catalogCardTitle,
                                  ),
                                ),
                                handle,
                              ],
                            );
                          },
                        ),
                      ),
                    );
                  },
                )
              else ...[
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
                      onEditNote: () => _editNote(exercise),
                      onAddSet: () => _addSet(exercise.id),
                      onRemoveSet: (setId) => _removeSet(
                        workoutExerciseId: exercise.id,
                        setId: setId,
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
