import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/design_system/app_icon_sizes.dart';
import '../../../shared/design_system/app_radius.dart';
import '../../../shared/design_system/app_spacing.dart';
import '../../../shared/design_system/app_text_scale_limits.dart';
import '../../../shared/widgets/app_page_frame.dart';
import 'cubit/routine_editor_cubit.dart';
import 'cubit/routine_editor_state.dart';
import 'widgets/routine_name_field.dart';

class RoutineEditorPage extends StatefulWidget {
  const RoutineEditorPage({super.key});

  @override
  State<RoutineEditorPage> createState() => _RoutineEditorPageState();
}

class _RoutineEditorPageState extends State<RoutineEditorPage> {
  bool _confirmingExit = false;

  Future<void> _requestExit() async {
    final editor = context.read<RoutineEditorCubit>();
    if (_confirmingExit ||
        editor.isSaving ||
        ModalRoute.isCurrentOf(context) != true) {
      return;
    }
    if (!editor.hasUnsavedChanges) {
      Navigator.of(context).pop();
      return;
    }

    _confirmingExit = true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) {
        final strings = AppLocalizations.of(context)!;
        return AlertDialog(
          scrollable: true,
          title: Text(strings.routineDiscardTitle),
          content: Text(strings.routineDiscardConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(strings.routineKeepEditing),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(strings.routineDiscard),
            ),
          ],
        );
      },
    );
    _confirmingExit = false;
    if (mounted &&
        discard == true &&
        ModalRoute.isCurrentOf(context) == true &&
        !editor.isSaving) {
      Navigator.of(context).pop();
    }
  }

  void _submit() {
    if (_confirmingExit || ModalRoute.isCurrentOf(context) != true) return;
    context.read<RoutineEditorCubit>().save();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final editor = context.read<RoutineEditorCubit>();
    return BlocConsumer<RoutineEditorCubit, RoutineEditorState>(
      listenWhen: (_, current) =>
          current is RoutineEditing &&
          current.status == RoutineSaveStatus.saved,
      listener: (context, _) {
        if (ModalRoute.isCurrentOf(context) == true) {
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        final title = editor.routineId == null
            ? strings.routineCreate
            : strings.routineEdit;
        final saving = editor.isSaving;
        return PopScope(
          canPop: !saving && !editor.hasUnsavedChanges,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _requestExit();
          },
          child: Scaffold(
            body: AppPageFrame(
              maxContentWidth: 600,
              child: ListView(
                children: [
                  OverflowBar(
                    alignment: MainAxisAlignment.spaceBetween,
                    overflowAlignment: OverflowBarAlignment.end,
                    spacing: AppSpacing.relatedItemGap,
                    overflowSpacing: AppSpacing.relatedItemGap,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: saving ? null : _requestExit,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                            icon: const BackButtonIcon(),
                            tooltip: MaterialLocalizations.of(context)
                                .backButtonTooltip,
                          ),
                          Flexible(
                            child: Text(
                              title,
                              style: context.appTypography.routeHeaderTitle,
                            ),
                          ),
                        ],
                      ),
                      if (state is RoutineEditing)
                        MediaQuery.withClampedTextScaling(
                          maxScaleFactor: AppTextScaleLimits.compactButton,
                          child: FilledButton.icon(
                            onPressed: saving ? null : _submit,
                            style: FilledButton.styleFrom(
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(
                                    AppRadius.primaryButtonRadius,
                                  ),
                                ),
                              ),
                            ),
                            icon: Icon(
                              Icons.check,
                              size: AppIconSizes.buttonAction(context),
                            ),
                            label: Text(strings.routineSave),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                  switch (state) {
                    RoutineEditorLoading() => const Center(
                      child: CircularProgressIndicator.adaptive(),
                    ),
                    RoutineEditorLoadFailed() => _ReadIssue(
                      message: strings.routineLoadFailed,
                      onRetry: editor.load,
                    ),
                    RoutineEditorUnavailable() => _ReadIssue(
                      message: strings.routineUnavailable,
                      onRetry: editor.load,
                    ),
                    RoutineEditing() => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.relatedItemGap,
                      children: [
                        RoutineNameField(
                          draft: state,
                          onChanged: editor.changeName,
                          onSubmitted: _submit,
                        ),
                        if (saving) const LinearProgressIndicator(),
                        if (state.status == RoutineSaveStatus.failed)
                          Text(
                            strings.routineSaveFailed,
                            style: context.appTypography.supportingBody
                                .copyWith(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                          ),
                      ],
                    ),
                  },
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ReadIssue extends StatelessWidget {
  const _ReadIssue({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message, style: context.appTypography.supportingBody),
        TextButton(onPressed: onRetry, child: Text(strings.routineRetry)),
      ],
    );
  }
}
