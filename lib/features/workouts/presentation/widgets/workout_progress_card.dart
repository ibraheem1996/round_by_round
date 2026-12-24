import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_icon_sizes.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../domain/workout_session.dart';

class WorkoutProgressCard extends StatelessWidget {
  const WorkoutProgressCard({required this.session, super.key});

  final WorkoutSession session;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Card(
      margin: const EdgeInsets.only(top: AppSpacing.relatedItemGap),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.relatedItemGap),
        child: Wrap(
          alignment: WrapAlignment.spaceEvenly,
          spacing: AppSpacing.sectionGap,
          runSpacing: AppSpacing.relatedItemGap,
          children: [
            _ProgressCount(
              label: strings.routineExercisesTitle,
              icon: Icons.fitness_center,
              completed: session.completedExerciseCount,
              total: session.exercises.length,
            ),
            _ProgressCount(
              label: strings.activeWorkoutSets,
              icon: Icons.done_all,
              completed: session.completedSetCount,
              total: session.totalSetCount,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressCount extends StatelessWidget {
  const _ProgressCount({
    required this.label,
    required this.icon,
    required this.completed,
    required this.total,
  });

  final String label;
  final IconData icon;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final numbers = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: .center,
          mainAxisSize: .min,
          children: [
            Icon(
              icon,
              color: theme.colorScheme.tertiary,
              size: AppIconSizes.compactControl(context),
              applyTextScaling: false,
            ),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelMedium,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        Text(
          '${numbers.format(completed)} / ${numbers.format(total)}',
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleSmall,
        ),
      ],
    );
  }
}
