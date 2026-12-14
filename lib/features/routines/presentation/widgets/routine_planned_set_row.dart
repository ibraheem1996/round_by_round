import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_icon_sizes.dart';
import '../../../../shared/design_system/app_radius.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/design_system/app_text_scale_limits.dart';
import '../../../../shared/design_system/app_text_scale_value.dart';
import '../../../../shared/widgets/app_page_frame.dart';
import '../../../../shared/widgets/app_safe_area.dart';
import '../../../../shared/widgets/app_wheel_picker.dart';
import '../../../exercises/domain/exercise_definition.dart';
import '../../domain/routine.dart';
import '../cubit/routine_editor_cubit.dart';

class RoutinePlannedSetRow extends StatelessWidget {
  const RoutinePlannedSetRow({
    required this.exerciseId,
    required this.trackingType,
    required this.set,
    required this.position,
    required this.isSaving,
    super.key,
  });

  final String exerciseId;
  final ExerciseTrackingType trackingType;
  final PlannedSet set;
  final int position;
  final bool isSaving;

  Future<void> _editValue(
    BuildContext context, {
    required PlannedSetField field,
    required String label,
  }) async {
    final editor = context.read<RoutineEditorCubit>();
    final editedValue = await showModalBottomSheet<({num? value})>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SetValueSheet(
        field: field,
        initialValue: set.valueFor(field),
        label: label,
      ),
    );
    if (editedValue == null ||
        !context.mounted ||
        ModalRoute.isCurrentOf(context) != true ||
        editor.isClosed) {
      return;
    }

