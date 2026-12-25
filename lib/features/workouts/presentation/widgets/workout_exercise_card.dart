import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_icon_sizes.dart';
import '../../../../shared/design_system/app_radius.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/design_system/app_text_scale_limits.dart';
import '../../../../shared/design_system/app_text_scale_value.dart';
import '../../../../shared/widgets/app_exercise_thumbnail.dart';
import '../../../../shared/widgets/app_superset_badge.dart';
import '../../../../shared/widgets/app_swipe_action_row.dart';
import '../../../exercises/domain/exercise_definition.dart';
import '../../domain/workout_drop.dart';
import '../../domain/workout_session_exercise.dart';
import '../../domain/workout_set.dart';
import 'workout_sets_section.dart';

enum _ExerciseAction { replace, remove, reorder, note, superset }

class WorkoutExerciseCard extends StatelessWidget {
  const WorkoutExerciseCard({
    required this.exercise,
    required this.isCollapsed,
    required this.canEdit,
    required this.onToggle,
    required this.onReplace,
    required this.onRemove,
    required this.onReorder,
    required this.onEditNote,
    required this.onRemoveNote,
    required this.onAddSet,
    required this.onRemoveSet,
    required this.onEditValue,
    required this.onToggleCompletion,
    required this.onAddDrop,
    required this.onEditDropValue,
    required this.onToggleDropCompletion,
    required this.onRemoveDrop,
    this.supersetColor,
    this.onSupersetAction,
    super.key,
  });

  final WorkoutSessionExercise exercise;
  final Color? supersetColor;
  final VoidCallback? onSupersetAction;
  final bool isCollapsed;
  final bool canEdit;
  final VoidCallback onToggle;
  final VoidCallback onReplace;
  final VoidCallback onRemove;
  final VoidCallback? onReorder;
  final VoidCallback onEditNote;
  final VoidCallback onRemoveNote;
  final VoidCallback onAddSet;
  final ValueChanged<String> onRemoveSet;
  final void Function({required WorkoutSet set, required PlannedSetField field})
  onEditValue;
  final ValueChanged<String> onToggleCompletion;
  final ValueChanged<String> onAddDrop;
  final void Function({
    required String setId,
    required WorkoutDrop drop,
    required PlannedSetField field,
  })
  onEditDropValue;
  final void Function({required String setId, required String dropId})
  onToggleDropCompletion;
  final void Function({required String setId, required String dropId})
  onRemoveDrop;

  void _selectAction(_ExerciseAction action) {
    switch (action) {
      case _ExerciseAction.replace:
        onReplace();
      case _ExerciseAction.remove:
        onRemove();
      case _ExerciseAction.reorder:
        onReorder?.call();
      case _ExerciseAction.note:
        onEditNote();
      case _ExerciseAction.superset:
        onSupersetAction?.call();
    }
  }

  Widget _buildHeader(BuildContext context, BoxConstraints constraints) {
    final strings = AppLocalizations.of(context)!;

    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    final useStackedHeader =
        constraints.maxWidth < 320 ||
        AppTextScaleValue.isLargeOrHigher(context);

    final supersetColor = this.supersetColor;
    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.compactItemGap,
      children: [
        InkWell(
          onLongPress: canEdit ? onReorder : null,
          child: Text(
            exercise.displayName(Localizations.localeOf(context).languageCode),
            style: theme.textTheme.titleSmall,
          ),
        ),
        if (supersetColor != null) AppSupersetBadge(color: supersetColor),
      ],
    );

    final thumbnail = useStackedHeader
        ? AppExerciseThumbnail(
            imageRef: exercise.imageRef,
            availableWidth: constraints.maxWidth,
          )
        : AppExerciseThumbnail.compact(
            imageRef: exercise.imageRef,
            availableWidth: constraints.maxWidth,
          );

    final toggle = IconButton(
      tooltip: isCollapsed
          ? strings.routineExpandExercise
          : strings.routineCollapseExercise,
      color: colors.onSurfaceVariant,
      iconSize: AppIconSizes.compactControl(context),
      onPressed: canEdit ? onToggle : null,
      icon: Icon(
        isCollapsed ? Icons.unfold_more : Icons.unfold_less,
        applyTextScaling: false,
      ),
    );

