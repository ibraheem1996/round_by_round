import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_typography.dart';
import '../../../../app/navigation/app_route_guard.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/design_system/app_text_scale_limits.dart';
import '../../../../shared/widgets/app_page_frame.dart';
import '../../../../shared/widgets/app_toolbar_title.dart';
import '../../domain/exercise_definition.dart';
import '../catalog/exercise_catalog_labels.dart';
import 'custom_exercise_cubit.dart';

enum CustomExerciseMode { create, edit, details }

class CustomExercisePage extends StatelessWidget {
  const CustomExercisePage({required this.mode, super.key});

  final CustomExerciseMode mode;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return BlocConsumer<CustomExerciseCubit, CustomExerciseState>(
      listenWhen: (previous, current) => previous.action != current.action,
      listener: (context, state) {
        switch (state.action) {
          case CustomExerciseAction.completed:
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.exerciseCatalog);
            }
          case CustomExerciseAction.failed:
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l.customExerciseActionFailed)),
            );
          case CustomExerciseAction.idle:
          case CustomExerciseAction.working:
            break;
        }
      },
      builder: (context, state) {
        final title = switch (mode) {
          CustomExerciseMode.create => l.customExerciseCreate,
          CustomExerciseMode.edit => l.customExerciseEdit,
          CustomExerciseMode.details => l.exerciseLibrary,
        };
        final exercise = state.exercise;
        final busy = state.action == CustomExerciseAction.working;
        return PopScope(
          canPop: !busy,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: mode == CustomExerciseMode.create
                  ? Theme.of(context).colorScheme.surfaceContainerLow
                  : null,
              title: AppToolbarTitle(title),
            ),
            body: AppPageFrame(
              maxContentWidth: 720,
              child: switch (mode) {
                _ when state.loading => const Center(
                  child: CircularProgressIndicator.adaptive(),
                ),
                CustomExerciseMode.create => _ExerciseForm(busy: busy),
                _ when exercise == null => Center(
                  child: Text(l.customExerciseUnavailable),
                ),
                CustomExerciseMode.edit => _ExerciseForm(
                  exercise: exercise,
                  busy: busy,
                ),
                CustomExerciseMode.details => _ExerciseDetails(
                  exercise: exercise,
                  busy: busy,
                ),
              },
            ),
          ),
        );
      },
    );
  }
}

class _ExerciseForm extends StatefulWidget {
  const _ExerciseForm({required this.busy, this.exercise});

  final ExerciseDefinition? exercise;
  final bool busy;

  @override
  State<_ExerciseForm> createState() => _ExerciseFormState();
}

