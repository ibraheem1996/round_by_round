import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/navigation/app_route_guard.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/design_system/app_spacing.dart';
import '../../../../shared/design_system/app_text_scale_limits.dart';
import '../../../../shared/widgets/app_page_frame.dart';
import '../../../../shared/widgets/app_toolbar_title.dart';
import 'exercise_catalog_cubit.dart';
import 'widgets/exercise_catalog_header.dart';
import 'widgets/exercise_catalog_results.dart';

class ExerciseCatalogPage extends StatefulWidget {
  const ExerciseCatalogPage({
    this.excludedExerciseIds,
    this.isReplacing = false,
    super.key,
  });

  /// A non-null set opens the catalog as an exercise picker.
  final Set<String>? excludedExerciseIds;
  final bool isReplacing;

  @override
  State<ExerciseCatalogPage> createState() => _ExerciseCatalogPageState();
}

class _ExerciseCatalogPageState extends State<ExerciseCatalogPage> {
  final _selectedExerciseIds = <String>{};

  void _exercisePressed(String exerciseId) {
    if (ModalRoute.isCurrentOf(context) != true) return;

    if (widget.excludedExerciseIds == null) {
      context.push(AppRoutes.exerciseDetails(exerciseId));
    } else if (widget.isReplacing) {
      context.pop([exerciseId]);
    } else {
      setState(() {
        if (!_selectedExerciseIds.remove(exerciseId)) {
          _selectedExerciseIds.add(exerciseId);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<ExerciseCatalogCubit>();
    final isPicker = widget.excludedExerciseIds != null;
    final isAdding = isPicker && !widget.isReplacing;
    final title = switch ((isPicker, widget.isReplacing)) {
      (true, true) => l.routineReplaceExercise,
      (true, false) => l.exercisePickerTitle,
      _ => l.exerciseLibrary,
    };

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: isPicker,
        centerTitle: false,
        backgroundColor: isPicker
            ? null
            : Theme.of(context).colorScheme.surfaceContainerLow,
        title: AppToolbarTitle(title),
        actionsPadding: const EdgeInsetsDirectional.only(
          end: AppSpacing.relatedItemGap,
        ),
        actions: [
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: AppTextScaleLimits.toolbar,
            child: Tooltip(
              message: l.customExerciseCreate,
              child: FilledButton(
                onPressed: () => context.push(AppRoutes.exerciseCreate),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.square(kMinInteractiveDimension),
                ),
                child: Text(l.customExerciseCreateAction),
              ),
            ),
          ),
        ],
      ),
      body: AppPageFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.relatedItemGap,
          children: [
            Expanded(
              child: CustomScrollView(
                key: PageStorageKey(
                  isPicker ? 'exercise-picker' : 'exercise-catalog',
                ),
                slivers: [
                  SliverToBoxAdapter(
                    child: ExerciseCatalogHeader(showTitle: !isPicker),
                  ),
                  BlocBuilder<ExerciseCatalogCubit, ExerciseCatalogState>(
                    builder: (context, state) => ExerciseCatalogResults(
                      state: state,
                      onRetry: cubit.load,
                      onExercisePressed: _exercisePressed,
                      excludedExerciseIds:
                          widget.excludedExerciseIds ?? const {},
                      selectedExerciseIds: isAdding
                          ? _selectedExerciseIds
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            if (isAdding)
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: AppTextScaleLimits.compactButton,
                child: FilledButton(
                  onPressed: _selectedExerciseIds.isEmpty
                      ? null
                      : () {
                          if (ModalRoute.isCurrentOf(context) == true) {
                            context.pop(_selectedExerciseIds.toList());
                          }
                        },
                  child: Text(l.exercisePickerAdd(_selectedExerciseIds.length)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
