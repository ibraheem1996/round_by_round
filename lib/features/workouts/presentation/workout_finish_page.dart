import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/design_system/app_responsive_value.dart';
import '../../../shared/design_system/app_spacing.dart';
import '../../../shared/design_system/app_text_scale_limits.dart';
import '../../../shared/widgets/app_bottom_sheet.dart';
import '../../../shared/widgets/app_page_frame.dart';
import '../../../shared/widgets/app_toolbar_title.dart';
import '../domain/workout_finish.dart';
import '../domain/workout_summary.dart';
import 'discard_workout.dart';
import 'widgets/workout_duration.dart';

class WorkoutFinishPage extends StatefulWidget {
  const WorkoutFinishPage({
    required this.workout,
    required this.onDiscarded,
    super.key,
  });

  final WorkoutFinishReady workout;
  final VoidCallback onDiscarded;

  @override
  State<WorkoutFinishPage> createState() => _WorkoutFinishPageState();
}

class _WorkoutFinishPageState extends State<WorkoutFinishPage> {
  late final _summary = calculateWorkoutSummary(widget.workout.session);
  late DateTime _startedAt;
  late Duration _duration;
  bool _removeIncomplete = false;

  @override
  void initState() {
    super.initState();
    _startedAt = widget.workout.session.startedAt.toLocal();
    _duration = widget.workout.session.elapsedAt(DateTime.now());
  }

