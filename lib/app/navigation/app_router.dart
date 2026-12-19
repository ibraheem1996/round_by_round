import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../features/history/presentation/history_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../startup/app_entry_cubit.dart';
import '../startup/app_entry_state.dart';
import 'app_route_guard.dart';
import 'entry_routes.dart';
import 'exercise_routes.dart';
import 'main_navigation_shell.dart';
import 'route_not_found_page.dart';
import 'training_routes.dart';

GoRouter createAppRouter({
  required AppEntryCubit entry,
  required GetIt dependencies,
}) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    redirect: (_, state) =>
        appRouteRedirect(state.uri, entry.state.destination),
    routes: [
      ...buildEntryRoutes(entry: entry, dependencies: dependencies),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainNavigationShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              buildTrainingRoute(
                dependencies: dependencies,
                rootNavigatorKey: rootNavigatorKey,
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              buildExerciseRoute(
                dependencies: dependencies,
                rootNavigatorKey: rootNavigatorKey,
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.history,
                builder: (_, _) => const HistoryPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (_, _) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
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
