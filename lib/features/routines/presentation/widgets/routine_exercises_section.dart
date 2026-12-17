import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_icon_sizes.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/design_system/app_text_scale_limits.dart';
import '../../../../shared/widgets/app_exercise_thumbnail.dart';
import '../../../../shared/widgets/app_page_frame.dart';
import '../../../../shared/widgets/app_reorderable_sliver_list.dart';
import '../../../../shared/widgets/app_superset_badge.dart';
import '../../../exercises/domain/exercise_definition.dart';
import '../../domain/routine.dart';
import '../cubit/routine_editor_cubit.dart';
import 'routine_planned_set_row.dart';

class RoutineExercisesSection extends StatelessWidget {
  const RoutineExercisesSection({
    required this.exercises,
    required this.exerciseDefinitions,
    required this.isSaving,
    required this.isReordering,
    required this.collapsedExerciseIds,
    required this.onReplace,
    required this.onRemove,
    required this.onEnterReordering,
    required this.onToggleCollapsed,
    super.key,
  });

  final List<PlannedExercise> exercises;
  final Map<String, ExerciseDefinition> exerciseDefinitions;
  final bool isSaving;
  final bool isReordering;
  final Set<String> collapsedExerciseIds;
  final ValueChanged<String> onReplace;
  final ValueChanged<String> onRemove;
  final VoidCallback onEnterReordering;
  final ValueChanged<String> onToggleCollapsed;

