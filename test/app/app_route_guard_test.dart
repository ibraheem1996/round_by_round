import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/app/navigation/app_route_guard.dart';
import 'package:round_by_round/app/startup/app_entry_state.dart';

void main() {
  String? redirect(String location, EntryDestination destination) =>
      appRouteRedirect(Uri.parse(location), destination);

  test('builds absolute locations and encodes dynamic path segments', () {
    const exerciseId = 'builtin:bench/press?#';
    const routineId = 'routine with space';
    expect(AppRoutes.exerciseCreate, '/library/new');
    expect(AppRoutes.exercisePicker, '/library/pick');
    expect(AppRoutes.routineCreate, '/training/routines/new');
    expect(Uri.parse(AppRoutes.exerciseDetails(exerciseId)).pathSegments, [
      'library',
      exerciseId,
    ]);
    expect(Uri.parse(AppRoutes.exerciseEdit(exerciseId)).pathSegments, [
      'library',
      exerciseId,
      'edit',
    ]);
    expect(Uri.parse(AppRoutes.routineDetails(routineId)).pathSegments, [
      'training',
      'routines',
      routineId,
    ]);
    expect(Uri.parse(AppRoutes.routineEdit(routineId)).pathSegments, [
      'training',
      'routines',
      routineId,
      'edit',
    ]);
  });

  test('selects a single entry destination and avoids redirect loops', () {
    const private = '/training/routines/routine_00000000000000000001/edit';
    for (final (destination, path) in [
      (EntryDestination.startup, AppRoutes.startup),
      (EntryDestination.onboarding, AppRoutes.onboarding),
      (EntryDestination.login, AppRoutes.login),
      (EntryDestination.accountSetup, AppRoutes.accountSetup),
    ]) {
      for (final protectedPath in [
        AppRoutes.training,
        AppRoutes.exerciseCatalog,
        AppRoutes.history,
        AppRoutes.profile,
        private,
      ]) {
        expect(redirect(protectedPath, destination), path);
      }
      expect(redirect(path, destination), isNull);
    }
    expect(
      redirect(AppRoutes.login, EntryDestination.startup),
      AppRoutes.startup,
    );
    expect(
      redirect(AppRoutes.onboarding, EntryDestination.login),
      AppRoutes.login,
    );
  });

  test(
    'opens home from entry routes and preserves ready-session direct links',
    () {
      for (final entry in [
        AppRoutes.startup,
        AppRoutes.onboarding,
        '/login?continue=%2F%3Fworkout%3D123',
        AppRoutes.accountSetup,
      ]) {
        expect(redirect(entry, EntryDestination.ready), AppRoutes.training);
      }
      expect(
        redirect('/?workout=123#summary', EntryDestination.ready),
        '/training?workout=123#summary',
      );
      expect(
        redirect('/training/routines/new', EntryDestination.ready),
        isNull,
      );
    },
  );
}
