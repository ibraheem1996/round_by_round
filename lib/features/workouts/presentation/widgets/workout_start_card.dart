import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/widgets/app_dialog.dart';
import '../cubit/active_workout_cubit.dart';
import '../cubit/active_workout_state.dart';

class WorkoutStartCard extends StatelessWidget {
  const WorkoutStartCard({
    required this.bodyWeightKg,
    required this.onOpen,
    super.key,
  });

  final double bodyWeightKg;
  final VoidCallback onOpen;

  Future<void> _start(BuildContext context) async {
    final cubit = context.read<ActiveWorkoutCubit>();
    final strings = AppLocalizations.of(context)!;
    final startedAt = DateTime.now();
    final date = DateFormat.MMMd(strings.localeName).format(startedAt);
    final result = await cubit.start(
      name: strings.activeWorkoutDefaultName(date),
      startedAt: startedAt,
      bodyWeightKg: bodyWeightKg,
    );
    if (!context.mounted || cubit.isClosed) return;

    switch (result) {
      case WorkoutStartResult.started:
        onOpen();
      case WorkoutStartResult.alreadyActive:
        await AppDialog.alert(
          context: context,
          title: strings.activeWorkoutExists,
          closeLabel: strings.activeWorkoutClose,
        );
      case WorkoutStartResult.failed:
        await AppDialog.alert(
          context: context,
          title: strings.activeWorkoutSaveFailed,
          closeLabel: strings.activeWorkoutClose,
        );
      case WorkoutStartResult.ignored:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final state = context.watch<ActiveWorkoutCubit>().state;
    final canStart = state is WorkoutReady && state.writing == null;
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
                onPressed: canStart ? () => _start(context) : null,
                icon: const Icon(Icons.play_arrow),
                label: Text(strings.workoutStartNow),
              ),
          ],
        ),
      ),
    );
  }
}
