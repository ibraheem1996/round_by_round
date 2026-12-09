import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/account_setup/presentation/account_setup_cubit.dart';
import '../features/account_setup/presentation/account_setup_page.dart';
import '../features/authentication/presentation/login/login_cubit.dart';
import '../features/authentication/presentation/login/login_page.dart';
import '../features/exercises/domain/exercise_definition.dart';
import '../features/exercises/presentation/catalog/exercise_catalog_cubit.dart';
import '../features/exercises/presentation/custom/custom_exercise_cubit.dart';
import '../features/exercises/presentation/custom/custom_exercise_page.dart';
import '../features/exercises/presentation/catalog/exercise_catalog_page.dart';
import '../features/exercises/presentation/details/exercise_detail_placeholder_page.dart';
import '../features/onboarding/presentation/onboarding_page.dart';
import '../features/routines/presentation/cubit/routine_editor_cubit.dart';
import '../features/routines/presentation/cubit/routine_list_cubit.dart';
import '../features/routines/presentation/routine_editor_page.dart';
import '../l10n/app_localizations.dart';
import 'app_route_guard.dart';
import 'home_page.dart';
import 'startup/app_entry_cubit.dart';
import 'startup/app_entry_state.dart';
import 'startup/startup_page.dart';
import 'workout_start_page.dart';

