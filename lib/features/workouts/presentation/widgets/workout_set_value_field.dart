import 'package:material_ui/material_ui.dart';

import '../../../../shared/design_system/app_radius.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_numeric_value_sheet.dart';
import '../../../exercises/domain/exercise_definition.dart';
import '../../../exercises/set_field_formatting.dart';

Future<num?> showWorkoutSetValueSheet({
  required BuildContext context,
  required PlannedSetField field,
  required ExerciseTrackingType trackingType,
  required String label,
  required num value,
}) async {
  final original = setDisplayValue(field: field, value: value)!;
  num selected = original;
  final isDistance = field == PlannedSetField.distanceMeters;

  await AppBottomSheet.show<void>(
    context: context,
    builder: (_) {
      if (usesSetMinutesSeconds(field: field, trackingType: trackingType)) {
        return AppDurationValueSheet(
          initialSeconds: value.toInt(),
          onChanged: (seconds) => selected = seconds ?? 0,
        );
      }
      final wheelValues = switch (field) {
        PlannedSetField.weightKg => [
          for (var index = 0; index <= 600; index++) index / 2,
        ],
        PlannedSetField.reps => [
          for (var index = 0; index <= 200; index++) index,
        ],
        PlannedSetField.durationSeconds => [
          for (var seconds = 0; seconds <= 600; seconds++) seconds,
        ],
        PlannedSetField.distanceMeters => [
          for (var index = 0; index <= 600; index++) index / 10,
        ],
      };
      return AppNumericValueSheet(
        label: label,
        initialValue: original,
        allowsDecimal: isDistance || field == PlannedSetField.weightKg,
        wheelValues: wheelValues,
        onChanged: (value) => selected = value ?? 0,
        maximumValue: isDistance ? double.maxFinite / metersPerKilometer : null,
      );
    },
  );
  if (selected == original) return null;
  return isDistance ? selected * metersPerKilometer : selected;
}

class WorkoutSetValueField extends StatelessWidget {
  const WorkoutSetValueField({
    required this.label,
    required this.field,
    required this.trackingType,
    required this.value,
    required this.onPressed,
    super.key,
  });

  final String label;
  final PlannedSetField field;
  final ExerciseTrackingType trackingType;
  final num value;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final displayValue = formatSetValue(
      field: field,
      trackingType: trackingType,
      value: value,
      locale: Localizations.localeOf(context).toString(),
    );
    return Tooltip(
      message: label,
      child: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: colors.surfaceContainerLow,
          disabledBackgroundColor: colors.surfaceContainerLow,
          foregroundColor: colors.onSurface,
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.textFieldRadius),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.compactItemGap,
            vertical: AppSpacing.relatedItemGap,
          ),
        ),
        onPressed: onPressed,
        child: Text(
          displayValue,
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          style: theme.textTheme.titleSmall,
        ),
      ),
    );
  }
}
