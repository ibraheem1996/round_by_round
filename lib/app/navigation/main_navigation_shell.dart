import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/workouts/presentation/cubit/active_workout_cubit.dart';
import '../../features/workouts/presentation/cubit/active_workout_state.dart';
import '../../features/workouts/presentation/widgets/mini_workout_bar.dart';
import '../../l10n/app_localizations.dart';
import 'android_navigation_bar.dart';
import 'training_routes.dart';

class MainNavigationShell extends StatelessWidget {
  const MainNavigationShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  void _selectBranch(int index) {
    if (index == navigationShell.currentIndex) return;

    FocusManager.instance.primaryFocus?.unfocus();
    navigationShell.goBranch(index);
  }

  Widget _buildBody() {
    return Builder(
      builder: (context) {
        final state = context.watch<ActiveWorkoutCubit>().state;
        final session = state is WorkoutReady ? state.session : null;
        return Column(
          children: [
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeBottom: session != null,
                child: navigationShell,
              ),
            ),
            if (state is WorkoutReady && session != null)
              MiniWorkoutBar(
                session: session,
                isWriting: state.writing != null,
                onOpen: () => openActiveWorkout(GoRouter.of(context)),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final nativeIOS = PlatformInfo.isIOS26OrHigher();
    final legacyIOS = PlatformInfo.isIOS && !nativeIOS;
    final destinations = [
      AdaptiveNavigationDestination(
        icon: nativeIOS ? 'dumbbell.fill' : Icons.fitness_center,
        label: strings.workoutTab,
      ),
      AdaptiveNavigationDestination(
        icon: nativeIOS ? 'square.grid.2x2' : Icons.grid_view_rounded,
        label: strings.exerciseLibrary,
      ),
      AdaptiveNavigationDestination(
        icon: nativeIOS ? 'clock.arrow.circlepath' : Icons.history,
        label: strings.historyTab,
      ),
      AdaptiveNavigationDestination(
        icon: nativeIOS ? 'person.crop.circle' : Icons.person_outline,
        label: strings.profileTab,
      ),
    ];
    final selectedIndex = navigationShell.currentIndex;

    if (nativeIOS) {
      // Reserve the native bar's height so it cannot cover the last list item.
      return PopScope(
        canPop: false,
        child: Scaffold(
          extendBody: true,
          body: _buildBody(),
          bottomNavigationBar: IOS26NativeTabBar(
            destinations: destinations,
            selectedIndex: selectedIndex,
            onTap: _selectBranch,
            tint: colors.primary,
            minimizeBehavior: TabBarMinimizeBehavior.never,
          ),
        ),
      );
    }

    final textScaler = MediaQuery.textScalerOf(context);
    final scaffold = AdaptiveScaffold(
      // Match CupertinoTabScaffold's native label scaling behavior on older
      // iOS, while retaining the system text scaler inside the pages.
      body: legacyIOS
          ? Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: textScaler),
                child: _buildBody(),
              ),
            )
          : _buildBody(),
      minimizeBehavior: TabBarMinimizeBehavior.never,
      bottomNavigationBar: AdaptiveBottomNavigationBar(
        items: destinations,
        selectedIndex: selectedIndex,
        onTap: _selectBranch,
        selectedItemColor: colors.primary,
        unselectedItemColor: colors.onSurfaceVariant,
        bottomNavigationBar: PlatformInfo.isIOS
            ? null
            : AndroidNavigationBar(
                destinations: destinations,
                selectedIndex: selectedIndex,
                onTap: _selectBranch,
              ),
      ),
    );

    return PopScope(
      canPop: false,
      child: legacyIOS
          ? MediaQuery.withNoTextScaling(child: scaffold)
          : scaffold,
    );
  }
}
