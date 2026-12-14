import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/design_system/app_icon_sizes.dart';
import '../../../shared/design_system/app_radius.dart';
import '../../../shared/design_system/app_spacing.dart';
import '../../../shared/design_system/app_text_scale_limits.dart';
import '../../../shared/widgets/app_page_frame.dart';
import '../../exercises/domain/exercise_definition.dart';
import 'cubit/routine_editor_cubit.dart';
import 'cubit/routine_editor_state.dart';
import 'widgets/routine_exercises_section.dart';
import 'widgets/routine_name_field.dart';

class RoutineEditorPage extends StatefulWidget {
  const RoutineEditorPage({
    required this.exerciseDefinitions,
    required this.onPickExercise,
    super.key,
  });

  final Map<String, ExerciseDefinition> exerciseDefinitions;
  final Future<List<String>?> Function({
    required Set<String> excludedExerciseIds,
    required bool isReplacing,
  })
  onPickExercise;

  @override
  State<RoutineEditorPage> createState() => _RoutineEditorPageState();
}

class _RoutineEditorPageState extends State<RoutineEditorPage> {
  bool _confirmingExit = false;
  bool _pickingExercise = false;
  bool _isReordering = false;
  final _collapsedExerciseIds = <String>{};

  void _enterReordering() {
    FocusScope.of(context).unfocus();
    setState(() => _isReordering = true);
  }

  void _finishReordering() {
    setState(() => _isReordering = false);
  }

  void _toggleCollapsed(String exerciseId) {
    setState(() {
      if (!_collapsedExerciseIds.remove(exerciseId)) {
        _collapsedExerciseIds.add(exerciseId);
      }
    });
  }

