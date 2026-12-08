import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/services/internet_connection_service.dart';
import '../features/account_setup/presentation/account_setup_cubit.dart';
import '../features/authentication/presentation/login/login_cubit.dart';
import '../features/exercises/presentation/catalog/exercise_catalog_cubit.dart';
import '../features/exercises/presentation/custom/custom_exercise_cubit.dart';
import '../features/routines/presentation/cubit/routine_editor_cubit.dart';
import '../features/routines/presentation/cubit/routine_list_cubit.dart';
import '../l10n/app_localizations.dart';
import 'app_router.dart';
import 'startup/app_entry_cubit.dart';
import 'startup/app_entry_state.dart';
import 'sync/sync_service.dart';
import 'theme/app_theme.dart';

const appLocalizationsDelegates = [
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

Locale resolveAppLocale(List<Locale>? preferred, Iterable<Locale> supported) =>
    basicLocaleListResolution(preferred, [
      const Locale('ar'),
      ...supported.where((locale) => locale.languageCode != 'ar'),
    ]);

class MainApp extends StatefulWidget {
  const MainApp({
    required this.createLogin,
    required this.createExerciseCatalog,
    required this.createCustomExercise,
    required this.createAccountSetup,
    required this.createRoutineList,
    required this.createRoutineEditor,
    this.syncService,
    super.key,
    this.internetConnection,
  });

  final ExerciseCatalogCubit Function(String uid) createExerciseCatalog;
  final CustomExerciseCubit Function(String uid) createCustomExercise;
  final RoutineListCubit Function(String uid) createRoutineList;
  final RoutineEditorCubit Function(String uid, String? routineId)
  createRoutineEditor;
  final LoginCubit Function() createLogin;
  final AccountSetupCubit Function(String uid) createAccountSetup;
  final SyncService? syncService;
  final InternetConnectionService? internetConnection;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late final StreamSubscription<AppEntryState> _entryChanges;
  late final GoRouter _router;
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    final entry = context.read<AppEntryCubit>();
    _router = createAppRouter(
      entry: entry,
      createExerciseCatalog: widget.createExerciseCatalog,
      createCustomExercise: widget.createCustomExercise,
      createRoutineList: widget.createRoutineList,
      createRoutineEditor: widget.createRoutineEditor,
      createLogin: widget.createLogin,
      createAccountSetup: widget.createAccountSetup,
    );
    widget.syncService?.setAccount(_readyUid(entry.state));

    _onLifecycleChanged(WidgetsBinding.instance.lifecycleState);

    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycleChanged);
    _entryChanges = entry.stream
        .distinct(
          (before, after) =>
              before.destination == after.destination &&
              before.activeUid == after.activeUid,
        )
        .listen((state) {
          widget.syncService?.setAccount(_readyUid(state));
          refreshAppRoute(_router, state.destination);
        });
  }

  void _onLifecycleChanged(AppLifecycleState? state) {
    widget.syncService?.setLifecycle(state);

    if (state == AppLifecycleState.resumed) {
      widget.internetConnection?.start();
    } else if (state != AppLifecycleState.inactive) {
      unawaited(widget.internetConnection?.stop());
    }
  }

  String? _readyUid(AppEntryState state) =>
      state is EntryReady ? state.uid : null;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: resolveAppLocale,
      localizationsDelegates: appLocalizationsDelegates,
    );
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    widget.syncService?.stop();

    unawaited(widget.internetConnection?.stop());
    unawaited(_entryChanges.cancel());

    _router.dispose();
    super.dispose();
  }
}