  Future<void> _editDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startedAt,
      firstDate: DateTime(_startedAt.year - 100),
      lastDate: DateTime(_startedAt.year + 100),
    );
    if (!mounted || date == null) return;

    setState(() {
      _startedAt = date.copyWith(
        hour: _startedAt.hour,
        minute: _startedAt.minute,
      );
    });
  }

  Future<void> _editTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startedAt),
    );
    if (!mounted || time == null) return;

    setState(() {
      _startedAt = _startedAt.copyWith(hour: time.hour, minute: time.minute);
    });
  }

  Future<void> _editDuration() async {
    final strings = AppLocalizations.of(context)!;
    final initialMinutes = _duration.inMinutes;
    var minutes = initialMinutes;
    final selectedMinutes = await AppBottomSheet.show<int>(
      context: context,
      builder: (sheetContext) => AppPageFrame(
        maxContentWidth: 600,
        child: ListView(
          children: [
            Form(
              child: Builder(
                builder: (formContext) => Column(
                  spacing: AppSpacing.relatedItemGap,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      initialValue: initialMinutes.toString(),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: strings.workoutFinishMinutes,
                      ),
                      validator: (text) {
                        final enteredMinutes = int.tryParse(text?.trim() ?? '');
                        if (enteredMinutes == null ||
                            enteredMinutes < 0 ||
                            enteredMinutes > 9999999) {
                          return strings.workoutFinishInvalidMinutes;
                        }
                        minutes = enteredMinutes;
                        return null;
                      },
                    ),
                    AdaptiveButton(
                      label: strings.activeWorkoutDone,
                      onPressed: () {
                        if (Form.of(formContext).validate()) {
                          Navigator.of(sheetContext).pop(minutes);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (!mounted ||
        selectedMinutes == null ||
        selectedMinutes == initialMinutes) {
      return;
    }

    setState(() => _duration = Duration(minutes: selectedMinutes));
  }

  Future<void> _discard() async {
    final discarded = await confirmDiscardWorkout(
      context: context,
      workoutId: widget.workout.session.id,
    );
    if (mounted && discarded) widget.onDiscarded();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final material = MaterialLocalizations.of(context);
    final numbers = NumberFormat.decimalPatternDigits(
      locale: strings.localeName,
      decimalDigits: 2,
    )..minimumFractionDigits = 0;
    final integers = NumberFormat.decimalPattern(strings.localeName);
    final workout = widget.workout;
    final hasIncomplete =
        workout.incompleteMainSets + workout.incompleteDrops > 0;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    final metrics = [
      (
        label: strings.workoutFinishDuration,
        value: formatWorkoutDuration(_duration),
        onPressed: _editDuration,
      ),
      if (_summary.strengthMainSets > 0) ...[
        (
          label: strings.workoutFinishVolume,
          value: numbers.format(_summary.volumeKg),
          onPressed: null,
        ),
        (
          label: strings.workoutFinishReps,
          value: integers.format(_summary.reps),
          onPressed: null,
        ),
        (
          label: strings.workoutFinishMainSets,
          value: integers.format(_summary.strengthMainSets),
          onPressed: null,
        ),
      ],
      if (_summary.hasCardio) ...[
        (
          label: strings.workoutFinishCardioDuration,
          value: formatWorkoutDuration(
            Duration(seconds: _summary.cardioSeconds),
          ),
          onPressed: null,
        ),
        if (_summary.cardioMeters > 0)
          (
            label: strings.workoutFinishCardioDistance,
            value: numbers.format(_summary.cardioMeters / 1000),
            onPressed: null,
          ),
      ],
    ];

    return Scaffold(
      appBar: AppBar(
        title: AppToolbarTitle(strings.workoutFinishTitle),
        actions: [
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: AppTextScaleLimits.toolbar,
            child: SizedBox(
              width: 100,
              child: AdaptiveButton(
                label: strings.workoutFinishSave,
                enabled: false,
                onPressed: null,
                style: AdaptiveButtonStyle.glass,
              ),
            ),
          ),
        ],
      ),
      body: AppPageFrame(
        maxContentWidth: 840,
        child: ListView(
          children: [
            TextFormField(
              initialValue: workout.session.name,
              decoration: InputDecoration(labelText: strings.activeWorkoutName),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (text) => text == null || text.trim().isEmpty
                  ? strings.activeWorkoutNameRequired
                  : null,
            ),
            ListTile(
              title: Text(strings.workoutFinishDate),
              subtitle: Text(material.formatFullDate(_startedAt)),
              onTap: _editDate,
            ),
            ListTile(
              title: Text(strings.workoutFinishTime),
              subtitle: Text(
                material.formatTimeOfDay(
                  TimeOfDay.fromDateTime(_startedAt),
                  alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(
                    context,
                  ),
                ),
              ),
              onTap: _editTime,
            ),
            const SizedBox(height: AppSpacing.relatedItemGap),
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = AppSpacing.relatedItemGap;
                final twoColumns =
                    !AppResponsiveValue.isCompact(context) &&
                    MediaQuery.textScalerOf(context).scale(16) <= 32;
                final width = twoColumns
                    ? (constraints.maxWidth - gap) / 2
                    : constraints.maxWidth;

                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final metric in metrics)
                      SizedBox(
                        width: width,
                        child: Card(
                          margin: EdgeInsets.zero,
                          child: ListTile(
                            title: Text(metric.label),
                            subtitle: Text(
                              metric.value,
                              style: textTheme.titleLarge,
                            ),
                            trailing: metric.onPressed == null
                                ? null
                                : const Icon(Icons.edit),
                            onTap: metric.onPressed,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.relatedItemGap),
            ListTile(
              title: Text(strings.workoutFinishRemoveIncomplete),
              subtitle: Text(
                strings.workoutFinishIncompleteCounts(
                  workout.incompleteMainSets,
                  workout.incompleteDrops,
                ),
              ),
              trailing: AdaptiveSwitch(
                value: _removeIncomplete,
                onChanged: hasIncomplete
                    ? (value) => setState(() => _removeIncomplete = value)
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.relatedItemGap),
            AdaptiveButton(
              label: strings.activeWorkoutDiscard,
              color: colors.error,
              style: AdaptiveButtonStyle.prominentGlass,
              onPressed: _discard,
            ),
          ],
        ),
      ),
    );
  }
}
