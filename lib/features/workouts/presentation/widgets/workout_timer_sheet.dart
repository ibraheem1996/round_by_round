import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/design_system/app_text_scale_limits.dart';
import '../../../../shared/widgets/app_page_frame.dart';
import '../../../../shared/widgets/app_wheel_picker.dart';
import '../../domain/workout_session.dart';
import '../cubit/active_workout_cubit.dart';
import '../cubit/active_workout_state.dart';
import 'workout_duration.dart';

class WorkoutTimerSheet extends StatefulWidget {
  const WorkoutTimerSheet({required this.session, super.key});

  final WorkoutSession session;

  @override
  State<WorkoutTimerSheet> createState() => _WorkoutTimerSheetState();
}

class _WorkoutTimerSheetState extends State<WorkoutTimerSheet> {
  static const _maximumMinutes = 240;

  late final _wheel = FixedExtentScrollController(
    initialItem: widget.session
        .elapsedAt(DateTime.now())
        .inMinutes
        .clamp(0, _maximumMinutes),
  );
  String? _error;

  Future<void> _saveTimer({required bool isRunning, Duration? elapsed}) async {
    final cubit = context.read<ActiveWorkoutCubit>();
    final saved = await cubit.updateTimer(
      workoutId: widget.session.id,
      isRunning: isRunning,
      elapsed: elapsed,
    );
    if (!mounted || cubit.isClosed) return;

    setState(() {
      _error = saved
          ? null
          : AppLocalizations.of(context)!.activeWorkoutSaveFailed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final state = context.watch<ActiveWorkoutCubit>().state;
    if (state is! WorkoutReady || state.session == null) {
      return const SizedBox.shrink();
    }
    final canEdit = state.writing == null;
    final isRunning = state.session!.isTimerRunning;
    final colors = Theme.of(context).colorScheme;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppTextScaleLimits.bottomSheet,
      child: AppPageFrame(
        maxContentWidth: 600,
        child: LayoutBuilder(
          builder: (context, constraints) => ListView(
            children: [
              Text(
                strings.activeWorkoutDuration,
                textAlign: TextAlign.center,
                style: context.appTypography.routeHeaderTitle,
              ),
              const SizedBox(height: AppSpacing.relatedItemGap),
              AppWheelPicker(
                controller: _wheel,
                itemExtent: kMinInteractiveDimension,
                visibleItemCount: constraints.maxHeight < 420 ? 3 : 6,
                itemCount: _maximumMinutes + 1,
                canEdit: canEdit,
                onSelectedItemChanged: (minutes) => _saveTimer(
                  isRunning: isRunning,
                  elapsed: Duration(minutes: minutes),
                ),
                itemBuilder: (context, minutes) {
                  final label = minutes == 0
                      ? '0min'
                      : formatWorkoutDuration(Duration(minutes: minutes));
                  return Center(
                    child: Text(
                      label,
                      textDirection: TextDirection.ltr,
                      style: context.appTypography.buttonLabel,
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              if (_error != null)
                Text(_error!, style: TextStyle(color: colors.error)),
              OutlinedButton.icon(
                onPressed: canEdit
                    ? () => _saveTimer(isRunning: !isRunning)
                    : null,
                icon: Icon(isRunning ? Icons.pause : Icons.play_arrow),
                label: Text(
                  isRunning
                      ? strings.activeWorkoutPauseTimer
                      : strings.activeWorkoutResumeTimer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _wheel.dispose();
    super.dispose();
  }
}
