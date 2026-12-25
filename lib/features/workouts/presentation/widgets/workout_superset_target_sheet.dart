import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/design_system/app_text_scale_limits.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_exercise_thumbnail.dart';
import '../../../../shared/widgets/app_page_frame.dart';
import '../../../../shared/widgets/app_superset_badge.dart';
import '../../domain/workout_session_exercise.dart';

Future<String?> showWorkoutSupersetTarget({
  required BuildContext context,
  required List<WorkoutSessionExercise> exercises,
  required String sourceWorkoutExerciseId,
  required Map<int, Color> supersetColors,
}) {
  final candidates = [
    for (final (index, exercise) in exercises.indexed)
      if (exercise.id != sourceWorkoutExerciseId)
        (position: index + 1, exercise: exercise),
  ];

  return AppBottomSheet.show<String>(
    context: context,
    builder: (sheetContext) {
      final strings = AppLocalizations.of(sheetContext)!;
      final languageCode = Localizations.localeOf(sheetContext).languageCode;
      return MediaQuery.withClampedTextScaling(
        maxScaleFactor: AppTextScaleLimits.bottomSheet,
        child: AppPageFrame(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return ListView.builder(
                itemCount: candidates.length,
                itemBuilder: (context, index) {
                  final (:position, :exercise) = candidates[index];
                  final color = supersetColors[exercise.supersetId];
                  return ListTile(
                    leading: AppExerciseThumbnail.compact(
                      imageRef: exercise.imageRef,
                      availableWidth: constraints.maxWidth,
                    ),
                    title: Text(exercise.displayName(languageCode)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.compactItemGap,
                      children: [
                        if (color != null) AppSupersetBadge(color: color),
                        Text(strings.activeWorkoutExercisePosition(position)),
                      ],
                    ),
                    onTap: () => Navigator.pop(sheetContext, exercise.id),
                  );
                },
              );
            },
          ),
        ),
      );
    },
  );
}
