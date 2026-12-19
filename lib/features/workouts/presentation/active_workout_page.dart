import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/design_system/app_icon_sizes.dart';
import '../../../shared/design_system/app_spacing.dart';
import '../../../shared/design_system/app_text_scale_limits.dart';
import '../../../shared/widgets/app_page_frame.dart';
import '../../../shared/widgets/app_toolbar_title.dart';
import '../domain/workout_session.dart';
import 'cubit/active_workout_cubit.dart';
import 'cubit/active_workout_state.dart';
import 'discard_workout.dart';
import 'widgets/workout_duration.dart';

class ActiveWorkoutPage extends StatelessWidget {
  const ActiveWorkoutPage({required this.onClose, super.key});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final state = context.watch<ActiveWorkoutCubit>().state;
    final session = state is WorkoutReady ? state.session : null;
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
          title: AppToolbarTitle(strings.activeWorkoutTitle),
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
              key: ValueKey(session.id),
              session: session,
              isWriting: state.writing != null,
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

class _WorkoutContent extends StatefulWidget {
  const _WorkoutContent({
    required this.session,
    required this.isWriting,
    super.key,
  });

  final WorkoutSession session;
  final bool isWriting;

  @override
  State<_WorkoutContent> createState() => _WorkoutContentState();
}

class _WorkoutContentState extends State<_WorkoutContent> {
  late final TextEditingController _name;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.session.name);
  }

  Future<void> _saveName() async {
    if (widget.isWriting) return;
    final strings = AppLocalizations.of(context)!;
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = strings.activeWorkoutNameRequired);
      return;
    }
    final cubit = context.read<ActiveWorkoutCubit>();
    final saved = await cubit.rename(workoutId: widget.session.id, name: name);
    if (!mounted || cubit.isClosed) return;
    setState(() {
      _error = saved ? null : strings.activeWorkoutSaveFailed;
      if (saved) _name.text = name;
    });
    if (saved) FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return ListView(
      children: [
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: AppTextScaleLimits.textField,
          child: TextField(
            controller: _name,
            maxLines: null,
            keyboardType: TextInputType.text,
            enabled: !widget.isWriting,
            style: context.appTypography.routeHeaderTitle,
            decoration: InputDecoration(
              labelText: strings.activeWorkoutName,
              errorText: _error,
              errorMaxLines: 3,
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _saveName(),
          ),
        ),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: AppSpacing.relatedItemGap,
          children: [
            TextButton(
              onPressed: widget.isWriting
                  ? null
                  : () {
                      setState(() {
                        _name.text = widget.session.name;
                        _error = null;
                      });
                      FocusScope.of(context).unfocus();
                    },
              child: Text(strings.activeWorkoutCancel),
            ),
            FilledButton(
              onPressed: widget.isWriting ? null : _saveName,
              child: Text(strings.activeWorkoutDone),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sectionGap),
            child: Column(
              children: [
                Icon(
                  Icons.timer_outlined,
                  color: colors.primary,
                  size: AppIconSizes.toolbarControl(context),
                ),
                Text(strings.activeWorkoutDuration),
                WorkoutDuration(
                  startedAt: widget.session.startedAt,
                  style: context.appTypography.routeHeaderTitle,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        Text(
          strings.activeWorkoutEmpty,
          textAlign: TextAlign.center,
          style: context.appTypography.supportingBody,
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        TextButton(
          onPressed: widget.isWriting
              ? null
              : () => confirmDiscardWorkout(
                  context: context,
                  workoutId: widget.session.id,
                ),
          style: TextButton.styleFrom(foregroundColor: colors.error),
          child: Text(strings.activeWorkoutDiscard),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }
}
