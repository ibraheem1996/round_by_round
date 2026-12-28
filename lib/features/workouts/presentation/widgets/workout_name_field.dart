import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_text_scale_limits.dart';
import '../../domain/workout_session.dart';
import '../cubit/active_workout_cubit.dart';
import '../cubit/active_workout_state.dart';

class WorkoutNameField extends StatefulWidget {
  const WorkoutNameField({
    required this.session,
    required this.isWriting,
    super.key,
  });

  final WorkoutSession session;
  final bool isWriting;

  @override
  State<WorkoutNameField> createState() => _WorkoutNameFieldState();
}

class _WorkoutNameFieldState extends State<WorkoutNameField> {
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
    if (name == widget.session.name) {
      if (_error != null) setState(() => _error = null);
      return;
    }

    final cubit = context.read<ActiveWorkoutCubit>();
    final saved = await cubit.rename(workoutId: widget.session.id, name: name);
    if (!mounted || cubit.isClosed) return;

    setState(() => _error = saved ? null : strings.activeWorkoutSaveFailed);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppTextScaleLimits.textField,
      child: Focus(
        canRequestFocus: false,
        onFocusChange: (hasFocus) {
          if (!hasFocus) unawaited(_saveName());
        },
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
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }
}

Future<WorkoutSession?> workoutAfterNameEdit({
  required BuildContext context,
  required String workoutId,
}) async {
  final cubit = context.read<ActiveWorkoutCubit>();
  FocusManager.instance.primaryFocus?.unfocus();
  // Let the focus notification start the name write before reading state.
  await WidgetsBinding.instance.endOfFrame;
  if (!context.mounted || cubit.isClosed) return null;

  final state = cubit.state;
  if (state is WorkoutReady && state.writing == WorkoutWrite.rename) {
    await cubit.stream.firstWhere(
      (state) => state is! WorkoutReady || state.writing == null,
      orElse: () => const ActiveWorkoutState.loading(),
    );
  }
  if (!context.mounted || cubit.isClosed) return null;

  final ready = cubit.state;
  if (ready is! WorkoutReady ||
      ready.writing != null ||
      ready.session?.id != workoutId) {
    return null;
  }
  return ready.session;
}
