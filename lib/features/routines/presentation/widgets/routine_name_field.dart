import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_radius.dart';
import '../../../../shared/design_system/app_text_scale_limits.dart';
import '../cubit/routine_editor_state.dart';

class RoutineNameField extends StatelessWidget {
  const RoutineNameField({
    required this.draft,
    required this.onChanged,
    required this.onSubmitted,
    super.key,
  });

  final RoutineEditing draft;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(
        Radius.circular(AppRadius.textFieldRadius),
      ),
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppTextScaleLimits.textField,
      child: TextFormField(
        initialValue: draft.draft.name,
        enabled: draft.status != RoutineSaveStatus.saving,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        onChanged: onChanged,
        onFieldSubmitted: (_) => onSubmitted(),
        decoration: InputDecoration(
          labelText: strings.routineName,
          filled: true,
          fillColor: colors.surfaceContainerLow,
          border: border,
          enabledBorder: border.copyWith(
            borderSide: BorderSide(color: colors.outlineVariant),
          ),
          errorText: draft.status == RoutineSaveStatus.invalid
              ? strings.routineNameRequired
              : null,
        ),
      ),
    );
  }
}
