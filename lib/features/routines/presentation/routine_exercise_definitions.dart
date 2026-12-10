import 'package:flutter/widgets.dart';

import '../../exercises/domain/exercise_definition.dart';
import '../../exercises/exercise_definition_reader.dart';

/// The route remounts this widget when the active account changes.
class RoutineExerciseDefinitions extends StatefulWidget {
  const RoutineExerciseDefinitions({
    required this.reader,
    required this.uid,
    required this.builder,
    super.key,
  });

  final ExerciseDefinitionReader reader;
  final String uid;
  final Widget Function(Map<String, ExerciseDefinition> exerciseDefinitions)
  builder;

  @override
  State<RoutineExerciseDefinitions> createState() =>
      _RoutineExerciseDefinitionsState();
}

class _RoutineExerciseDefinitionsState
    extends State<RoutineExerciseDefinitions> {
  late final Stream<Map<String, ExerciseDefinition>> _definitionUpdates;

  @override
  void initState() {
    super.initState();
    _definitionUpdates = widget.reader.watchById(uid: widget.uid);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, ExerciseDefinition>>(
      stream: _definitionUpdates,
      builder: (_, snapshot) => widget.builder(snapshot.data ?? const {}),
    );
  }
}
