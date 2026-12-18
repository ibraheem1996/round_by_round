import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../startup/app_entry_cubit.dart';
import '../startup/app_entry_state.dart';
import 'app_route_guard.dart';
import 'entry_routes.dart';
import 'exercise_routes.dart';
import 'route_not_found_page.dart';
import 'training_routes.dart';

GoRouter createAppRouter({
  required AppEntryCubit entry,
  required GetIt dependencies,
}) {
  return GoRouter(
    redirect: (_, state) =>
        appRouteRedirect(state.uri, entry.state.destination),
    routes: [
      ...buildEntryRoutes(entry: entry, dependencies: dependencies),
      buildTrainingRoute(dependencies: dependencies),
      buildExerciseRoute(dependencies: dependencies),
    ],
    errorBuilder: (context, _) =>
        RouteNotFoundPage(onBackToStart: () => context.go(AppRoutes.home)),
  );
}

void refreshAppRoute(GoRouter router, EntryDestination destination) {
  final redirect = appRouteRedirect(
    router.routeInformationProvider.value.uri,
    destination,
  );
  // Replace the stack when the entry gate changes the destination.
  if (redirect != null) router.go(redirect);
}