  Future<void> _chooseSupersetExercise({
    required BuildContext context,
    required RoutineEditorCubit editor,
    required String exerciseId,
    required Map<int, Color> supersetColors,
  }) async {
    final candidates = [
      for (final exercise in exercises)
        if (exercise.exerciseId != exerciseId) exercise,
    ];
    final targetExerciseId = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final strings = AppLocalizations.of(sheetContext)!;
        final languageCode = Localizations.localeOf(sheetContext).languageCode;
        return FractionallySizedBox(
          heightFactor: 0.75,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: AppTextScaleLimits.bottomSheet,
            child: AppPageFrame(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return ListView.builder(
                    itemCount: candidates.length,
                    itemBuilder: (context, index) {
                      final candidate = candidates[index];
                      final definition =
                          exerciseDefinitions[candidate.exerciseId];
                      final color = supersetColors[candidate.supersetId];
                      return ListTile(
                        leading: AppExerciseThumbnail.compact(
                          imageRef: definition?.imageRef,
                          availableWidth: constraints.maxWidth,
                        ),
                        title: Text(
                          definition?.displayName(languageCode) ??
                              strings.routineExerciseUnavailable,
                        ),
                        subtitle: color == null
                            ? null
                            : Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: AppSupersetBadge(color: color),
                              ),
                        onTap: () =>
                            Navigator.pop(sheetContext, candidate.exerciseId),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
    if (!context.mounted || targetExerciseId == null) return;

    editor.addToSuperset(
      exerciseId: exerciseId,
      targetExerciseId: targetExerciseId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final editor = context.read<RoutineEditorCubit>();
    final colors = Theme.of(context).colorScheme;
    final supersetColors = AppSupersetBadge.colorsFor(
      supersetIds: exercises.map((exercise) => exercise.supersetId).nonNulls,
      brightness: colors.brightness,
    );
    if (isReordering) {
      return AppReorderableSliverList(
        itemCount: exercises.length,
        handleLabel: strings.routineReorderExercise,
        onReorder: (fromIndex, toIndex) {
          editor.moveExercise(fromIndex: fromIndex, toIndex: toIndex);
        },
        itemBuilder: (context, index, handle) {
          final exercise = exercises[index];
          return _ExerciseCard(
            key: ValueKey(exercise.exerciseId),
            exercise: exercise,
            definition: exerciseDefinitions[exercise.exerciseId],
            supersetColor: supersetColors[exercise.supersetId],
            reorderHandle: handle,
          );
        },
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.sectionGap,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.relatedItemGap,
              children: [
                Text(
                  strings.routineExercisesTitle,
                  style: context.appTypography.routineSectionTitle,
                ),
                if (exercises.isNotEmpty)
                  MediaQuery.withClampedTextScaling(
                    maxScaleFactor: AppTextScaleLimits.compactButton,
                    child: OutlinedButton.icon(
                      onPressed: isSaving ? null : onEnterReordering,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(
                          kMinInteractiveDimension,
                        ),
                        foregroundColor: colors.onSurfaceVariant,
                      ),
                      icon: Icon(
                        Icons.reorder,
                        color: isSaving ? null : colors.primary,
                        size: AppIconSizes.compactControl(context),
                        applyTextScaling: false,
                      ),
                      label: Text(strings.routineReorderExercises),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (exercises.isEmpty)
          SliverToBoxAdapter(child: Text(strings.routineExercisesEmpty))
        else
          SliverList.builder(
            itemCount: exercises.length,
            itemBuilder: (context, index) {
              final exercise = exercises[index];
              final exerciseId = exercise.exerciseId;
              return _ExerciseCard(
                key: ValueKey(exerciseId),
                exercise: exercise,
                definition: exerciseDefinitions[exerciseId],
                isSaving: isSaving,
                isCollapsed: collapsedExerciseIds.contains(exerciseId),
                onLongPressName: isSaving ? null : onEnterReordering,
                onToggleCollapsed: () => onToggleCollapsed(exerciseId),
                onReplace: () => onReplace(exerciseId),
                onRemove: () => onRemove(exerciseId),
                supersetColor: supersetColors[exercise.supersetId],
                onSupersetAction: switch (exercise.supersetId) {
                  _? => () => editor.removeFromSuperset(exerciseId),
                  null when exercises.length > 1 =>
                    () => _chooseSupersetExercise(
                      context: context,
                      editor: editor,
                      exerciseId: exerciseId,
                      supersetColors: supersetColors,
                    ),
                  null => null,
                },
              );
            },
          ),
      ],
    );
  }
}

enum _ExerciseAction { replace, remove, superset }

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.definition,
    this.reorderHandle,
    this.supersetColor,
    this.onSupersetAction,
    this.isSaving = false,
    this.isCollapsed = false,
    this.onLongPressName,
    this.onToggleCollapsed,
    this.onReplace,
    this.onRemove,
    super.key,
  });

  final PlannedExercise exercise;
  final ExerciseDefinition? definition;
  final Widget? reorderHandle;
  final Color? supersetColor;
  final VoidCallback? onSupersetAction;
  final bool isSaving;
  final bool isCollapsed;
  final VoidCallback? onLongPressName;
  final VoidCallback? onToggleCollapsed;
  final VoidCallback? onReplace;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final languageCode = Localizations.localeOf(context).languageCode;
    final definition = this.definition;
    final name =
        definition?.displayName(languageCode) ??
        strings.routineExerciseUnavailable;
    final trackingType = definition?.trackingType;
    final canShowSets = reorderHandle == null && trackingType != null;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppTextScaleLimits.contentCard,
      child: Card(
        margin: const EdgeInsets.only(bottom: AppSpacing.relatedItemGap),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.relatedItemGap),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.compactItemGap,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  return Row(
                    spacing: AppSpacing.relatedItemGap,
                    children: [
                      AppExerciseThumbnail.compact(
                        imageRef: definition?.imageRef,
                        availableWidth: constraints.maxWidth,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.compactItemGap,
                          children: [
                            InkWell(
                              onLongPress: onLongPressName,
                              child: Text(
                                name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ),
                            if (supersetColor case final color?)
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: AppSupersetBadge(color: color),
                              ),
                          ],
                        ),
                      ),
                      if (reorderHandle case final handle?)
                        handle
                      else if (canShowSets)
                        IconButton(
                          style: IconButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          tooltip: isCollapsed
                              ? strings.routineExpandExercise
                              : strings.routineCollapseExercise,
                          color: colors.onSurfaceVariant,
                          iconSize: AppIconSizes.compactControl(context),
                          onPressed: isSaving ? null : onToggleCollapsed,
                          icon: Icon(
                            isCollapsed ? Icons.unfold_more : Icons.unfold_less,
                            applyTextScaling: false,
                          ),
                        ),
                    ],
                  );
                },
              ),
              if (reorderHandle == null)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: PopupMenuButton<_ExerciseAction>(
                    style: IconButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    enabled: !isSaving,
                    iconColor: colors.onSurfaceVariant,
                    icon: Icon(
                      Icons.more_vert,
                      size: AppIconSizes.compactControl(context),
                      applyTextScaling: false,
                    ),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: _ExerciseAction.replace,
                        child: Text(strings.routineReplaceExercise),
                      ),
                      PopupMenuItem(
                        value: _ExerciseAction.remove,
                        child: Text(strings.routineRemoveExercise),
                      ),
                      if (onSupersetAction != null)
                        PopupMenuItem(
                          value: _ExerciseAction.superset,
                          child: Text(
                            exercise.supersetId == null
                                ? strings.routineAddToSuperset
                                : strings.routineRemoveFromSuperset,
                          ),
                        ),
                    ],
                    onSelected: (action) {
                      switch (action) {
                        case _ExerciseAction.replace:
                          onReplace?.call();
                        case _ExerciseAction.remove:
                          onRemove?.call();
                        case _ExerciseAction.superset:
                          onSupersetAction?.call();
                      }
                    },
                  ),
                ),
              if (canShowSets && !isCollapsed) ...[
                if (exercise.sets.isNotEmpty)
                  RoutinePlannedSetHeader(trackingType: trackingType),
                for (final (index, set) in exercise.sets.indexed) ...[
                  RoutinePlannedSetRow(
                    key: ValueKey(set.setId),
                    trackingType: trackingType,
                    readValue: set.valueFor,
                    position: index + 1,
                    isSaving: isSaving,
                    onValueChanged: (field, value) {
                      context.read<RoutineEditorCubit>().changeSetValue(
                        exerciseId: exercise.exerciseId,
                        setId: set.setId,
                        field: field,
                        value: value,
                      );
                    },
                    onRemove: () {
                      context.read<RoutineEditorCubit>().removeSet(
                        exerciseId: exercise.exerciseId,
                        setId: set.setId,
                      );
                    },
                    onAddDrop: () {
                      context.read<RoutineEditorCubit>().addDrop(
                        exerciseId: exercise.exerciseId,
                        setId: set.setId,
                      );
                    },
                  ),
                  if (set.drops.isNotEmpty)
                    Container(
                      key: ValueKey((set.setId, 'drops')),
                      margin: const EdgeInsetsDirectional.only(
                        start: AppSpacing.sectionGap,
                      ),
                      padding: const EdgeInsetsDirectional.only(
                        start: AppSpacing.relatedItemGap,
                      ),
                      foregroundDecoration: BoxDecoration(
                        border: BorderDirectional(
                          start: BorderSide(color: colors.primary, width: 2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.compactItemGap,
                        children: [
                          for (final (dropIndex, drop) in set.drops.indexed)
                            RoutinePlannedSetRow(
                              key: ValueKey(drop.dropId),
                              trackingType: trackingType,
                              readValue: drop.valueFor,
                              position: dropIndex + 1,
                              isSaving: isSaving,
                              onValueChanged: (field, value) {
                                context
                                    .read<RoutineEditorCubit>()
                                    .changeSetValue(
                                      exerciseId: exercise.exerciseId,
                                      setId: set.setId,
                                      dropId: drop.dropId,
                                      field: field,
                                      value: value,
                                    );
                              },
                              onRemove: () {
                                context.read<RoutineEditorCubit>().removeDrop(
                                  exerciseId: exercise.exerciseId,
                                  setId: set.setId,
                                  dropId: drop.dropId,
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                ],
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: AppTextScaleLimits.compactButton,
                  child: FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.surfaceContainer,
                      foregroundColor: colors.onSurface,
                    ),
                    onPressed: isSaving
                        ? null
                        : () {
                            context.read<RoutineEditorCubit>().addSet(
                              exerciseId: exercise.exerciseId,
                              trackingType: trackingType,
                            );
                          },
                    icon: Icon(
                      Icons.add,
                      size: AppIconSizes.compactControl(context),
                      applyTextScaling: false,
                      color: isSaving ? null : colors.primary,
                    ),
                    label: Text(strings.routineAddSet),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
