// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:get_it/get_it.dart' as _i174;
import 'package:google_sign_in/google_sign_in.dart' as _i116;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

import '../../core/services/internet_connection_service.dart' as _i144;
import '../../core/storage/training_database.dart' as _i315;
import '../../core/sync/firestore_sync_data_source.dart' as _i941;
import '../../core/sync/pending_changes_data_source.dart' as _i964;
import '../../core/sync/sync_metadata_data_source.dart' as _i626;
import '../../features/account_setup/account_repository.dart' as _i158;
import '../../features/account_setup/data/firestore_account_repository.dart'
    as _i177;
import '../../features/account_setup/presentation/account_setup_cubit.dart'
    as _i778;
import '../../features/authentication/auth_gateway.dart' as _i401;
import '../../features/authentication/data/firebase_auth_gateway.dart' as _i457;
import '../../features/authentication/presentation/login/login_cubit.dart'
    as _i514;
import '../../features/exercises/data/asset_exercise_catalog_repository.dart'
    as _i938;
import '../../features/exercises/data/custom_exercise_local_data_source.dart'
    as _i956;
import '../../features/exercises/data/custom_exercise_mapper.dart' as _i856;
import '../../features/exercises/data/drift_custom_exercise_repository.dart'
    as _i556;
import '../../features/exercises/domain/custom_exercise_repository.dart'
    as _i279;
import '../../features/exercises/domain/exercise_catalog_repository.dart'
    as _i897;
import '../../features/exercises/exercise_definition_reader.dart' as _i1018;
import '../../features/exercises/presentation/catalog/exercise_catalog_cubit.dart'
    as _i58;
import '../../features/exercises/presentation/custom/custom_exercise_cubit.dart'
    as _i717;
import '../../features/onboarding/data/onboarding_intro_completion.dart'
    as _i1036;
import '../../features/routines/data/drift_routine_repository.dart' as _i138;
import '../../features/routines/data/routine_local_data_source.dart' as _i915;
import '../../features/routines/data/routine_mapper.dart' as _i323;
import '../../features/routines/domain/routine_repository.dart' as _i176;
import '../../features/routines/presentation/cubit/routine_details_cubit.dart'
    as _i925;
import '../../features/routines/presentation/cubit/routine_editor_cubit.dart'
    as _i601;
import '../../features/routines/presentation/cubit/routine_list_cubit.dart'
    as _i961;
import '../../features/workouts/data/drift_workout_repository.dart' as _i688;
import '../../features/workouts/data/workout_local_data_source.dart' as _i124;
import '../../features/workouts/domain/workout_repository.dart' as _i785;
import '../../features/workouts/presentation/cubit/active_workout_cubit.dart'
    as _i405;
