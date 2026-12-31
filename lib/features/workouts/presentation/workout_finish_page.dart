import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/design_system/app_icon_sizes.dart';
import '../../../shared/design_system/app_radius.dart';
import '../../../shared/design_system/app_spacing.dart';
import '../../../shared/design_system/app_text_scale_value.dart';
import '../../../shared/design_system/app_window_class.dart';
import '../../../shared/widgets/app_bottom_sheet.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_dialog.dart';
import '../../../shared/widgets/app_hours_minutes_sheet.dart';
import '../../../shared/widgets/app_page_frame.dart';
import '../../../shared/widgets/app_switch.dart';
import '../../../shared/widgets/app_toolbar_title.dart';
import '../../routines/domain/routine.dart';
import '../domain/source_routine_update.dart';
import '../domain/workout_finish.dart';
import '../domain/workout_repository.dart';
import '../domain/workout_session.dart';
import '../domain/workout_summary.dart';
import 'cubit/active_workout_cubit.dart';
import 'cubit/active_workout_state.dart';
import 'discard_workout.dart';
import 'widgets/workout_start_date_sheet.dart';

class WorkoutFinishPage extends StatefulWidget {
  const WorkoutFinishPage({
    required this.workout,
    required this.onWorkoutClosed,
    super.key,
  });

  final WorkoutFinishReady workout;
  final VoidCallback onWorkoutClosed;

  @override
  State<WorkoutFinishPage> createState() => _WorkoutFinishPageState();
}

class _WorkoutFinishPageState extends State<WorkoutFinishPage> {
  late final WorkoutSummary _summary;

  late String _name;
  late DateTime _startedAt;
  late Duration _duration;

  bool _removeIncomplete = false;
  bool _saveAsRoutine = false;
  bool _updateRoutineValues = true;
  bool _updateRoutinePlan = false;
  late final Future<SourceRoutineForFinish?> _sourceRoutine;

  bool get _startedFromRoutine =>
      widget.workout.session.source == WorkoutSource.routine;

  @override
  void initState() {
    super.initState();

    final session = widget.workout.session;

    _summary = calculateWorkoutSummary(session);
    _name = session.name;
    _startedAt = session.startedAt.toLocal();
    _duration = session.elapsedAt(DateTime.now());
    if (_startedFromRoutine) {
      _sourceRoutine = context.read<ActiveWorkoutCubit>().findSourceRoutine(
        session,
      );
    }
  }

  Future<void> _editDate() async {
    var selectedDate = _startedAt;
    final confirmedDate = await AppBottomSheet.show<DateTime>(
      heightFraction: 0.55,
      context: context,
      builder: (_) => WorkoutStartDateSheet(
        startedAt: _startedAt,
        onChanged: (date) => selectedDate = date,
      ),
    );
    if (!mounted) return;

    setState(() {
      _startedAt = confirmedDate ?? selectedDate;
    });
  }

  Future<void> _editDuration() async {
    final strings = AppLocalizations.of(context)!;

    var selectedDuration = _duration;
    final confirmedDuration = await AppBottomSheet.show<Duration>(
      heightFraction: 0.55,
      context: context,
      builder: (_) => AppHoursMinutesSheet(
        initialDuration: _duration,
        confirmLabel: strings.activeWorkoutDone,
        onChanged: (duration) => selectedDuration = duration,
      ),
    );

    if (!mounted) return;

    setState(() {
      _duration = confirmedDuration ?? selectedDuration;
    });
  }

