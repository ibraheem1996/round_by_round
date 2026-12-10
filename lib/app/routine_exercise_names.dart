import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/exercises/domain/exercise_definition.dart';
import '../features/exercises/presentation/catalog/exercise_catalog_cubit.dart';

/// Temporarily supplies localized exercise names to the routine list and editor.
/// The route provides a separate catalog instance so picker filters stay local.
class RoutineExerciseNames extends StatelessWidget {
  const RoutineExerciseNames({required this.builder, super.key});

  final Widget Function(Map<String, String> exerciseNames) builder;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      ExerciseCatalogCubit,
      ExerciseCatalogState,
      List<ExerciseDefinition>
    >(
      selector: (state) => state.results,
      builder: (context, definitions) {
        final languageCode = Localizations.localeOf(context).languageCode;
        final exerciseNames = {
          for (final exercise in definitions)
            exercise.exerciseId: exercise.displayName(languageCode),
        };
        return builder(exerciseNames);
      },
    );
  }
}
