import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_dialog.dart';
import 'cubit/active_workout_cubit.dart';
import 'cubit/active_workout_state.dart';

Future<bool> confirmDiscardWorkout({
  required BuildContext context,
  required String workoutId,
  String? message,
  String? cancelLabel,
}) async {
  final cubit = context.read<ActiveWorkoutCubit>();
  final strings = AppLocalizations.of(context)!;
  final confirmed = await AppDialog.confirm(
    context: context,
    title: strings.activeWorkoutDiscard,
    message: message ?? strings.activeWorkoutDiscardMessage,
    cancelLabel: cancelLabel ?? strings.activeWorkoutCancel,
    confirmLabel: strings.activeWorkoutDiscard,
  );
  if (!confirmed || !context.mounted || cubit.isClosed) return false;

  final current = cubit.state;
  if (current is! WorkoutReady ||
      current.session?.id != workoutId ||
      current.writing != null) {
    return false;
  }

  final discarded = await cubit.discard(workoutId);
  if (!discarded && context.mounted && !cubit.isClosed) {
    await AppDialog.alert(
      context: context,
      title: strings.activeWorkoutDiscardFailed,
      closeLabel: strings.activeWorkoutClose,
    );
  }
  return discarded;
}
