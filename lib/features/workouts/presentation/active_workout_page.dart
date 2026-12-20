import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/design_system/app_spacing.dart';
import '../../../shared/design_system/app_text_scale_limits.dart';
import '../../../shared/widgets/app_bottom_sheet.dart';
import '../../../shared/widgets/app_page_frame.dart';
import '../../../shared/widgets/app_toolbar_title.dart';
import '../domain/workout_session.dart';
import 'cubit/active_workout_cubit.dart';
import 'cubit/active_workout_state.dart';
import 'discard_workout.dart';
import 'widgets/workout_duration.dart';
import 'widgets/workout_name_field.dart';
import 'widgets/workout_timer_sheet.dart';

class ActiveWorkoutPage extends StatelessWidget {
  const ActiveWorkoutPage({required this.onClose, super.key});

  final VoidCallback onClose;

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
        if (ModalRoute.of(context)?.isCurrent == true) onClose();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: Tooltip(
            message: strings.activeWorkoutMinimize,
            child: AdaptiveButton.icon(
              onPressed: onClose,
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
                      onPressed: () {},
                      enabled: true,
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
            WorkoutReady() when session != null => _WorkoutContent(
              session: session,
              isWriting: isWriting,
            ),
            _ => Center(
              child: TextButton(
                onPressed: onClose,
                child: Text(strings.activeWorkoutClose),
              ),
            ),
          },
        ),
      ),
    );
  }
}

class _WorkoutContent extends StatelessWidget {
  const _WorkoutContent({required this.session, required this.isWriting});

  final WorkoutSession session;
  final bool isWriting;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return ListView(
      children: [
        WorkoutNameField(
          key: ValueKey(session.id),
          session: session,
          isWriting: isWriting,
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        Text(
          strings.activeWorkoutEmpty,
          textAlign: TextAlign.center,
          style: context.appTypography.supportingBody,
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        TextButton(
          onPressed: isWriting
              ? null
              : () => confirmDiscardWorkout(
                  context: context,
                  workoutId: session.id,
                ),
          style: TextButton.styleFrom(foregroundColor: colors.error),
          child: Text(strings.activeWorkoutDiscard),
        ),
      ],
    );
  }
}
