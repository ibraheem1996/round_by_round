import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_radius.dart';
import '../../../../shared/design_system/app_responsive_value.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/design_system/app_text_scale_limits.dart';
import '../../../../shared/widgets/app_reorderable_sliver_list.dart';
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
    required this.onAdd,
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
  final VoidCallback onAdd;
  final ValueChanged<String> onReplace;
  final ValueChanged<String> onRemove;
  final VoidCallback onEnterReordering;
  final ValueChanged<String> onToggleCollapsed;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final editor = context.read<RoutineEditorCubit>();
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
            handle: handle,
            isReordering: true,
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
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.relatedItemGap,
              children: [
                Text(
                  strings.routineExercisesTitle,
                  style: context.appTypography.routineSectionTitle,
                ),
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: AppTextScaleLimits.compactButton,
                  child: Wrap(
                    spacing: AppSpacing.relatedItemGap,
                    runSpacing: AppSpacing.compactItemGap,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: isSaving ? null : onAdd,
                        icon: const Icon(Icons.add),
                        label: Text(strings.routineAddExercise),
                      ),
                      if (exercises.isNotEmpty)
                        OutlinedButton.icon(
                          onPressed: isSaving ? null : onEnterReordering,
                          icon: const Icon(Icons.reorder),
                          label: Text(strings.routineReorderExercises),
                        ),
                    ],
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
                handle: IconButton(
                  onPressed: isSaving ? null : onEnterReordering,
                  tooltip: strings.routineReorderExercise,
                  icon: const Icon(Icons.drag_handle),
                ),
                isReordering: false,
                isSaving: isSaving,
                isCollapsed: collapsedExerciseIds.contains(exerciseId),
                onLongPressName: isSaving ? null : onEnterReordering,
                onToggleCollapsed: () => onToggleCollapsed(exerciseId),
                onReplace: () => onReplace(exerciseId),
                onRemove: () => onRemove(exerciseId),
              );
            },
          ),
      ],
    );
  }
}

enum _ExerciseAction { replace, remove }

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.definition,
    required this.handle,
    required this.isReordering,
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
  final Widget handle;
  final bool isReordering;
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
    final imageRef = definition?.imageRef;
    final thumbnailSize = AppResponsiveValue.resolve<double>(
      context,
      compact: 48,
      medium: 52,
      expanded: 56,
    );
    const placeholder = Center(child: Icon(Icons.fitness_center));

    final header = Row(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.all(
            Radius.circular(AppRadius.thumbnailRadius),
          ),
          child: SizedBox.square(
            dimension: thumbnailSize,
            child: ColoredBox(
              color: colors.surfaceContainerHighest,
              child: imageRef == null
                  ? placeholder
                  : Image.asset(
                      imageRef,
                      fit: BoxFit.cover,
                      cacheWidth:
                          (thumbnailSize *
                                  MediaQuery.devicePixelRatioOf(context))
                              .ceil(),
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) => placeholder,
                    ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.relatedItemGap),
        Expanded(
          child: InkWell(
            onLongPress: onLongPressName,
            child: Text(name, style: context.appTypography.catalogCardTitle),
          ),
        ),
        handle,
      ],
    );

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
              header,
              if (!isReordering)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        switch (trackingType) {
                          ExerciseTrackingType.weightReps =>
                            strings.trackingWeightReps,
                          ExerciseTrackingType.repsOnly =>
                            strings.trackingRepsOnly,
                          ExerciseTrackingType.bodyweightAddedReps =>
                            strings.trackingBodyweightAdded,
                          ExerciseTrackingType.assistedReps =>
                            strings.trackingAssisted,
                          ExerciseTrackingType.durationOptionalWeight =>
                            strings.trackingDurationOptionalWeight,
                          ExerciseTrackingType.duration =>
                            strings.trackingDuration,
                          ExerciseTrackingType.durationDistance =>
                            strings.trackingDurationDistance,
                          null => '',
                        },
                        style: context.appTypography.supportingBody.copyWith(
                          color: colors.primary,
                        ),
                      ),
                    ),
                    if (trackingType != null &&
                        trackingType.resistanceFields.isNotEmpty)
                      IconButton(
                        tooltip: isCollapsed
                            ? strings.routineExpandExercise
                            : strings.routineCollapseExercise,
                        onPressed: isSaving ? null : onToggleCollapsed,
                        icon: Icon(
                          isCollapsed ? Icons.expand_more : Icons.expand_less,
                        ),
                      ),
                    PopupMenuButton<_ExerciseAction>(
                      enabled: !isSaving,
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: _ExerciseAction.replace,
                          child: Text(strings.routineReplaceExercise),
                        ),
                        PopupMenuItem(
                          value: _ExerciseAction.remove,
                          child: Text(strings.routineRemoveExercise),
                        ),
                      ],
                      onSelected: (action) {
                        switch (action) {
                          case _ExerciseAction.replace:
                            onReplace?.call();
                          case _ExerciseAction.remove:
                            onRemove?.call();
                        }
                      },
                    ),
                  ],
                ),
              if (!isReordering &&
                  !isCollapsed &&
                  trackingType != null &&
                  trackingType.resistanceFields.isNotEmpty) ...[
                for (final (index, set) in exercise.sets.indexed)
                  RoutinePlannedSetRow(
                    key: ValueKey(set.setId),
                    exerciseId: exercise.exerciseId,
                    trackingType: trackingType,
                    set: set,
                    position: index + 1,
                    isSaving: isSaving,
                  ),
                FilledButton.tonalIcon(
                  onPressed: isSaving
                      ? null
                      : () {
                          context.read<RoutineEditorCubit>().addSet(
                            exerciseId: exercise.exerciseId,
                            trackingType: trackingType,
                          );
                        },
                  icon: const Icon(Icons.add),
                  label: Text(strings.routineAddSet),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
