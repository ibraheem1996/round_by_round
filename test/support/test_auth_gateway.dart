import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:round_by_round/app/app.dart';
import 'package:round_by_round/app/navigation/app_router.dart';
import 'package:round_by_round/app/startup/app_entry_cubit.dart';
import 'package:round_by_round/app/startup/app_startup.dart';
import 'package:round_by_round/features/account_setup/account_profile.dart';
import 'package:round_by_round/features/account_setup/account_repository.dart';
import 'package:round_by_round/features/account_setup/presentation/account_setup_cubit.dart';
import 'package:round_by_round/features/authentication/auth_gateway.dart';
import 'package:round_by_round/features/authentication/presentation/login/login_cubit.dart';
import 'package:round_by_round/features/exercises/data/asset_exercise_catalog_repository.dart';
import 'package:round_by_round/features/exercises/domain/exercise_catalog_repository.dart';
import 'package:round_by_round/features/exercises/exercise_definition_reader.dart';
import 'package:round_by_round/features/exercises/presentation/catalog/exercise_catalog_cubit.dart';
import 'package:round_by_round/features/exercises/presentation/custom/custom_exercise_cubit.dart';
import 'package:round_by_round/features/onboarding/data/onboarding_intro_completion.dart';
import 'package:round_by_round/features/routines/domain/routine_repository.dart';
import 'package:round_by_round/features/routines/presentation/cubit/routine_details_cubit.dart';
import 'package:round_by_round/features/routines/presentation/cubit/routine_editor_cubit.dart';
import 'package:round_by_round/features/routines/presentation/cubit/routine_list_cubit.dart';
import 'package:round_by_round/features/workouts/domain/workout_repository.dart';
import 'package:round_by_round/features/workouts/presentation/cubit/active_workout_cubit.dart';

import 'test_custom_exercise_repository.dart';
import 'test_preferences.dart';
import 'test_routine_repository.dart';
import 'test_workout_repository.dart';

final class TestAuthGateway implements AuthGateway {
  TestAuthGateway({this.userId, this.delayInitialEvent = false});

  final _sessions = <StreamController<String?>>{};
  String? userId;
  bool delayInitialEvent;
  final calls = <SignInProvider>[];
  Future<SignInResult> Function()? onSignIn;

  int get sessionListeners => _sessions.length;

  @override
  String? get currentUserId => userId;

  @override
  Stream<String?> watchUserId() {
    late final StreamController<String?> session;
    session = StreamController<String?>(
      onListen: () {
        _sessions.add(session);
        if (!delayInitialEvent) session.add(userId);
      },
      onCancel: () async {
        _sessions.remove(session);
      },
    );
    return session.stream;
  }

  @override
  Future<SignInResult> signIn(SignInProvider provider) async {
    calls.add(provider);
    return await onSignIn?.call() ?? SignInResult.canceled;
  }

  void emitSession(String? userId) {
    this.userId = userId;
    for (final session in _sessions) {
      session.add(userId);
    }
  }

  void failSession() {
    for (final session in _sessions) {
      session.addError(Exception('Session unavailable'));
    }
  }

  Future<void> close() async {
    await Future.wait(_sessions.toList().map((session) => session.close()));
  }
}

Widget testApp(
  TestPreferences preferences,
  TestAuthGateway gateway, {
  Future<void> Function()? beforeInitialize,
  AccountRepository? accounts,
  ExerciseCatalogRepository? exerciseCatalog,
  ExerciseCatalogCubit Function(String uid)? createExerciseCatalog,
  TestCustomExerciseRepository? customExercises,
  RoutineRepository? routines,
  WorkoutRepository? workouts,
}) => AppStartup(
  prepare: () async {
    await beforeInitialize?.call();
    final intro = OnboardingIntroCompletion(preferences);
    final completed = await intro.read();
    final repository = accounts ?? TestAccountRepository();
    final custom = customExercises ?? TestCustomExerciseRepository();
    final catalog = exerciseCatalog ?? AssetExerciseCatalogRepository();
    final routineRepository = routines ?? TestRoutineRepository();
    final workoutRepository = workouts ?? TestWorkoutRepository();
    final dependencies = GetIt.asNewInstance()
      ..registerLazySingleton<ExerciseDefinitionReader>(
        () =>
            ExerciseDefinitionReader(catalog: catalog, customExercises: custom),
      )
      ..registerFactoryParam<ExerciseCatalogCubit, String, Object?>(
        (uid, _) =>
            createExerciseCatalog?.call(uid) ??
            ExerciseCatalogCubit(catalog, custom, uid),
      )
      ..registerFactoryParam<CustomExerciseCubit, String, Object?>(
        (uid, _) => CustomExerciseCubit(custom, uid),
      )
      ..registerFactoryParam<RoutineListCubit, String, Object?>(
        (uid, _) => RoutineListCubit(routineRepository, uid),
      )
      ..registerFactoryParam<RoutineDetailsCubit, String, String>(
        (uid, routineId) =>
            RoutineDetailsCubit(routineRepository, uid, routineId),
      )
      ..registerFactoryParam<RoutineEditorCubit, String, String?>(
        (uid, routineId) =>
            RoutineEditorCubit(routineRepository, uid, routineId),
      )
      ..registerFactory<LoginCubit>(() => LoginCubit(gateway))
      ..registerFactoryParam<AccountSetupCubit, String, Object?>(
        (uid, _) => AccountSetupCubit(repository, uid),
      );

    return BlocProvider(
      create: (_) =>
          AppEntryCubit(gateway, repository, completed, intro.save)..start(),
      child: MainApp(
        createActiveWorkoutCubit: (uid) =>
            ActiveWorkoutCubit(workoutRepository, uid),
        createRouter: (entry) =>
            createAppRouter(entry: entry, dependencies: dependencies),
      ),
    );
  },
);

final class TestAccountRepository implements AccountRepository {
  TestAccountRepository({
    this.profile = const AccountProfile(bodyWeightKg: 80),
  });

  AccountProfile? profile;
  final saves = <(String, AccountProfile)>[];
  final checks = <String>[];
  Future<void> Function()? beforeSave;
  Stream<AccountProfile?> Function(String uid)? onCheck;

  @override
  Stream<AccountProfile?> check(String uid) {
    checks.add(uid);
    return onCheck?.call(uid) ?? Stream.value(profile);
  }

  @override
  Future<AccountProfile> createIfMissing(
    String uid,
    AccountProfile profile,
  ) async {
    saves.add((uid, profile));
    await beforeSave?.call();
    return this.profile ??= profile;
  }
}
