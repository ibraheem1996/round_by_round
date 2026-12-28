import '../startup/app_entry_state.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const startup = '/startup';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const exerciseCatalog = '/library';
  static const training = '/training';
  static const accountSetup = '/account-setup';
  static const history = '/history';
  static const profile = '/profile';

  static const exerciseIdParameter = 'exerciseId';
  static const routineIdParameter = 'routineId';

  // Relative paths are used by the nested GoRoutes.
  static const exerciseCreateChildPath = 'new';
  static const exercisePickerChildPath = 'pick';
  static const exerciseDetailsChildPath = ':$exerciseIdParameter';
  static const exerciseEditChildPath = 'edit';
  static const _routines = 'routines';
  static const _routineEditSegment = 'edit';
  static const activeWorkoutChildPath = 'active';
  static const workoutFinishChildPath = 'finish';
  static const workoutFinish = '$activeWorkout/$workoutFinishChildPath';
  static const activeWorkout = '$training/$activeWorkoutChildPath';
  static const routineCreateChildPath = '$_routines/new';
  static const routineDetailsChildPath = '$_routines/:$routineIdParameter';
  static const routineEditChildPath =
      '$routineDetailsChildPath/$_routineEditSegment';

  // Complete locations are used by push and go.
  static const exerciseCreate = '$exerciseCatalog/$exerciseCreateChildPath';
  static const exercisePicker = '$exerciseCatalog/$exercisePickerChildPath';
  static const routineCreate = '$training/$routineCreateChildPath';

  static String exerciseDetails(String exerciseId) =>
      '$exerciseCatalog/${Uri.encodeComponent(exerciseId)}';

  static String exerciseEdit(String exerciseId) =>
      '${exerciseDetails(exerciseId)}/$exerciseEditChildPath';

  static String routineDetails(String routineId) =>
      '$training/$_routines/${Uri.encodeComponent(routineId)}';

  static String routineEdit(String routineId) =>
      '${routineDetails(routineId)}/$_routineEditSegment';
}

const _entryPaths = {
  AppRoutes.startup,
  AppRoutes.onboarding,
  AppRoutes.login,
  AppRoutes.accountSetup,
};

String? appRouteRedirect(Uri location, EntryDestination entry) {
  final path = location.path;
  if (entry == EntryDestination.ready && path == AppRoutes.home) {
    return location.replace(path: AppRoutes.training).toString();
  }

  final destination = switch (entry) {
    EntryDestination.startup => AppRoutes.startup,
    EntryDestination.onboarding => AppRoutes.onboarding,
    EntryDestination.login => AppRoutes.login,
    EntryDestination.accountSetup => AppRoutes.accountSetup,
    EntryDestination.ready =>
      _entryPaths.contains(path) ? AppRoutes.training : null,
  };
  return destination == path ? null : destination;
}