  Future<void> _pickExercise({String? replacingExerciseId}) async {
    if (_pickingExercise ||
        _confirmingExit ||
        ModalRoute.isCurrentOf(context) != true) {
      return;
    }

    final editor = context.read<RoutineEditorCubit>();
    final draft = editor.state;
    if (draft is! RoutineEditing || editor.isSaving) return;

    _pickingExercise = true;
    try {
      FocusScope.of(context).unfocus();
      final selectedExerciseIds = await widget.onPickExercise(
        excludedExerciseIds: {
          for (final exercise in draft.draft.exercises) exercise.exerciseId,
        },
        isReplacing: replacingExerciseId != null,
      );
      if (!mounted ||
          ModalRoute.isCurrentOf(context) != true ||
          context.read<RoutineEditorCubit>() != editor ||
          editor.isSaving ||
          selectedExerciseIds == null) {
        return;
      }

      final trackingTypesByExerciseId = <String, ExerciseTrackingType>{};
      for (final exerciseId in selectedExerciseIds) {
        final definition = widget.exerciseDefinitions[exerciseId];
        if (definition == null) {
          final strings = AppLocalizations.of(context)!;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(strings.routineExerciseUnavailable)),
          );
          return;
        }
        trackingTypesByExerciseId[exerciseId] = definition.trackingType;
      }
      if (replacingExerciseId != null) {
        _collapsedExerciseIds.remove(replacingExerciseId);
      }
      editor.selectExercises(
        trackingTypesByExerciseId: trackingTypesByExerciseId,
        replacingExerciseId: replacingExerciseId,
      );
    } finally {
      _pickingExercise = false;
    }
  }

  Future<void> _requestExit() async {
    if (_isReordering) {
      _finishReordering();
      return;
    }
    final editor = context.read<RoutineEditorCubit>();
    if (_confirmingExit ||
        editor.isSaving ||
        ModalRoute.isCurrentOf(context) != true) {
      return;
    }
    if (!editor.hasUnsavedChanges) {
      Navigator.of(context).pop();
      return;
    }

    _confirmingExit = true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) {
        final strings = AppLocalizations.of(context)!;
        return AlertDialog(
          scrollable: true,
          title: Text(strings.routineDiscardTitle),
          content: Text(strings.routineDiscardConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(strings.routineKeepEditing),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(strings.routineDiscard),
            ),
          ],
        );
      },
    );
    _confirmingExit = false;
    if (mounted &&
        discard == true &&
        ModalRoute.isCurrentOf(context) == true &&
        !editor.isSaving) {
      Navigator.of(context).pop();
    }
  }

  void _submit() {
    if (_isReordering ||
        _confirmingExit ||
        ModalRoute.isCurrentOf(context) != true) {
      return;
    }
    context.read<RoutineEditorCubit>().save();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final editor = context.read<RoutineEditorCubit>();
    return BlocConsumer<RoutineEditorCubit, RoutineEditorState>(
      listenWhen: (_, current) =>
          current is RoutineEditing &&
          current.status == RoutineSaveStatus.saved,
      listener: (context, _) {
        if (ModalRoute.isCurrentOf(context) == true) {
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        final title = editor.routineId == null
            ? strings.routineCreate
            : strings.routineEdit;
        final isSaving = editor.isSaving;
        return PopScope(
          canPop: !_isReordering && !isSaving && !editor.hasUnsavedChanges,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _requestExit();
          },
          child: Scaffold(
            body: AppPageFrame(
              maxContentWidth: 600,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_isReordering)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppSpacing.relatedItemGap,
                      ),
                      child: FilledButton.icon(
                        onPressed: _finishReordering,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(
                            kMinInteractiveDimension,
                          ),
                        ),
                        icon: const Icon(Icons.check),
                        label: Text(strings.routineFinishReordering),
                      ),
                    ),
                  Expanded(
                    child: CustomScrollView(
                      slivers: [
                        if (!_isReordering) ...[
                          SliverToBoxAdapter(
                            child: OverflowBar(
                              alignment: MainAxisAlignment.spaceBetween,
                              overflowAlignment: OverflowBarAlignment.end,
                              spacing: AppSpacing.relatedItemGap,
                              overflowSpacing: AppSpacing.relatedItemGap,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      onPressed: isSaving ? null : _requestExit,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                      icon: const BackButtonIcon(),
                                      tooltip: MaterialLocalizations.of(context)
                                          .backButtonTooltip,
                                    ),
                                    Flexible(
                                      child: Text(
                                        title,
                                        style: context
                                            .appTypography
                                            .routeHeaderTitle,
                                      ),
                                    ),
                                  ],
                                ),
                                if (state is RoutineEditing)
                                  MediaQuery.withClampedTextScaling(
                                    maxScaleFactor:
                                        AppTextScaleLimits.compactButton,
                                    child: FilledButton.icon(
                                      onPressed: isSaving ? null : _submit,
                                      style: FilledButton.styleFrom(
                                        shape: const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(
                                              AppRadius.primaryButtonRadius,
                                            ),
                                          ),
                                        ),
                                      ),
                                      icon: Icon(
                                        Icons.check,
                                        size: AppIconSizes.buttonAction(
                                          context,
                                        ),
                                      ),
                                      label: Text(strings.routineSave),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SliverToBoxAdapter(
                            child: SizedBox(height: AppSpacing.sectionGap),
                          ),
                          SliverToBoxAdapter(
                            child: state.map<Widget>(
                              loading: (_) => const Center(
                                child: CircularProgressIndicator.adaptive(),
                              ),
                              loadFailed: (_) => _ReadIssue(
                                message: strings.routineLoadFailed,
                                onRetry: editor.load,
                              ),
                              unavailable: (_) => _ReadIssue(
                                message: strings.routineUnavailable,
                                onRetry: editor.load,
                              ),
                              editing: (draft) => Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: AppSpacing.relatedItemGap,
                                children: [
                                  RoutineNameField(
                                    draft: draft,
                                    onChanged: editor.changeName,
                                    onSubmitted: _submit,
                                  ),
                                  if (isSaving) const LinearProgressIndicator(),
                                  if (draft.status == RoutineSaveStatus.failed)
                                    Text(
                                      strings.routineSaveFailed,
                                      style: context
                                          .appTypography
                                          .supportingBody
                                          .copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .error,
                                          ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        if (state is RoutineEditing)
                          RoutineExercisesSection(
                            exercises: state.draft.exercises,
                            exerciseDefinitions: widget.exerciseDefinitions,
                            isSaving: isSaving,
                            isReordering: _isReordering,
                            collapsedExerciseIds: _collapsedExerciseIds,
                            onReplace: (exerciseId) =>
                                _pickExercise(replacingExerciseId: exerciseId),
                            onRemove: (exerciseId) {
                              _collapsedExerciseIds.remove(exerciseId);
                              editor.removeExercise(exerciseId);
                            },
                            onEnterReordering: _enterReordering,
                            onToggleCollapsed: _toggleCollapsed,
                          ),
                        if (!_isReordering && state is RoutineEditing)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.relatedItemGap,
                              ),
                              child: MediaQuery.withClampedTextScaling(
                                maxScaleFactor:
                                    AppTextScaleLimits.compactButton,
                                child: FilledButton.icon(
                                  onPressed: isSaving ? null : _pickExercise,
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size.fromHeight(
                                      kMinInteractiveDimension,
                                    ),
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(
                                          AppRadius.primaryButtonRadius,
                                        ),
                                      ),
                                    ),
                                  ),
                                  icon: Icon(
                                    Icons.add,
                                    size: AppIconSizes.buttonAction(context),
                                    applyTextScaling: false,
                                  ),
                                  label: Text(strings.routineAddExercise),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ReadIssue extends StatelessWidget {
  const _ReadIssue({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message, style: context.appTypography.supportingBody),
        TextButton(onPressed: onRetry, child: Text(strings.routineRetry)),
      ],
    );
  }
}