  Future<void> _saveWorkout() async {
    final name = _name.trim();
    if (name.isEmpty) return;
    final cubit = context.read<ActiveWorkoutCubit>();

    FocusScope.of(context).unfocus();
    final excludedExerciseIds = await cubit.finish(
      workout: widget.workout,
      name: name,
      startedAt: _startedAt,
      duration: _duration,
      removeIncomplete: _removeIncomplete,
      saveAsRoutine: _saveAsRoutine,
      updateRoutineValues: _startedFromRoutine && _updateRoutineValues,
      updateRoutinePlan: _startedFromRoutine && _updateRoutinePlan,
    );
    if (!mounted ||
        cubit.isClosed ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final strings = AppLocalizations.of(context)!;
    if (excludedExerciseIds == null) {
      await AppDialog.alert(
        context: context,
        title: strings.workoutFinishSaveFailed,
        closeLabel: strings.activeWorkoutClose,
      );
      return;
    }

    if (excludedExerciseIds.isNotEmpty) {
      final languageCode = Localizations.localeOf(context).languageCode;
      final excludedExerciseNames = [
        for (final exercise in widget.workout.session.exercises)
          if (excludedExerciseIds.contains(exercise.exerciseId))
            languageCode == 'ar' ? exercise.nameAr : exercise.nameEn,
      ];
      await AppDialog.alert(
        context: context,
        title: strings.workoutFinishRoutineExercisesExcluded,
        message: excludedExerciseNames.join('\n'),
        closeLabel: strings.activeWorkoutClose,
      );
    }
    if (mounted &&
        !cubit.isClosed &&
        ModalRoute.of(context)?.isCurrent == true) {
      widget.onWorkoutClosed();
    }
  }

  Future<void> _discardWorkout() async {
    final discarded = await confirmDiscardWorkout(
      context: context,
      workoutId: widget.workout.session.id,
    );

    if (mounted && discarded) {
      widget.onWorkoutClosed();
    }
  }

  String _formatDuration({
    required Duration duration,
    required String localeName,
    bool includeSeconds = false,
  }) {
    final twoDigitsFormat = NumberFormat('00', localeName);

    final hours = twoDigitsFormat.format(duration.inHours);

    final minutes = twoDigitsFormat.format(duration.inMinutes % 60);

    if (!includeSeconds) {
      return '\u2066$hours:$minutes\u2069';
    }

    final seconds = twoDigitsFormat.format(duration.inSeconds % 60);

    return '\u2066$hours:$minutes:$seconds\u2069';
  }

  Widget _buildSummaryCards({
    required AppLocalizations strings,
    required bool isWriting,
  }) {
    final decimalFormat = NumberFormat.decimalPatternDigits(
      locale: strings.localeName,
      decimalDigits: 2,
    )..minimumFractionDigits = 0;

    final integerFormat = NumberFormat.decimalPattern(strings.localeName);

    final hasCompletedStrengthSets = _summary.strengthMainSets > 0;

    const gap = AppSpacing.relatedItemGap;

    final summaryCards = <Widget>[
      _WorkoutSummaryCard(
        title: strings.workoutFinishDuration,
        icon: Icons.timer_outlined,
        value: _formatDuration(
          duration: _duration,
          localeName: strings.localeName,
        ),
        onTap: _editDuration,
        enabled: !isWriting,
      ),
    ];

    // Strength cards.
    if (hasCompletedStrengthSets) {
      summaryCards.addAll([
        _WorkoutSummaryCard(
          title: strings.workoutFinishVolume,
          icon: Icons.fitness_center,
          value: decimalFormat.format(_summary.volumeKg),
        ),
        _WorkoutSummaryCard(
          title: strings.workoutFinishReps,
          icon: Icons.repeat,
          value: integerFormat.format(_summary.reps),
          supportingText: strings.workoutFinishOutOf(_summary.totalReps),
        ),
        _WorkoutSummaryCard(
          title: strings.workoutFinishMainSets,
          icon: Icons.checklist,
          value: integerFormat.format(_summary.strengthMainSets),
          supportingText: strings.workoutFinishOutOf(
            _summary.totalStrengthMainSets,
          ),
        ),
      ]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            const minimumWidthForTwoColumns =
                AppWindowClass.mediumBreakpoint / 2 + gap;

            final hasEnoughWidth =
                constraints.maxWidth >= minimumWidthForTwoColumns;

            final hasLargeText = AppTextScaleValue.isLargeOrHigher(context);

            final useTwoColumns = hasEnoughWidth && !hasLargeText;

            if (!useTwoColumns) {
              return Column(
                spacing: gap,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: summaryCards,
              );
            }

            return Column(
              spacing: gap,
              children: [
                for (var index = 0; index < summaryCards.length; index += 2)
                  IntrinsicHeight(
                    child: Row(
                      spacing: gap,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: summaryCards[index]),
                        Expanded(
                          child: index + 1 < summaryCards.length
                              ? summaryCards[index + 1]
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),

        // Cardio summary.
        if (_summary.hasCardio)
          MediaQuery.removePadding(
            context: context,
            removeLeft: true,
            removeRight: true,
            child: Card(
              margin: EdgeInsets.zero,
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.directions_run),
                    title: Text(strings.workoutFinishCardioDuration),
                    trailing: Text(
                      _formatDuration(
                        duration: Duration(seconds: _summary.cardioSeconds),
                        localeName: strings.localeName,
                        includeSeconds: true,
                      ),
                    ),
                  ),

                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.route_outlined),
                    title: Text(strings.workoutFinishCardioDistance),
                    trailing: Text(
                      decimalFormat.format(_summary.cardioMeters / 1000),
                    ),
                  ),

                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.checklist),
                    title: Text(strings.workoutFinishMainSets),
                    subtitle: Text(
                      strings.workoutFinishOutOf(_summary.totalCardioMainSets),
                    ),
                    trailing: Text(
                      integerFormat.format(_summary.cardioMainSets),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSourceRoutineCard({
    required AppLocalizations strings,
    required bool isWriting,
  }) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.titleToBodyGap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.relatedItemGap,
          children: [
            Text(
              strings.workoutFinishSourceRoutine,
              style: context.appTypography.routineCardTitle,
            ),
            FutureBuilder<SourceRoutineForFinish?>(
              future: _sourceRoutine,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: CircularProgressIndicator.adaptive(),
                  );
                }
                final source = snapshot.data;
                if (source == null) return Text(strings.routineUnavailable);

                Routine preview({
                  required bool updateValues,
                  required bool updatePlan,
                }) {
                  return applyWorkoutToSourceRoutine(
                    sourceRoutine: source.routine,
                    preparedWorkout: widget.workout.session,
                    updateValues: updateValues,
                    updatePlan: updatePlan,
                    deletedExerciseIds: source.deletedExerciseIds,
                  );
                }

                final selected = preview(
                  updateValues: _updateRoutineValues,
                  updatePlan: _updateRoutinePlan,
                );
                final valuesHaveEffect =
                    selected !=
                    preview(
                      updateValues: !_updateRoutineValues,
                      updatePlan: _updateRoutinePlan,
                    );
                final planHasEffect =
                    selected !=
                    preview(
                      updateValues: _updateRoutineValues,
                      updatePlan: !_updateRoutinePlan,
                    );

                return Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.workoutFinishUpdateRoutineValues),
                      subtitle: Text(
                        valuesHaveEffect
                            ? strings
                                  .workoutFinishUpdateRoutineValuesDescription
                            : strings.workoutFinishRoutineNoChanges,
                      ),
                      trailing: AppSwitch(
                        value: _updateRoutineValues,
                        onChanged: valuesHaveEffect && !isWriting
                            ? (value) =>
                                  setState(() => _updateRoutineValues = value)
                            : null,
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.workoutFinishUpdateRoutinePlan),
                      subtitle: Text(
                        planHasEffect
                            ? strings.workoutFinishUpdateRoutinePlanDescription
                            : strings.workoutFinishRoutineNoChanges,
                      ),
                      trailing: AppSwitch(
                        value: _updateRoutinePlan,
                        onChanged: planHasEffect && !isWriting
                            ? (value) =>
                                  setState(() => _updateRoutinePlan = value)
                            : null,
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final material = MaterialLocalizations.of(context);

    final workout = widget.workout;

    final hasIncomplete =
        workout.incompleteMainSets > 0 || workout.incompleteDrops > 0;

    final isWriting = context.select((ActiveWorkoutCubit cubit) {
      final state = cubit.state;
      return state is WorkoutReady && state.writing != null;
    });

    return PopScope(
      canPop: !isWriting,
      child: Scaffold(
        appBar: AppBar(
          leading: AppButton.back(
            onPressed: isWriting ? null : () => Navigator.of(context).pop(),
          ),
          title: AppToolbarTitle(strings.workoutFinishTitle),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.relatedItemGap,
              ),
              child: AppButton.toolbar(
                label: AppTextScaleValue.isLargeOrHigher(context)
                    ? strings.workoutFinishSaveShort
                    : strings.workoutFinishSave,
                onPressed: isWriting || _name.trim().isEmpty
                    ? null
                    : _saveWorkout,
              ),
            ),
          ],
        ),
        body: AppPageFrame(
          maxContentWidth: AppWindowClass.expandedBreakpoint,
          child: ListView(
            children: [
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.titleToBodyGap),
                  child: Column(
                    children: [
                      TextFormField(
                        readOnly: isWriting,
                        initialValue: _name,
                        onChanged: (name) => setState(() => _name = name),
                        decoration: InputDecoration(
                          labelText: strings.activeWorkoutName,
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: Theme.of(context).colorScheme.primary
                                  .withValues(alpha: .7),
                            ),
                          ),
                        ),

                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (name) {
                          if (name == null || name.trim().isEmpty) {
                            return strings.activeWorkoutNameRequired;
                          }

                          return null;
                        },
                      ),
                      MediaQuery.removePadding(
                        context: context,
                        removeLeft: true,
                        removeRight: true,
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(strings.workoutFinishDate),
                          subtitle: Text(material.formatFullDate(_startedAt)),
                          trailing: Icon(
                            Icons.edit_calendar_outlined,
                            size: AppIconSizes.summaryCard(context),
                          ),
                          onTap: isWriting ? null : _editDate,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.sectionGap),

              _buildSummaryCards(strings: strings, isWriting: isWriting),

              const SizedBox(height: AppSpacing.sectionGap),

              MediaQuery.removePadding(
                context: context,
                removeLeft: true,
                removeRight: true,
                child: Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    title: Text(strings.workoutFinishRemoveIncomplete),
                    subtitle: Text(
                      strings.workoutFinishIncompleteCounts(
                        workout.incompleteMainSets,
                        workout.incompleteDrops,
                      ),
                    ),
                    trailing: AppSwitch(
                      value: _removeIncomplete,
                      onChanged: hasIncomplete && !isWriting
                          ? (value) {
                              setState(() {
                                _removeIncomplete = value;
                              });
                            }
                          : null,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.sectionGap),

              if (workout.session.source == WorkoutSource.empty) ...[
                MediaQuery.removePadding(
                  context: context,
                  removeLeft: true,
                  removeRight: true,
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      title: Text(strings.workoutFinishSaveAsRoutine),
                      trailing: AppSwitch(
                        value: _saveAsRoutine,
                        onChanged: isWriting
                            ? null
                            : (value) => setState(() => _saveAsRoutine = value),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGap),
              ],

              if (_startedFromRoutine) ...[
                _buildSourceRoutineCard(strings: strings, isWriting: isWriting),
                const SizedBox(height: AppSpacing.sectionGap),
              ],

              AppButton.destructive(
                label: strings.activeWorkoutDiscard,
                onPressed: isWriting ? null : _discardWorkout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkoutSummaryCard extends StatelessWidget {
  const _WorkoutSummaryCard({
    required this.title,
    required this.icon,
    required this.value,
    this.supportingText,
    this.onTap,
    this.enabled = true,
  });

  final String title;
  final IconData icon;
  final String value;
  final String? supportingText;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final typography = context.appTypography;
    final colors = Theme.of(context).colorScheme;

    final supportingText = this.supportingText;
    final isDurationCard = onTap != null;

    return Card(
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.cardRadius),
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.titleToBodyGap),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: AppSpacing.relatedItemGap,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.relatedItemGap,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.relatedItemGap),
                      child: Icon(
                        icon,
                        size: AppIconSizes.summaryCard(context),
                        color: isDurationCard
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Text(title, style: typography.summaryLabel),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.relatedItemGap,
                children: [
                  if (isDurationCard)
                    Wrap(
                      spacing: AppSpacing.compactItemGap,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          value,
                          style: typography.summaryValue.copyWith(
                            color: colors.primary,
                          ),
                        ),
                        Icon(Icons.edit_outlined, color: colors.primary),
                      ],
                    )
                  else
                    Text(value, style: typography.summaryValue),
                  if (supportingText != null)
                    Text(supportingText, style: typography.summaryDetail),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