GoRouter createAppRouter({
  required AppEntryCubit entry,
  required ExerciseCatalogCubit Function(String uid) createExerciseCatalog,
  required CustomExerciseCubit Function(String uid) createCustomExercise,
  required RoutineListCubit Function(String uid) createRoutineList,
  required RoutineEditorCubit Function(String uid, String? routineId)
  createRoutineEditor,
  required LoginCubit Function() createLogin,
  required AccountSetupCubit Function(String uid) createAccountSetup,
}) {
  Widget routineEditor({required BuildContext context, String? routineId}) {
    return _forReadyAccount(
      (uid) => BlocProvider(
        create: (_) => createRoutineEditor(uid, routineId)..load(),
        child: _WithExerciseNames(
          createCatalog: () => createExerciseCatalog(uid),
          builder: (exerciseNames) => RoutineEditorPage(
            exerciseNames: exerciseNames,
            onPickExercise: (excludedExerciseIds) => context.pushNamed<String>(
              'exercise-picker',
              extra: excludedExerciseIds,
            ),
          ),
        ),
      ),
    );
  }

  return GoRouter(
    redirect: (_, state) =>
        appRouteRedirect(state.uri, entry.state.destination),
    routes: [
      GoRoute(
        path: AppRoutes.startup,
        builder: (_, _) => BlocBuilder<AppEntryCubit, AppEntryState>(
          builder: (_, state) => StartupPage(
            checkingAccount: state.activeUid != null,
            onRetry: switch (state) {
              EntrySessionUnavailable() ||
              EntryAccountUnavailable() => entry.retry,
              _ => null,
            },
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, _) => HomePage(
          onOpenLibrary: () => context.push(AppRoutes.exerciseCatalog),
          onOpenTraining: () => context.push(AppRoutes.training),
        ),
      ),
      GoRoute(
        path: AppRoutes.training,
        builder: (context, _) => _forReadyAccount(
          (uid) => BlocProvider(
            create: (_) => createRoutineList(uid)..load(),
            child: _WithExerciseNames(
              createCatalog: () => createExerciseCatalog(uid),
              builder: (exerciseNames) => WorkoutStartPage(
                exerciseNames: exerciseNames,
                onCreate: () => context.pushNamed('routine-create'),
                onEdit: (id) => context.pushNamed(
                  'routine-edit',
                  pathParameters: {'routineId': id},
                ),
              ),
            ),
          ),
        ),
        routes: [
          GoRoute(
            name: 'routine-create',
            path: 'routines/new',
            builder: (context, _) => routineEditor(context: context),
          ),
          GoRoute(
            name: 'routine-edit',
            path: 'routines/:routineId/edit',
            builder: (context, state) => routineEditor(
              context: context,
              routineId: state.pathParameters['routineId'],
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.exerciseCatalog,
        name: 'exercise-catalog',
        builder: (_, _) => _forReadyAccount(
          (uid) => BlocProvider(
            create: (_) => createExerciseCatalog(uid)..load(),
            child: const ExerciseCatalogPage(),
          ),
        ),
        routes: [
          GoRoute(
            name: 'exercise-create',
            path: 'new',
            builder: (_, _) => _forReadyAccount(
              (uid) => BlocProvider(
                create: (_) => createCustomExercise(uid),
                child: const CustomExercisePage(
                  mode: CustomExerciseMode.create,
                ),
              ),
            ),
          ),
          GoRoute(
            name: 'exercise-picker',
            path: 'pick',
            builder: (_, state) {
              final extra = state.extra;
              final excludedExerciseIds = extra is Set<String>
                  ? extra
                  : const <String>{};
              return _forReadyAccount(
                (uid) => BlocProvider(
                  create: (_) => createExerciseCatalog(uid)..load(),
                  child: ExerciseCatalogPage(
                    excludedExerciseIds: excludedExerciseIds,
                  ),
                ),
              );
            },
          ),
          GoRoute(
            name: 'exercise-details',
            path: ':exerciseId',
            builder: (_, state) {
              final id = state.pathParameters['exerciseId']!;
              if (!id.startsWith('custom_')) {
                return ExerciseDetailPlaceholderPage(exerciseId: id);
              }
              return _forReadyAccount(
                (uid) => BlocProvider(
                  create: (_) => createCustomExercise(uid)..load(id),
                  child: const CustomExercisePage(
                    mode: CustomExerciseMode.details,
                  ),
                ),
              );
            },
            routes: [
              GoRoute(
                name: 'exercise-edit',
                path: 'edit',
                builder: (_, state) {
                  final id = state.pathParameters['exerciseId']!;
                  if (!id.startsWith('custom_')) {
                    return ExerciseDetailPlaceholderPage(exerciseId: id);
                  }
                  return _forReadyAccount(
                    (uid) => BlocProvider(
                      create: (_) => createCustomExercise(uid)..load(id),
                      child: const CustomExercisePage(
                        mode: CustomExerciseMode.edit,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, _) => OnboardingPage(onComplete: entry.completeIntro),
      ),
      GoRoute(
        path: AppRoutes.accountSetup,
        builder: (_, _) => BlocSelector<AppEntryCubit, AppEntryState, String?>(
          selector: (state) => switch (state) {
            EntrySetupRequired(:final uid) => uid,
            _ => null,
          },
          builder: (_, uid) {
            if (uid == null) {
              return const StartupPage(checkingAccount: true);
            }
            return BlocProvider(
              key: ValueKey(uid),
              create: (_) => createAccountSetup(uid),
              child: BlocListener<AccountSetupCubit, AccountSetupState>(
                listenWhen: (_, current) =>
                    current.saveStatus == WeightSaveStatus.saved,
                listener: (_, _) => entry.completeAccountSetup(uid),
                child: const AccountSetupPage(),
              ),
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => BlocProvider(
          create: (_) => createLogin(),
          child: const LoginPage(),
        ),
      ),
    ],
    errorBuilder: (context, state) {
      final strings = AppLocalizations.of(context)!;
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: OverflowBar(
                alignment: MainAxisAlignment.start,
                overflowAlignment: OverflowBarAlignment.start,
                children: [
                  Text(strings.pageNotFound),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.home),
                    child: Text(strings.backToStart),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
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

Widget _forReadyAccount(Widget Function(String uid) build) =>
    BlocSelector<AppEntryCubit, AppEntryState, String?>(
      selector: (state) => switch (state) {
        EntryReady(:final uid) => uid,
        _ => null,
      },
      builder: (_, uid) => uid == null
          ? const StartupPage(checkingAccount: true)
          : KeyedSubtree(key: ValueKey(uid), child: build(uid)),
    );

/// Resolves live catalog names for routine surfaces without sharing picker filters.
class _WithExerciseNames extends StatelessWidget {
  const _WithExerciseNames({
    required this.createCatalog,
    required this.builder,
  });

  final ExerciseCatalogCubit Function() createCatalog;
  final Widget Function(Map<String, String> exerciseNames) builder;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => createCatalog()..load(),
      child:
          BlocSelector<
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
          ),
    );
  }
}