    final actions = [
      if (exercise.isCompleted)
        Icon(
          Icons.check_circle,
          color: colors.tertiary,
          size: AppIconSizes.compactControl(context),
          applyTextScaling: false,
        ),
      toggle,
    ];
    final menu = _buildMenu(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.compactItemGap,
      children: [
        if (useStackedHeader) name,
        Row(
          spacing: AppSpacing.compactItemGap,
          children: [
            thumbnail,
            if (useStackedHeader) const Spacer() else Expanded(child: name),
            ...actions,
            if (useStackedHeader) menu,
          ],
        ),
        if (!useStackedHeader)
          Align(alignment: AlignmentDirectional.centerEnd, child: menu),
      ],
    );
  }

  Widget _buildMenu(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return PopupMenuButton<_ExerciseAction>(
      style: IconButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      enabled: canEdit,
      iconColor: colors.onSurfaceVariant,
      icon: Icon(
        Icons.more_vert,
        size: AppIconSizes.compactControl(context),
        applyTextScaling: false,
      ),
      onSelected: _selectAction,
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _ExerciseAction.replace,
          child: Text(strings.activeWorkoutReplaceExercise),
        ),
        if (onReorder != null)
          PopupMenuItem(
            value: _ExerciseAction.reorder,
            child: Text(strings.activeWorkoutReorder),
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
        PopupMenuItem(
          value: _ExerciseAction.note,
          child: Text(strings.activeWorkoutPerformanceNote),
        ),
        PopupMenuItem(
          value: _ExerciseAction.remove,
          child: Text(
            strings.activeWorkoutRemoveExercise,
            style: TextStyle(color: colors.error),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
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
              LayoutBuilder(builder: _buildHeader),
              if (!isCollapsed) ...[
                if (exercise.note case final note?) ...[
                  const SizedBox(height: AppSpacing.relatedItemGap),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.push_pin_outlined,
                        color: colors.primary,
                        size: AppIconSizes.toolbarControl(context),
                        applyTextScaling: false,
                      ),
                      const SizedBox(width: AppSpacing.relatedItemGap),
                      Expanded(child: Text(note)),
                    ],
                  ),
                ],
                if (exercise.performanceNote case final performanceNote?)
                  AppSwipeActionRow(
                    enabled: canEdit,
                    action: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: IconButton(
                        tooltip: strings.activeWorkoutRemoveNote,
                        style: IconButton.styleFrom(
                          backgroundColor: colors.error,
                          foregroundColor: colors.onError,
                          shape: const RoundedRectangleBorder(),
                        ),
                        onPressed: canEdit ? onRemoveNote : null,
                        icon: Icon(
                          Icons.delete_outline,
                          size: AppIconSizes.compactControl(context),
                          applyTextScaling: false,
                        ),
                      ),
                    ),
                    child: Material(
                      color: Color.alphaBlend(
                        colors.primary.withValues(alpha: 0.08),
                        colors.surfaceContainerLow,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppRadius.cardRadius,
                        ),
                        side: BorderSide(
                          color: colors.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: canEdit ? onEditNote : null,
                        child: Padding(
                          padding: const EdgeInsets.all(
                            AppSpacing.relatedItemGap,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: AppSpacing.relatedItemGap,
                            children: [
                              Icon(
                                Icons.sticky_note_2_outlined,
                                color: colors.primary,
                                size: AppIconSizes.compactControl(context),
                                applyTextScaling: false,
                              ),
                              Expanded(
                                child: Text(
                                  performanceNote,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: canEdit ? onEditNote : null,
                      icon: Icon(
                        Icons.add_comment_outlined,
                        size: AppIconSizes.compactControl(context),
                        applyTextScaling: false,
                      ),
                      label: Text(strings.activeWorkoutAddNote),
                    ),
                  ),
                WorkoutSetsSection(
                  exercise: exercise,
                  canEdit: canEdit,
                  onAddSet: onAddSet,
                  onRemoveSet: onRemoveSet,
                  onEditValue: onEditValue,
                  onToggleCompletion: onToggleCompletion,
                  onAddDrop: onAddDrop,
                  onEditDropValue: onEditDropValue,
                  onToggleDropCompletion: onToggleDropCompletion,
                  onRemoveDrop: onRemoveDrop,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
