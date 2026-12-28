import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/design_system/app_spacing.dart';
import '../../../shared/design_system/app_text_scale_limits.dart';
import '../../../shared/widgets/app_bottom_sheet.dart';
import '../../../shared/widgets/app_dialog.dart';
import '../../../shared/widgets/app_page_frame.dart';
import '../../../shared/widgets/app_toolbar_title.dart';
import '../domain/workout_finish.dart';
import 'cubit/active_workout_cubit.dart';
import 'cubit/active_workout_state.dart';
import 'discard_workout.dart';
import 'widgets/workout_duration.dart';
import 'widgets/workout_name_field.dart';
import 'widgets/workout_content.dart';
import 'widgets/workout_timer_sheet.dart';

class ActiveWorkoutPage extends StatefulWidget {
  const ActiveWorkoutPage({
    required this.onClose,
    required this.onFinish,
    required this.onPickExercise,
    super.key,
  });

  final VoidCallback onClose;
  final ValueChanged<WorkoutFinishReady> onFinish;
  final Future<List<String>?> Function({
    required Set<String> excludedExerciseIds,
    required bool isReplacing,
  })
  onPickExercise;

  @override
  State<ActiveWorkoutPage> createState() => _ActiveWorkoutPageState();
}

class _ActiveWorkoutPageState extends State<ActiveWorkoutPage> {
  bool _isReordering = false;

  Future<void> _openFinish(String workoutId) async {
    final session = await workoutAfterNameEdit(
      context: context,
      workoutId: workoutId,
    );
    if (!mounted ||
        session == null ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    final strings = AppLocalizations.of(context)!;
    switch (prepareWorkoutFinish(session)) {
      case WorkoutFinishNeedsCorrection():
        await AppDialog.alert(
          context: context,
          title: strings.workoutFinishCorrectValues,
          closeLabel: strings.activeWorkoutClose,
        );
      case WorkoutFinishWithoutPerformance():
        await confirmDiscardWorkout(
          context: context,
          workoutId: session.id,
          message: strings.workoutFinishNeedsSet,
          cancelLabel: strings.workoutFinishBack,
        );
      case final WorkoutFinishReady ready:
        widget.onFinish(ready);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final state = context.watch<ActiveWorkoutCubit>().state;
    final session = state is WorkoutReady ? state.session : null;
    final isWriting = state is WorkoutReady && state.writing != null;
    final colors = Theme.of(context).colorScheme;
    return BlocListener<ActiveWorkoutCubit, ActiveWorkoutState>(
      listenWhen: (_, current) =>
          current is WorkoutReady && current.session == null,
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent == true) widget.onClose();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: Tooltip(
            message: strings.activeWorkoutMinimize,
            child: AdaptiveButton.icon(
              onPressed: widget.onClose,
              icon: Icons.keyboard_arrow_down,
              iconColor: Theme.of(context).colorScheme.onSurface,
              style: AdaptiveButtonStyle.glass,
              size: AdaptiveButtonSize.medium,
            ),
          ),
          title: session == null
              ? AppToolbarTitle(strings.activeWorkoutTitle)
              : MediaQuery.withClampedTextScaling(
                  maxScaleFactor: AppTextScaleLimits.toolbar,
                  child: Tooltip(
                    message: strings.activeWorkoutDuration,
                    child: TextButton(
                      onPressed: isWriting
                          ? null
                          : () => AppBottomSheet.show<void>(
                              context: context,
                              builder: (_) =>
                                  WorkoutTimerSheet(session: session),
                            ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.compactItemGap,
                        ),
                      ),
                      child: WorkoutDuration(
                        session: session,
                        style: context.appTypography.buttonLabel.copyWith(
                          color: colors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
          actions: [
            if (session != null)
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: AppTextScaleLimits.toolbar,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: AppSpacing.relatedItemGap,
                  ),
                  child: SizedBox(
                    width: 80,
                    child: AdaptiveButton(
                      onPressed: isWriting || _isReordering
                          ? null
                          : () => _openFinish(session.id),
                      enabled: !isWriting && !_isReordering,
                      label: strings.activeWorkoutFinish,
                      color: colors.primary,
                      style: AdaptiveButtonStyle.prominentGlass,
                      size: AdaptiveButtonSize.medium,
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: AppPageFrame(
          maxContentWidth: 840,
          child: switch (state) {
            WorkoutLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            WorkoutLoadFailed() => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(strings.activeWorkoutLoadFailed),
                  OutlinedButton(
                    onPressed: context.read<ActiveWorkoutCubit>().restore,
                    child: Text(strings.activeWorkoutRetry),
                  ),
                ],
              ),
            ),
            WorkoutReady() when session != null => WorkoutContent(
              key: ValueKey(session.id),
              ready: state,
              onPickExercise: widget.onPickExercise,
              onReorderingChanged: (isReordering) =>
                  setState(() => _isReordering = isReordering),
            ),
            _ => Center(
              child: TextButton(
                onPressed: widget.onClose,
                child: Text(strings.activeWorkoutClose),
              ),
            ),
          },
        ),
      ),
    );
  }
}
