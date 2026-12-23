import 'package:material_ui/material_ui.dart';

import '../../../../shared/design_system/app_radius.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/widgets/app_numeric_value_sheet.dart';
import '../../../exercises/domain/exercise_definition.dart';
import '../../../exercises/set_field_formatting.dart';

class RoutineSetValueField extends StatelessWidget {
  const RoutineSetValueField({
    required this.field,
    required this.trackingType,
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final PlannedSetField field;
  final ExerciseTrackingType trackingType;
  final String label;
  final num? value;
  final ValueChanged<num?>? onChanged;

  bool get usesMinutesSeconds =>
      usesSetMinutesSeconds(field: field, trackingType: trackingType);

  static const _maximumKilometers = double.maxFinite / metersPerKilometer;

  Future<void> _editValue(BuildContext context) {
    final isDistance = field == PlannedSetField.distanceMeters;
    void changeValue(num? value) {
      if (!context.mounted) return;

      final storedValue = isDistance && value != null
          ? value * metersPerKilometer
          : value;
      onChanged?.call(storedValue);
    }

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        if (usesMinutesSeconds) {
          return AppDurationValueSheet(
            initialSeconds: value as int?,
            onChanged: changeValue,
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
          initialValue: setDisplayValue(field: field, value: value),
          allowsDecimal: isDistance || field == PlannedSetField.weightKg,
          wheelValues: wheelValues,
          onChanged: changeValue,
          maximumValue: isDistance ? _maximumKilometers : null,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final displayValue = formatSetValue(
      field: field,
      trackingType: trackingType,
      value: value,
      locale: locale,
    );
    return Tooltip(
      message: label,
      child: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: colors.surfaceContainerLow,
          disabledBackgroundColor: colors.surfaceContainerLow,
          foregroundColor: colors.onSurface,

          minimumSize: const Size(0, 36),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.textFieldRadius),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.relatedItemGap,
            vertical: 4,
          ),
        ),
        onPressed: onChanged == null ? null : () => _editValue(context),
        child: Text(
          displayValue,
          textAlign: TextAlign.center,
          textDirection: usesMinutesSeconds ? TextDirection.ltr : null,
          style: theme.textTheme.titleSmall,
        ),
      ),
    );
  }
}
