import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/design_system/app_icon_sizes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/routine.dart';
import '../../../workouts/presentation/cubit/active_workout_cubit.dart';
import '../../../workouts/presentation/cubit/active_workout_state.dart';

String? watchActiveWorkoutSourceId(BuildContext context) {
  return context.select((ActiveWorkoutCubit? cubit) {
    final state = cubit?.state;
    return state is WorkoutReady ? state.session?.sourceId : null;
  });
}

RoutineDraft routineCopyDraft(BuildContext context, Routine routine) {
  final strings = AppLocalizations.of(context)!;
  return RoutineDraft(
    name: strings.routineCopyName(routine.name),
    exercises: routine.exercises,
  );
}

Future<bool?> confirmRoutineDeletion({
  required BuildContext context,
  required String name,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) {
      final strings = AppLocalizations.of(context)!;
      return AlertDialog(
        scrollable: true,
        title: Text(strings.routineDelete),
        content: Text(strings.routineDeleteConfirm(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(strings.routineDelete),
          ),
        ],
      );
    },
  );
}

enum _RoutineAction { edit, copy, delete }

class RoutineActionsMenu extends StatelessWidget {
  const RoutineActionsMenu({
    required this.onEdit,
    required this.onCopy,
    required this.onDelete,
    super.key,
  });

  final VoidCallback? onEdit;
  final VoidCallback onCopy;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return PopupMenuButton<_RoutineAction>(
      useRootNavigator: true,
      icon: Icon(
        Icons.more_vert,
        size: AppIconSizes.toolbarControl(context),
        applyTextScaling: false,
      ),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _RoutineAction.edit,
          enabled: onEdit != null,
          child: Text(strings.routineEdit),
        ),
        PopupMenuItem(
          value: _RoutineAction.copy,
          child: Text(strings.routineCopy),
        ),
        PopupMenuItem(
          value: _RoutineAction.delete,
          enabled: onDelete != null,
          child: Text(
            strings.routineDelete,
            style: onDelete == null ? null : TextStyle(color: colors.error),
          ),
        ),
      ],
      onSelected: (action) {
        switch (action) {
          case _RoutineAction.edit:
            onEdit?.call();
          case _RoutineAction.copy:
            onCopy();
          case _RoutineAction.delete:
            onDelete?.call();
        }
      },
    );
  }
}
