import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../features/routines/domain/routine.dart';
import '../features/workouts/presentation/cubit/active_workout_cubit.dart';
import '../l10n/app_localizations.dart';
import '../shared/widgets/app_dialog.dart';
import 'startup/app_entry_cubit.dart';
import 'startup/app_entry_state.dart';

Future<void> startWorkout({
  required BuildContext context,
  required VoidCallback onOpenWorkout,
  Routine? routine,
}) async {
  final cubit = context.read<ActiveWorkoutCubit>();
  final entry = context.read<AppEntryCubit>().state;
  if (entry is! EntryReady || entry.uid != cubit.uid) return;

  final strings = AppLocalizations.of(context)!;
  final startedAt = DateTime.now();
  final name =
      routine?.name ??
      strings.activeWorkoutDefaultName(
        DateFormat.MMMd(strings.localeName).format(startedAt),
      );
  final result = await cubit.start(
    name: name,
    startedAt: startedAt,
    bodyWeightKg: entry.bodyWeightKg,
    routine: routine,
  );
  if (!context.mounted || cubit.isClosed) return;

  if (result == WorkoutStartResult.started) {
    onOpenWorkout();
    return;
  }

  final message = switch (result) {
    WorkoutStartResult.alreadyActive => strings.activeWorkoutExists,
    WorkoutStartResult.exerciseUnavailable =>
      strings.workoutRoutineExerciseUnavailable,
    WorkoutStartResult.failed => strings.activeWorkoutSaveFailed,
    WorkoutStartResult.ignored || WorkoutStartResult.started => null,
  };
  if (message == null) return;

  await AppDialog.alert(
    context: context,
    title: message,
    closeLabel: strings.activeWorkoutClose,
  );
}
