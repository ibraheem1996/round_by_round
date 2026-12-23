import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_dialog.dart';
import '../../../../shared/widgets/app_page_frame.dart';
import '../../domain/workout_session_exercise.dart';
import '../cubit/active_workout_cubit.dart';

Future<void> showWorkoutPerformanceNote({
  required BuildContext context,
  required String workoutId,
  required WorkoutSessionExercise exercise,
}) async {
  final cubit = context.read<ActiveWorkoutCubit>();
  final strings = AppLocalizations.of(context)!;
  var savedNote = exercise.performanceNote ?? '';
  var draft = savedNote;
  Future<bool>? pendingSave;
  String? attemptedNote;
  bool closing = false;

  Future<bool> saveDraft() async {
    final previousSave = pendingSave;
    if (previousSave != null) await previousSave;
    final note = draft.trim();
    if (note == savedNote) return true;
    if (cubit.isClosed) return false;
    attemptedNote = note;
    final save = cubit.updatePerformanceNote(
      workoutId: workoutId,
      workoutExerciseId: exercise.id,
      note: note,
    );
    pendingSave = save;
    final saved = await save;
    if (saved) savedNote = note;
    pendingSave = null;
    return saved;
  }

  await AppBottomSheet.show<void>(
    heightFraction: .4,
    context: context,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setSheetState) {
        return AppPageFrame(
          maxContentWidth: 600,
          child: ListView(
            children: [
              Text(
                strings.activeWorkoutPerformanceNote,
                style: context.appTypography.routeHeaderTitle,
              ),
              const SizedBox(height: AppSpacing.relatedItemGap),
              Focus(
                canRequestFocus: false,
                onFocusChange: (hasFocus) async {
                  if (hasFocus || closing) return;
                  await saveDraft();
                  if (context.mounted && !closing) setSheetState(() {});
                },
                child: TextFormField(
                  initialValue: draft,
                  // minLines: 3,
                  maxLines: null,
                  onChanged: (text) => draft = text,
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  decoration: InputDecoration(
                    labelText: strings.activeWorkoutPerformanceNote,
                  ),
                ),
              ),
              if (attemptedNote != null &&
                  pendingSave == null &&
                  attemptedNote != savedNote) ...[
                Text(
                  strings.activeWorkoutSaveFailed,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                TextButton(
                  onPressed: () async {
                    await saveDraft();
                    if (context.mounted && !closing) setSheetState(() {});
                  },
                  child: Text(strings.activeWorkoutRetry),
                ),
              ],
            ],
          ),
        );
      },
    ),
  );
  closing = true;
  final previousSave = pendingSave;
  if (previousSave != null) await previousSave;
  if (draft.trim() == savedNote || cubit.isClosed || !context.mounted) return;
  var saved = attemptedNote != draft.trim() && await saveDraft();
  while (!saved && !cubit.isClosed) {
    if (!context.mounted) return;
    final retry = await AppDialog.confirm(
      context: context,
      title: strings.activeWorkoutSaveFailed,
      message: strings.activeWorkoutPerformanceNote,
      cancelLabel: strings.activeWorkoutClose,
      confirmLabel: strings.activeWorkoutRetry,
    );
    if (!retry) return;
    saved = await saveDraft();
  }
}
