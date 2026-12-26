import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../cubit/active_workout_cubit.dart';
import '../cubit/active_workout_state.dart';

class WorkoutStartCard extends StatelessWidget {
  const WorkoutStartCard({required this.onStart, super.key});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final state = context.watch<ActiveWorkoutCubit>().state;
    final canStart =
        state is WorkoutReady &&
        (state.session != null || state.writing == null);
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sectionGap),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sectionGap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.workoutEmptyStart,
              style: context.appTypography.routeHeaderTitle,
            ),
            const SizedBox(height: AppSpacing.compactItemGap),
            Text(
              strings.workoutEmptyDescription,
              style: context.appTypography.supportingBody,
            ),
            const SizedBox(height: AppSpacing.relatedItemGap),
            if (state is WorkoutLoadFailed) ...[
              Text(strings.activeWorkoutLoadFailed),
              OutlinedButton(
                onPressed: context.read<ActiveWorkoutCubit>().restore,
                child: Text(strings.activeWorkoutRetry),
              ),
            ] else
              FilledButton.icon(
                onPressed: canStart ? onStart : null,
                icon: const Icon(Icons.play_arrow),
                label: Text(strings.workoutStartNow),
              ),
          ],
        ),
      ),
    );
  }
}
