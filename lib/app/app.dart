import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/services/internet_connection_service.dart';
import '../l10n/app_localizations.dart';
import 'navigation/app_router.dart';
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
    this.syncService,
    super.key,
    this.internetConnection,
  });

  final GoRouter Function(AppEntryCubit entry) createRouter;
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
    _router = widget.createRouter(entry);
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
      builder: buildResponsiveAppBarTheme,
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
