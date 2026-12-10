import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_icon_sizes.dart';
import '../../../../shared/design_system/app_radius.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/design_system/app_text_scale_limits.dart';
import '../../../exercises/domain/exercise_definition.dart';

class RoutineExercisesSection extends StatelessWidget {
  const RoutineExercisesSection({
    required this.exerciseIds,
    required this.exerciseDefinitions,
    required this.isSaving,
    required this.onAdd,
    required this.onReplace,
    required this.onRemove,
    required this.onMove,
    super.key,
  });

  final List<String> exerciseIds;
  final Map<String, ExerciseDefinition> exerciseDefinitions;
  final bool isSaving;
  final VoidCallback onAdd;
  final ValueChanged<String> onReplace;
  final ValueChanged<String> onRemove;
  final void Function({required int fromIndex, required int toIndex}) onMove;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.sectionGap,
            ),
            child: OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.start,
              spacing: AppSpacing.relatedItemGap,
              overflowSpacing: AppSpacing.relatedItemGap,
              children: [
                Text(
                  strings.routineExercisesTitle,
                  style: context.appTypography.routineSectionTitle,
                ),
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: AppTextScaleLimits.compactButton,
                  child: FilledButton.tonalIcon(
                    onPressed: isSaving ? null : onAdd,
                    style: FilledButton.styleFrom(
                      foregroundColor: colors.onSurface,
                      backgroundColor: colors.surfaceContainer,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(
                          Radius.circular(AppRadius.primaryButtonRadius),
                        ),
                      ),
                    ),
                    icon: Icon(
                      Icons.add,
                      color: isSaving ? null : colors.primary,
                      size: AppIconSizes.buttonAction(context),
                    ),
                    label: Text(strings.routineAddExercise),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (exerciseIds.isEmpty)
          SliverToBoxAdapter(child: Text(strings.routineExercisesEmpty))
        else
          SliverReorderableList(
            itemCount: exerciseIds.length,
            onReorderItem: (fromIndex, toIndex) {
              onMove(fromIndex: fromIndex, toIndex: toIndex);
            },
            itemBuilder: (context, index) {
              final exerciseId = exerciseIds[index];
              return RoutineExerciseTile(
                key: ValueKey(exerciseId),
                definition: exerciseDefinitions[exerciseId],
                position: index,
                isSaving: isSaving,
                onReplace: () => onReplace(exerciseId),
                onRemove: () => onRemove(exerciseId),
                onMoveUp: index > 0
                    ? () => onMove(fromIndex: index, toIndex: index - 1)
                    : null,
                onMoveDown: index < exerciseIds.length - 1
                    ? () => onMove(fromIndex: index, toIndex: index + 1)
                    : null,
              );
            },
          ),
      ],
    );
  }
}

enum _ExerciseAction { replace, moveUp, moveDown, remove }

class RoutineExerciseTile extends StatelessWidget {
  const RoutineExerciseTile({
    required this.definition,
    required this.position,
    required this.isSaving,
    required this.onReplace,
    required this.onRemove,
    this.onMoveUp,
    this.onMoveDown,
    super.key,
  });

  final ExerciseDefinition? definition;
  final int position;
  final bool isSaving;
  final VoidCallback onReplace;
  final VoidCallback onRemove;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final name =
        definition?.displayName(languageCode) ??
        strings.routineExerciseUnavailable;
    final actionColor = isSaving
        ? theme.disabledColor
        : theme.colorScheme.onSurfaceVariant;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppTextScaleLimits.contentCard,
      child: Card(
        margin: const EdgeInsets.only(bottom: AppSpacing.relatedItemGap),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.relatedItemGap,
          ),
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: position,
                enabled: !isSaving,
                child: Tooltip(
                  message: strings.routineReorderExercise,
                  child: ColoredBox(
                    color: Colors.transparent,
                    child: SizedBox.square(
                      dimension: kMinInteractiveDimension,
                      child: Icon(
                        Icons.drag_handle,
                        color: actionColor,
                        applyTextScaling: false,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.relatedItemGap,
                  ),
                  child: Text(
                    name,
                    style: context.appTypography.catalogCardTitle,
                  ),
                ),
              ),
              PopupMenuButton<_ExerciseAction>(
                enabled: !isSaving,
                iconColor: actionColor,
                onSelected: (action) {
                  switch (action) {
                    case _ExerciseAction.replace:
                      onReplace();
                    case _ExerciseAction.moveUp:
                      onMoveUp?.call();
                    case _ExerciseAction.moveDown:
                      onMoveDown?.call();
                    case _ExerciseAction.remove:
                      onRemove();
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: _ExerciseAction.replace,
                    child: Text(strings.routineReplaceExercise),
                  ),
                  PopupMenuItem(
                    value: _ExerciseAction.moveUp,
                    enabled: onMoveUp != null,
                    child: Text(strings.routineMoveExerciseUp),
                  ),
                  PopupMenuItem(
                    value: _ExerciseAction.moveDown,
                    enabled: onMoveDown != null,
                    child: Text(strings.routineMoveExerciseDown),
                  ),
                  PopupMenuItem(
                    value: _ExerciseAction.remove,
                    child: Text(strings.routineRemoveExercise),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