import 'firebase_module.dart' as _i616;
import 'preferences_module.dart' as _i816;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final firebaseModule = _$FirebaseModule();
    final preferencesModule = _$PreferencesModule();
    gh.lazySingleton<_i59.FirebaseAuth>(() => firebaseModule.auth);
    gh.lazySingleton<_i974.FirebaseFirestore>(() => firebaseModule.firestore);
    gh.lazySingleton<_i116.GoogleSignIn>(() => firebaseModule.google);
    gh.lazySingleton<_i460.SharedPreferencesAsync>(
      () => preferencesModule.preferences,
    );
    gh.lazySingleton<_i144.InternetConnectionService>(
      () => _i144.InternetConnectionService(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i315.TrainingDatabase>(
      () => _i315.TrainingDatabase.open(),
      dispose: (i) => i.close(),
    );
    gh.lazySingleton<_i856.CustomExerciseMapper>(
      () => _i856.CustomExerciseMapper(),
    );
    gh.lazySingleton<_i323.RoutineMapper>(() => _i323.RoutineMapper());
    gh.lazySingleton<_i1036.OnboardingIntroCompletion>(
      () =>
          _i1036.OnboardingIntroCompletion(gh<_i460.SharedPreferencesAsync>()),
    );
    gh.lazySingleton<_i964.PendingChangesDataSource>(
      () => _i964.PendingChangesDataSource(gh<_i315.TrainingDatabase>()),
    );
    gh.lazySingleton<_i626.SyncMetadataDataSource>(
      () => _i626.SyncMetadataDataSource(gh<_i315.TrainingDatabase>()),
    );
    gh.lazySingleton<_i897.ExerciseCatalogRepository>(
      () => _i938.AssetExerciseCatalogRepository(),
    );
    gh.lazySingleton<_i941.FirestoreSyncDataSource>(
      () => _i941.FirestoreSyncDataSource(gh<_i974.FirebaseFirestore>()),
    );
    gh.lazySingleton<_i158.AccountRepository>(
      () => _i177.FirestoreAccountRepository(
        gh<_i974.FirebaseFirestore>(),
        gh<_i59.FirebaseAuth>(),
      ),
    );
    gh.lazySingleton<_i915.RoutineLocalDataSource>(
      () => _i915.RoutineLocalDataSource(
        database: gh<_i315.TrainingDatabase>(),
        pending: gh<_i964.PendingChangesDataSource>(),
        mapper: gh<_i323.RoutineMapper>(),
        catalog: gh<_i897.ExerciseCatalogRepository>(),
      ),
    );
    gh.lazySingleton<_i956.CustomExerciseLocalDataSource>(
      () => _i956.CustomExerciseLocalDataSource(
        database: gh<_i315.TrainingDatabase>(),
        pending: gh<_i964.PendingChangesDataSource>(),
        mapper: gh<_i856.CustomExerciseMapper>(),
        routines: gh<_i915.RoutineLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i401.AuthGateway>(
      () => _i457.FirebaseAuthGateway(
        gh<_i59.FirebaseAuth>(),
        gh<_i116.GoogleSignIn>(),
      ),
    );
    gh.factoryParam<_i778.AccountSetupCubit, String, dynamic>(
      (uid, _) => _i778.AccountSetupCubit(gh<_i158.AccountRepository>(), uid),
    );
    gh.lazySingleton<_i124.WorkoutLocalDataSource>(
      () => _i124.WorkoutLocalDataSource(
        gh<_i315.TrainingDatabase>(),
        gh<_i964.PendingChangesDataSource>(),
      ),
    );
    gh.lazySingleton<_i279.CustomExerciseRepository>(
      () => _i556.DriftCustomExerciseRepository(
        gh<_i956.CustomExerciseLocalDataSource>(),
        gh<_i856.CustomExerciseMapper>(),
        gh<_i401.AuthGateway>(),
      ),
    );
    gh.lazySingleton<_i176.RoutineRepository>(
      () => _i138.DriftRoutineRepository(
        gh<_i915.RoutineLocalDataSource>(),
        gh<_i323.RoutineMapper>(),
        gh<_i401.AuthGateway>(),
      ),
    );
    gh.factory<_i514.LoginCubit>(
      () => _i514.LoginCubit(gh<_i401.AuthGateway>()),
    );
    gh.lazySingleton<_i1018.ExerciseDefinitionReader>(
      () => _i1018.ExerciseDefinitionReader(
        catalog: gh<_i897.ExerciseCatalogRepository>(),
        customExercises: gh<_i279.CustomExerciseRepository>(),
      ),
    );
    gh.factoryParam<_i601.RoutineEditorCubit, String, String?>(
      (_uid, routineId) => _i601.RoutineEditorCubit(
        gh<_i176.RoutineRepository>(),
        _uid,
        routineId,
      ),
    );
    gh.factoryParam<_i961.RoutineListCubit, String, dynamic>(
      (_uid, _) => _i961.RoutineListCubit(gh<_i176.RoutineRepository>(), _uid),
    );
    gh.lazySingleton<_i785.WorkoutRepository>(
      () => _i688.DriftWorkoutRepository(
        local: gh<_i124.WorkoutLocalDataSource>(),
        auth: gh<_i401.AuthGateway>(),
        definitions: gh<_i1018.ExerciseDefinitionReader>(),
        database: gh<_i315.TrainingDatabase>(),
        routines: gh<_i176.RoutineRepository>(),
      ),
    );
    gh.factoryParam<_i925.RoutineDetailsCubit, String, String>(
      (_uid, _routineId) => _i925.RoutineDetailsCubit(
        gh<_i176.RoutineRepository>(),
        _uid,
        _routineId,
      ),
    );
    gh.factoryParam<_i717.CustomExerciseCubit, String, dynamic>(
      (_uid, _) =>
          _i717.CustomExerciseCubit(gh<_i279.CustomExerciseRepository>(), _uid),
    );
    gh.factoryParam<_i58.ExerciseCatalogCubit, String, dynamic>(
      (uid, _) => _i58.ExerciseCatalogCubit(
        gh<_i897.ExerciseCatalogRepository>(),
        gh<_i279.CustomExerciseRepository>(),
        uid,
      ),
    );
    gh.factoryParam<_i405.ActiveWorkoutCubit, String, dynamic>(
      (uid, _) => _i405.ActiveWorkoutCubit(gh<_i785.WorkoutRepository>(), uid),
    );
    return this;
  }
}

class _$FirebaseModule extends _i616.FirebaseModule {}

class _$PreferencesModule extends _i816.PreferencesModule {}
