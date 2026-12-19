import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/services/internet_connection_service.dart';
import '../features/workouts/presentation/cubit/active_workout_cubit.dart';
import '../features/workouts/presentation/cubit/active_workout_state.dart';
import '../l10n/app_localizations.dart';
import 'navigation/app_route_guard.dart';
import 'navigation/app_router.dart';
import 'navigation/training_routes.dart';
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
    required this.createRouter,
    required this.createActiveWorkoutCubit,
    this.syncService,
    super.key,
    this.internetConnection,
  });

  final GoRouter Function(AppEntryCubit entry) createRouter;
  final ActiveWorkoutCubit Function(String uid) createActiveWorkoutCubit;
  final SyncService? syncService;
  final InternetConnectionService? internetConnection;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late final StreamSubscription<AppEntryState> _entryChanges;
  late GoRouter _router;
  String? _activeReadyUid;
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    final entry = context.read<AppEntryCubit>();
    _router = widget.createRouter(entry);
    _activeReadyUid = _readyUid(entry.state);
    widget.syncService?.setAccount(_activeReadyUid);

    _onLifecycleChanged(WidgetsBinding.instance.lifecycleState);

    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycleChanged);
    _entryChanges = entry.stream
        .distinct(
          (before, after) =>
              before.destination == after.destination &&
              before.activeUid == after.activeUid,
        )
        .listen((state) {
          final readyUid = _readyUid(state);
          widget.syncService?.setAccount(readyUid);
          final isLeavingAccount =
              _activeReadyUid != null && _activeReadyUid != readyUid;
          final accountChanged = _activeReadyUid != readyUid;
          _activeReadyUid = readyUid;

          if (isLeavingAccount) {
            // A new router also discards inactive StatefulShellRoute stacks,
            // even when the next account becomes ready before a frame.
            final previousRouter = _router;
            final nextRouter = widget.createRouter(entry);
            nextRouter.go(AppRoutes.home);
            setState(() => _router = nextRouter);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              previousRouter.dispose();
            });
          } else {
            refreshAppRoute(_router, state.destination);
            if (accountChanged) setState(() {});
          }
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
      builder: _buildAccountScope,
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

  Widget _buildAccountScope(BuildContext context, Widget? child) {
    final uid = _activeReadyUid;
    if (uid == null || child == null) {
      return buildResponsiveAppBarTheme(context, child);
    }
    final router = _router;
    return buildResponsiveAppBarTheme(
      context,
      BlocProvider(
        key: ObjectKey(router),
        lazy: false,
        create: (_) => widget.createActiveWorkoutCubit(uid)..restore(),
        child: BlocListener<ActiveWorkoutCubit, ActiveWorkoutState>(
          listenWhen: (previous, current) =>
              previous is WorkoutLoading && current is WorkoutReady,
          listener: (context, state) {
            final restored = state as WorkoutReady;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted || _router != router || _activeReadyUid != uid) {
                return;
              }
              final location =
                  router.routerDelegate.currentConfiguration.uri.path;
              if (restored.session != null &&
                  location != AppRoutes.activeWorkout) {
                openActiveWorkout(router);
              } else if (restored.session == null &&
                  location == AppRoutes.activeWorkout) {
                router.go(AppRoutes.training);
              }
            });
          },
          child: child,
        ),
      ),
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
