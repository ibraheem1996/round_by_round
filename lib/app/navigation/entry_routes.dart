import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../features/account_setup/presentation/account_setup_cubit.dart';
import '../../features/account_setup/presentation/account_setup_page.dart';
import '../../features/authentication/presentation/login/login_cubit.dart';
import '../../features/authentication/presentation/login/login_page.dart';
import '../../features/onboarding/presentation/onboarding_page.dart';
import '../home_page.dart';
import '../startup/app_entry_cubit.dart';
import '../startup/app_entry_state.dart';
import '../startup/startup_page.dart';
import 'app_route_guard.dart';

List<GoRoute> buildEntryRoutes({
  required AppEntryCubit entry,
  required GetIt dependencies,
}) {
  return [
    GoRoute(
      path: AppRoutes.startup,
      builder: (_, _) => const AppEntryStartupPage(),
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (context, _) => HomePage(
        onOpenLibrary: () => context.push(AppRoutes.exerciseCatalog),
        onOpenTraining: () => context.push(AppRoutes.training),
      ),
    ),
    GoRoute(
      path: AppRoutes.onboarding,
      builder: (_, _) => OnboardingPage(onComplete: entry.completeIntro),
    ),
    GoRoute(
      path: AppRoutes.accountSetup,
      builder: (_, _) =>
          _buildAccountSetupPage(entry: entry, dependencies: dependencies),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (_, _) => BlocProvider(
        create: (_) => dependencies<LoginCubit>(),
        child: const LoginPage(),
      ),
    ),
  ];
}

Widget _buildAccountSetupPage({
  required AppEntryCubit entry,
  required GetIt dependencies,
}) {
  return BlocSelector<AppEntryCubit, AppEntryState, String?>(
    selector: (state) => switch (state) {
      EntrySetupRequired(:final uid) => uid,
      _ => null,
    },
    builder: (_, uid) {
      if (uid == null) return const StartupPage(checkingAccount: true);

      return BlocProvider(
        key: ValueKey(uid),
        create: (_) => dependencies<AccountSetupCubit>(param1: uid),
        child: BlocListener<AccountSetupCubit, AccountSetupState>(
          listenWhen: (_, current) =>
              current.saveStatus == WeightSaveStatus.saved,
          listener: (_, _) => entry.completeAccountSetup(uid),
          child: const AccountSetupPage(),
        ),
      );
    },
  );
}