class _ExerciseFormState extends State<_ExerciseForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.exercise?.customName);
  late final _note = TextEditingController(text: widget.exercise?.note);
  late ExerciseGroup? _group = widget.exercise?.group;
  late ExerciseTrackingType? _tracking = widget.exercise?.trackingType;
  late Equipment? _equipment = widget.exercise?.equipment;

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final busy = widget.busy;
    final exercise = widget.exercise;
    final List<ExerciseGroup> groupOptions;
    if (exercise == null) {
      groupOptions = ExerciseGroup.values;
    } else if (exercise.activity == ExerciseActivity.cardio) {
      groupOptions = const [];
    } else {
      groupOptions = ExerciseGroup.values
          .where((group) => group.activity == exercise.activity)
          .toList();
    }

    return Form(
      key: _form,
      child: ListView(
        children: [
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: AppTextScaleLimits.textField,
            child: TextFormField(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              onChanged: (value) {
                if (value.length > 1) return;
                _form.currentState?.validate();
              },
              controller: _name,
              enabled: !busy,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l.customExerciseName),
              validator: (value) => value == null || value.trim().isEmpty
                  ? l.customExerciseRequired
                  : null,
            ),
          ),
          const SizedBox(height: AppSpacing.relatedItemGap),
          _choice<ExerciseGroup>(
            label: l.customExerciseGroup,
            options: groupOptions,
            selected: _group,
            optionLabel: (value) => groupLabel(l, value),
            onChanged: (value) => setState(() {
              _group = value;
              if (!value.trackingTypes.contains(_tracking)) _tracking = null;
            }),
            required: true,
          ),
          _choice<ExerciseTrackingType>(
            label: l.customExerciseTracking,
            options: exercise == null
                ? _group?.trackingTypes ?? const []
                : const [],
            selected: _tracking,
            optionLabel: (value) => trackingLabel(l, value),
            onChanged: (value) => setState(() => _tracking = value),
            required: true,
          ),
          _choice<Equipment?>(
            label: l.exerciseEquipment,
            options: [null, ...Equipment.values],
            selected: _equipment,
            optionLabel: (value) => value == null
                ? l.customExerciseUnspecifiedEquipment
                : equipmentLabel(l, value),
            onChanged: (value) => setState(() => _equipment = value),
          ),
          const SizedBox(height: AppSpacing.relatedItemGap),
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: AppTextScaleLimits.textField,
            child: TextFormField(
              controller: _note,
              enabled: !busy,
              minLines: 3,
              maxLines: 5,
              decoration: InputDecoration(labelText: l.customExerciseNote),
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          FilledButton(
            onPressed: busy
                ? null
                : () {
                    if (!_form.currentState!.validate()) return;
                    FocusScope.of(context).unfocus();
                    context.read<CustomExerciseCubit>().save(
                      original: widget.exercise,
                      name: _name.text,
                      group: _group!,
                      tracking: _tracking!,
                      equipment: _equipment,
                      note: _note.text,
                    );
                  },
            child: Text(l.customExerciseSave),
          ),
        ],
      ),
    );
  }

  Widget _choice<T>({
    required String label,
    required List<T> options,
    required T? selected,
    required String Function(T) optionLabel,
    required ValueChanged<T> onChanged,
    bool required = false,
  }) {
    final l = AppLocalizations.of(context)!;
    return FormField<T>(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (_) =>
          required && selected == null ? l.customExerciseRequired : null,
      builder: (field) => ListTile(
        title: Text(label),
        subtitle: Text(
          field.errorText ??
              (selected == null
                  ? l.customExerciseChoose
                  : optionLabel(selected)),
          style: field.hasError
              ? TextStyle(color: Theme.of(context).colorScheme.error)
              : null,
        ),
        trailing: options.isEmpty ? null : const Icon(Icons.expand_more),
        onTap: widget.busy || options.isEmpty
            ? null
            : () async {
                final choice = await showModalBottomSheet<({T value})>(
                  context: context,
                  useSafeArea: true,
                  isScrollControlled: true,
                  showDragHandle: true,
                  builder: (context) => FractionallySizedBox(
                    widthFactor: 1,
                    heightFactor: .8,
                    child: AppPageFrame(
                      maxContentWidth: 600,
                      child: ListView(
                        children: [
                          Text(
                            label,
                            style: context.appTypography.catalogSectionTitle,
                          ),
                          for (final value in options)
                            ListTile(
                              title: Text(optionLabel(value)),
                              selected: selected == value,
                              trailing: selected == value
                                  ? const Icon(Icons.check)
                                  : null,
                              onTap: () =>
                                  Navigator.of(context).pop((value: value)),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
                if (!mounted || !field.mounted || choice == null) return;
                field.didChange(choice.value);
                onChanged(choice.value);
              },
      ),
    );
  }
}

class _ExerciseDetails extends StatelessWidget {
  const _ExerciseDetails({required this.exercise, required this.busy});

  final ExerciseDefinition exercise;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return ListView(
      children: [
        Text(
          exercise.displayName(l.localeName),
          style: context.appTypography.pageTitle,
        ),
        const SizedBox(height: AppSpacing.relatedItemGap),
        Text(groupLabel(l, exercise.group)),
        Text(trackingLabel(l, exercise.trackingType)),
        if (exercise.equipment case final equipment?)
          Text(equipmentLabel(l, equipment)),
        if (exercise.note case final note?) ...[
          const SizedBox(height: AppSpacing.sectionGap),
          Text(
            l.customExerciseNote,
            style: context.appTypography.catalogSectionTitle,
          ),
          Text(note),
        ],
        const SizedBox(height: AppSpacing.sectionGap),
        Wrap(
          spacing: AppSpacing.relatedItemGap,
          runSpacing: AppSpacing.relatedItemGap,
          children: [
            FilledButton.tonal(
              onPressed: busy
                  ? null
                  : () => context.push(
                      AppRoutes.exerciseEdit(exercise.exerciseId),
                    ),
              child: Text(l.customExerciseEdit),
            ),
            TextButton(
              onPressed: busy
                  ? null
                  : () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text(l.customExerciseDelete),
                          content: Text(l.customExerciseDeleteConfirm),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: Text(
                                MaterialLocalizations.of(context)
                                    .cancelButtonLabel,
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: Text(l.customExerciseDelete),
                            ),
                          ],
                        ),
                      );
                      if (context.mounted && confirmed == true) {
                        await context.read<CustomExerciseCubit>().remove(
                          exercise.exerciseId,
                        );
                      }
                    },
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: Text(l.customExerciseDelete),
            ),
          ],
        ),
      ],
    );
  }
}
