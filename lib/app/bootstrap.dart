import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/services/crashlytics_service.dart';
import '../core/services/internet_connection_service.dart';
import '../core/services/logger_service.dart';
import '../core/storage/training_database.dart';
import '../core/sync/firestore_sync_data_source.dart';
import '../core/sync/pending_changes_data_source.dart';
import '../core/sync/sync_metadata_data_source.dart';
import '../features/account_setup/account_repository.dart';
import '../features/account_setup/presentation/account_setup_cubit.dart';
import '../features/authentication/auth_gateway.dart';
import '../features/authentication/presentation/login/login_cubit.dart';
import '../features/exercises/data/custom_exercise_local_data_source.dart';
import '../features/exercises/presentation/catalog/exercise_catalog_cubit.dart';
import '../features/exercises/presentation/custom/custom_exercise_cubit.dart';
import '../features/onboarding/data/onboarding_intro_completion.dart';
import '../firebase_options.dart';
import 'app.dart';
import 'di/app_dependencies.dart';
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
              },
              currentUserId: () => auth.currentUserId,
              internetStatus: internetConnection.status,
            ),
            createExerciseCatalog: (uid) =>
                dependencies<ExerciseCatalogCubit>(param1: uid),
            createCustomExercise: (uid) =>
                dependencies<CustomExerciseCubit>(param1: uid),
            createLogin: () => dependencies<LoginCubit>(),
            createAccountSetup: (uid) =>
                dependencies<AccountSetupCubit>(param1: uid),
          ),
        );
      },
    ),
  );
}

Future<void> _initializeFirebase() async {
  final firebaseApp = await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  LoggerService.info(
    'Firebase initialized for ${firebaseApp.options.projectId} '
    '(${firebaseApp.options.appId}).',
  );
}
