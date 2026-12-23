import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_icon_sizes.dart';
import '../../../../shared/design_system/app_radius.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/design_system/app_text_scale_value.dart';
import '../../../../shared/widgets/app_swipe_action_row.dart';
import '../../../exercises/domain/exercise_definition.dart';
import '../../../exercises/set_field_formatting.dart';
import 'routine_set_value_field.dart';

class RoutinePlannedSetHeader extends StatelessWidget {
  const RoutinePlannedSetHeader({required this.trackingType, super.key});

  final ExerciseTrackingType trackingType;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return _SetColumns(
      leading: const SizedBox.shrink(),
      cells: [
        for (final field in trackingType.setFields)
          Text(
            setFieldLabel(
              strings: strings,
              trackingType: trackingType,
              field: field,
            ),
            textAlign: TextAlign.center,
            style: style,
          ),
      ],
    );
  }
}

class RoutinePlannedSetRow extends StatelessWidget {
  const RoutinePlannedSetRow({
    required this.trackingType,
    required this.readValue,
    required this.position,
    required this.isSaving,
    required this.onValueChanged,
    required this.onRemove,
    this.onAddDrop,
    super.key,
  });

  final ExerciseTrackingType trackingType;
  final num? Function(PlannedSetField field) readValue;
  final int position;
  final bool isSaving;
  final void Function(PlannedSetField field, num? value) onValueChanged;
  final VoidCallback onRemove;
  final VoidCallback? onAddDrop;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final number = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    ).format(position);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDrop = onAddDrop == null;
    const radius = BorderRadius.all(Radius.circular(AppRadius.textFieldRadius));

    return ClipRRect(
      borderRadius: radius,
      child: AppSwipeActionRow(
        enabled: !isSaving,
        action: Tooltip(
          message: isDrop
              ? strings.routineRemoveDrop
              : strings.routineRemoveSet,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
              shape: const RoundedRectangleBorder(),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.compactItemGap,
              ),
            ),
            onPressed: isSaving ? null : onRemove,
            child: Text(MaterialLocalizations.of(context).deleteButtonTooltip),
          ),
        ),
        child: ColoredBox(
          color: isDrop
              ? colors.primary.withValues(alpha: .2)
              : colors.surfaceContainer,
          child: _SetColumns(
            leading: _SetNumber(
              label: number,
              position: position,
              isSaving: isSaving,
              onAddDrop: onAddDrop,
            ),
            cells: [
              for (final field in trackingType.setFields)
                RoutineSetValueField(
                  field: field,
                  trackingType: trackingType,
                  label: setFieldLabel(
                    strings: strings,
                    trackingType: trackingType,
                    field: field,
                  ),
                  value: readValue(field),
                  onChanged: isSaving
                      ? null
                      : (value) => onValueChanged(field, value),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SetColumns extends StatelessWidget {
  const _SetColumns({required this.leading, required this.cells});

  final Widget leading;
  final List<Widget> cells;

  @override
  Widget build(BuildContext context) {
    final textScale = AppTextScaleValue.scaleFactor(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.compactItemGap,
        vertical: 2,
      ),
      child: Row(
        spacing: AppSpacing.relatedItemGap,
        children: [
          SizedBox(width: 58 + 12 * (textScale - 1), child: leading),
          for (final cell in cells) Expanded(child: cell),
        ],
      ),
    );
  }
}

class _SetNumber extends StatelessWidget {
  const _SetNumber({
    required this.label,
    required this.position,
    required this.isSaving,
    required this.onAddDrop,
  });

  final String label;
  final int position;
  final bool isSaving;
  final VoidCallback? onAddDrop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final strings = AppLocalizations.of(context)!;
    final addDrop = onAddDrop;
    if (addDrop == null) {
      return Text(
        'D$label',
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        style: theme.textTheme.labelMedium?.copyWith(color: colors.primary),
      );
    }
    return PopupMenuButton<_SetAction>(
      enabled: !isSaving,
      tooltip: strings.routineSetActions(position),
      onSelected: (_) => addDrop(),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _SetAction.addDrop,
          child: Text(strings.routineAddDrop),
        ),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: 36),
        decoration: ShapeDecoration(
          color: colors.surfaceContainerHigh,
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(child: Text(label, style: theme.textTheme.labelMedium)),
            Icon(
              Icons.arrow_drop_down,
              size: AppIconSizes.compactControl(context),
              color: colors.primary,
              applyTextScaling: false,
            ),
          ],
        ),
      ),
    );
  }
}

enum _SetAction { addDrop }
