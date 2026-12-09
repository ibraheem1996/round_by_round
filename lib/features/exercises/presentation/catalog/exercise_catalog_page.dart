import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_page_frame.dart';
import 'exercise_catalog_cubit.dart';
import 'widgets/exercise_catalog_header.dart';
import 'widgets/exercise_catalog_results.dart';

class ExerciseCatalogPage extends StatelessWidget {
  const ExerciseCatalogPage({this.excludedExerciseIds, super.key});

  /// A non-null set opens the catalog as a single-exercise picker.
  final Set<String>? excludedExerciseIds;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    final isPicker = excludedExerciseIds != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isPicker ? l.exercisePickerTitle : l.exerciseLibrary),
        actions: [
          if (!isPicker)
            IconButton(
              tooltip: l.customExerciseCreate,
              icon: const Icon(Icons.add),
              onPressed: () => context.pushNamed('exercise-create'),
            ),
        ],
      ),
      body: AppPageFrame(
        child: CustomScrollView(
          key: PageStorageKey(
            isPicker ? 'exercise-picker' : 'exercise-catalog',
          ),
          slivers: [
            SliverToBoxAdapter(
              child: ExerciseCatalogHeader(showTitle: !isPicker),
            ),
            _CatalogResults(excludedExerciseIds: excludedExerciseIds),
          ],
        ),
      ),
    );
  }
}

class _CatalogResults extends StatelessWidget {
  const _CatalogResults({required this.excludedExerciseIds});

  final Set<String>? excludedExerciseIds;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ExerciseCatalogCubit>();

    return BlocBuilder<ExerciseCatalogCubit, ExerciseCatalogState>(
      builder: (context, state) => ExerciseCatalogResults(
        state: state,
        onRetry: cubit.load,
        excludedExerciseIds: excludedExerciseIds ?? const {},
        onExercisePressed: (id) {
          if (excludedExerciseIds != null) {
            if (ModalRoute.isCurrentOf(context) == true) context.pop(id);
            return;
          }
          context.pushNamed(
            'exercise-details',
            pathParameters: {'exerciseId': id},
          );
        },
      ),
    );
  }
}