    editor.changeSetValue(
      exerciseId: exerciseId,
      setId: set.setId,
      field: field,
      value: editedValue.value,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final numbers = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    )..maximumFractionDigits = 6;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final stringsByField = {
      PlannedSetField.weightKg: switch (trackingType) {
        ExerciseTrackingType.assistedReps => strings.routineAssistance,
        ExerciseTrackingType.bodyweightAddedReps ||
        ExerciseTrackingType.durationOptionalWeight =>
          strings.routineAddedWeight,
        _ => strings.routineWeight,
      },
      PlannedSetField.reps: strings.routineReps,
      PlannedSetField.durationSeconds: strings.routineDurationSeconds,
    };
    const fieldRadius = BorderRadius.all(
      Radius.circular(AppRadius.textFieldRadius),
    );
    final fieldStyle = TextButton.styleFrom(
      backgroundColor: colors.surfaceContainerLow,
      disabledBackgroundColor: colors.surfaceContainerLow,
      foregroundColor: colors.onSurface,
      shape: const RoundedRectangleBorder(borderRadius: fieldRadius),
      minimumSize: const Size.fromHeight(kMinInteractiveDimension),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.relatedItemGap,
        vertical: AppSpacing.compactItemGap,
      ),
    );
    final fields = [
      for (final field in trackingType.resistanceFields)
        TextButton(
          style: fieldStyle,
          onPressed: isSaving
              ? null
              : () => _editValue(
                  context,
                  field: field,
                  label: stringsByField[field]!,
                ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.compactItemGap,
            children: [
              Text(
                stringsByField[field]!,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall!.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              Text(
                switch (set.valueFor(field)) {
                  final value? => numbers.format(value),
                  null => '—',
                },
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall,
              ),
            ],
          ),
        ),
    ];
    final textScale = AppTextScaleValue.scaleFactor(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: fieldRadius,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: AppSpacing.relatedItemGap,
          top: AppSpacing.compactItemGap,
          bottom: AppSpacing.compactItemGap,
        ),
        child: Row(
          children: [
            DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.surfaceContainerHigh,
                shape: const StadiumBorder(),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.badgeHorizontalPadding,
                  vertical: AppSpacing.compactItemGap,
                ),
                child: Text(
                  numbers.format(position),
                  style: theme.textTheme.labelMedium!.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.relatedItemGap),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 210 * textScale),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      if (fields.length == 1 ||
                          constraints.maxWidth < 186 * textScale) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.compactItemGap,
                          children: fields,
                        );
                      }
                      return Row(
                        spacing: AppSpacing.compactItemGap,
                        children: [
                          for (final field in fields) Expanded(child: field),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: strings.routineRemoveSet,
              color: colors.onSurfaceVariant,
              iconSize: AppIconSizes.compactControl(context),
              onPressed: isSaving
                  ? null
                  : () {
                      context.read<RoutineEditorCubit>().removeSet(
                        exerciseId: exerciseId,
                        setId: set.setId,
                      );
                    },
              icon: const Icon(Icons.close, applyTextScaling: false),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetValueSheet extends StatefulWidget {
  const _SetValueSheet({
    required this.field,
    required this.initialValue,
    required this.label,
  });

  final PlannedSetField field;
  final num? initialValue;
  final String label;

  @override
  State<_SetValueSheet> createState() => _SetValueSheetState();
}

class _SetValueSheetState extends State<_SetValueSheet> {
  final _formKey = GlobalKey<FormState>();
  late final List<num?> _wheelValues;
  late final FixedExtentScrollController _wheel;
  late final TextEditingController _number;
  num? _selected;
  bool _enteringNumber = false;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialValue;
    _number = TextEditingController(text: _selected?.toString());
    final count = switch (widget.field) {
      PlannedSetField.weightKg => 601,
      PlannedSetField.reps => 201,
      PlannedSetField.durationSeconds => 601,
    };
    _wheelValues = [
      null,
      for (var index = 0; index < count; index++)
        widget.field == PlannedSetField.weightKg ? index / 2 : index,
    ];
    final selected = _selected;
    if (selected != null && !_wheelValues.contains(selected)) {
      final afterSelected = _wheelValues.indexWhere(
        (value) => value != null && value > selected,
      );
      _wheelValues.insert(
        afterSelected < 0 ? _wheelValues.length : afterSelected,
        selected,
      );
    }
    _wheel = FixedExtentScrollController(
      initialItem: _wheelValues.indexOf(selected),
    );
  }

  @override
  void dispose() {
    _number.dispose();
    _wheel.dispose();
    super.dispose();
  }

  num? _parseNumber() {
    final normalized = _number.text
        .trim()
        .replaceAll('٫', '.')
        .replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (match) {
          final code = match[0]!.codeUnitAt(0);
          return (code >= 0x06F0 ? code - 0x06F0 : code - 0x0660).toString();
        });
    if (normalized.isEmpty || normalized.startsWith('-')) return null;
    final num? value = widget.field == PlannedSetField.weightKg
        ? double.tryParse(normalized)
        : int.tryParse(normalized, radix: 10);
    return value != null && value.isFinite && value >= 0 ? value : null;
  }

  void _apply() {
    if (_enteringNumber && !_formKey.currentState!.validate()) return;
    final value = _enteringNumber ? _parseNumber() : _selected;
    Navigator.of(context).pop((value: value));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final numbers = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    )..maximumFractionDigits = 6;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: AppSafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Align(
              alignment: Alignment.topCenter,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: SingleChildScrollView(
                  padding: AppScreenInsets.resolve(constraints),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppSpacing.relatedItemGap,
                      children: [
                        Text(
                          widget.label,
                          style: context.appTypography.routineSectionTitle,
                        ),
                        if (_enteringNumber)
                          MediaQuery.withClampedTextScaling(
                            maxScaleFactor: AppTextScaleLimits.textField,
                            child: TextFormField(
                              controller: _number,
                              autofocus: true,
                              keyboardType: TextInputType.numberWithOptions(
                                decimal:
                                    widget.field == PlannedSetField.weightKg,
                              ),
                              decoration: InputDecoration(
                                labelText: widget.label,
                              ),
                              onFieldSubmitted: (_) => _apply(),
                              validator: (_) => _parseNumber() == null
                                  ? strings.routineInvalidSetValue
                                  : null,
                            ),
                          )
                        else ...[
                          AppWheelPicker(
                            controller: _wheel,
                            itemExtent: 48,
                            visibleItemCount: constraints.maxHeight < 310
                                ? 3
                                : 5,
                            itemCount: _wheelValues.length,
                            enableSound: false,
                            onSelectedItemChanged: (index) =>
                                _selected = _wheelValues[index],
                            itemBuilder: (context, index) {
                              final value = _wheelValues[index];
                              return Center(
                                child: Text(
                                  value == null ? '—' : numbers.format(value),
                                ),
                              );
                            },
                          ),
                          TextButton.icon(
                            onPressed: () {
                              _number.text = _selected?.toString() ?? '';
                              setState(() => _enteringNumber = true);
                            },
                            icon: const Icon(Icons.keyboard_outlined),
                            label: Text(strings.routineEnterSetValue),
                          ),
                        ],
                        OverflowBar(
                          alignment: MainAxisAlignment.spaceBetween,
                          spacing: AppSpacing.relatedItemGap,
                          overflowSpacing: AppSpacing.compactItemGap,
                          children: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.of(context)
                                      .pop<({num? value})>((value: null)),
                              child: Text(strings.routineClearSetValue),
                            ),
                            FilledButton(
                              onPressed: _apply,
                              child: Text(strings.routineApplySetValue),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
