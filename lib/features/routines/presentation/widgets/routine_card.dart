import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/design_system/app_text_scale_limits.dart';
import '../../../exercises/domain/exercise_definition.dart';
import '../../domain/routine.dart';

import 'routine_actions.dart';

class RoutineCard extends StatelessWidget {
  const RoutineCard({
    required this.routine,
    required this.exerciseDefinitions,
    required this.onOpen,
    required this.onStart,
    required this.onEdit,
    required this.onCopy,
    required this.onDelete,
    required this.deleting,
    super.key,
  });

  final Routine routine;
  final Map<String, ExerciseDefinition> exerciseDefinitions;
  final VoidCallback onOpen;
  final VoidCallback onStart;
  final VoidCallback? onEdit;
  final VoidCallback onCopy;
  final VoidCallback? onDelete;
  final bool deleting;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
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
        child: InkWell(
          onTap: onOpen,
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
                          strings.routineExerciseCount(
                            routine.exercises.length,
                          ),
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
                        FilledButton.icon(
                          onPressed: onStart,
                          icon: const Icon(Icons.play_arrow),
                          label: Text(strings.workoutStartRoutine),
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
                  RoutineActionsMenu(
                    onEdit: onEdit,
                    onCopy: onCopy,
                    onDelete: onDelete,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
