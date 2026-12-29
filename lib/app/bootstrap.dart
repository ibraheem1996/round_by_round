import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/services/crashlytics_service.dart';
import '../core/services/internet_connection_service.dart';
import '../core/storage/training_database.dart';
import '../core/sync/firestore_sync_data_source.dart';
import '../core/sync/pending_changes_data_source.dart';
import '../core/sync/sync_metadata_data_source.dart';
import '../features/account_setup/account_repository.dart';
import '../features/authentication/auth_gateway.dart';
import '../features/exercises/data/custom_exercise_local_data_source.dart';
import '../features/onboarding/data/onboarding_intro_completion.dart';
import '../features/routines/data/routine_local_data_source.dart';
import '../features/workouts/data/workout_local_data_source.dart';
import '../features/workouts/presentation/cubit/active_workout_cubit.dart';
import '../firebase_options.dart';
import 'app.dart';
import 'di/app_dependencies.dart';
import 'navigation/app_router.dart';
import 'startup/app_entry_cubit.dart';
import 'startup/app_startup.dart';
import 'sync/sync_service.dart';

void bootstrap() {
  WidgetsFlutterBinding.ensureInitialized();

  var firebaseInitialized = false;
  runApp(
    AppStartup(
      prepare: () async {
        if (!firebaseInitialized) {
          await _initializeFirebase();
          firebaseInitialized = true;
          CrashlyticsService.configure();
        }
        // await resetDatabase();
        final dependencies = configureDependencies();
        final intro = dependencies<OnboardingIntroCompletion>();
        final introCompleted = await intro.read();

        final auth = dependencies<AuthGateway>();
        final entry = AppEntryCubit(
          auth,
          dependencies<AccountRepository>(),
          introCompleted,
          intro.save,
        );
        final internetConnection = dependencies<InternetConnectionService>();
        return BlocProvider<AppEntryCubit>(
          create: (_) => entry..start(),
          child: MainApp(
            createRouter: (entry) =>
                createAppRouter(entry: entry, dependencies: dependencies),
            createActiveWorkoutCubit: (uid) =>
                dependencies<ActiveWorkoutCubit>(param1: uid),
            internetConnection: internetConnection,

            syncService: SyncService(
              database: dependencies<TrainingDatabase>(),
              outbox: dependencies<PendingChangesDataSource>(),
              metadata: dependencies<SyncMetadataDataSource>(),
              cloud: dependencies<FirestoreSyncDataSource>(),
              collections: {
                CustomExerciseLocalDataSource.collection:
                    dependencies<CustomExerciseLocalDataSource>()
                        .prepareIncoming,
                RoutineLocalDataSource.collection:
                    dependencies<RoutineLocalDataSource>().prepareIncoming,
                WorkoutLocalDataSource.collection:
                    dependencies<WorkoutLocalDataSource>().prepareIncoming,
              },
              currentUserId: () => auth.currentUserId,
              internetStatus: internetConnection.status,
            ),
          ),
        );
      },
    ),
  );
}

Future<void> _initializeFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}
