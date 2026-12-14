import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/design_system/app_text_scale_limits.dart';
import '../../../exercises/domain/exercise_definition.dart';
import '../../domain/routine.dart';

enum _RoutineAction { edit, delete }

class RoutineCard extends StatelessWidget {
  const RoutineCard({
    required this.routine,
    required this.exerciseDefinitions,
    required this.onEdit,
    required this.onDelete,
    required this.deleting,
    super.key,
  });

  final Routine routine;
  final Map<String, ExerciseDefinition> exerciseDefinitions;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;
  final bool deleting;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final languageCode = Localizations.localeOf(context).languageCode;
    final previewNames = routine.exercises.take(3).map((exercise) {
      return exerciseDefinitions[exercise.exerciseId]?.displayName(
            languageCode,
          ) ??
          strings.routineExerciseUnavailable;
    });
    final setCount = routine.exercises.fold<int>(
      0,
      (count, exercise) => count + exercise.sets.length,
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppTextScaleLimits.contentCard,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.sectionGap,
            end: AppSpacing.relatedItemGap,
            top: AppSpacing.relatedItemGap,
            bottom: AppSpacing.relatedItemGap,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.relatedItemGap,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.compactItemGap,
                    children: [
                      Text(
                        routine.name,
                        style: context.appTypography.routineCardTitle,
                      ),
                      Text(
                        strings.routineExerciseCount(routine.exercises.length),
                        style: context.appTypography.supportingBody,
                      ),
                      Text(
                        strings.routineSetCount(setCount),
                        style: context.appTypography.supportingBody,
                      ),
                      if (previewNames.isNotEmpty)
                        Text(
                          previewNames.join(' · '),
                          style: context.appTypography.supportingBody,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.relatedItemGap),
              if (deleting)
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.relatedItemGap),
                  child: CircularProgressIndicator.adaptive(),
                )
              else
                PopupMenuButton<_RoutineAction>(
                  icon: const Icon(Icons.more_vert),
                  iconColor: colors.onSurfaceVariant,
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: _RoutineAction.edit,
                      child: Text(strings.routineEdit),
                    ),
                    PopupMenuItem(
                      value: _RoutineAction.delete,
                      enabled: onDelete != null,
                      child: Text(
                        strings.routineDelete,
                        style: onDelete == null
                            ? null
                            : TextStyle(color: colors.error),
                      ),
                    ),
                  ],
                  onSelected: (action) {
                    switch (action) {
                      case _RoutineAction.edit:
                        onEdit();
                      case _RoutineAction.delete:
                        onDelete?.call();
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
