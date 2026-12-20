import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTabBar;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/workouts/presentation/cubit/active_workout_cubit.dart';
import '../../features/workouts/presentation/cubit/active_workout_state.dart';
import '../../features/workouts/presentation/widgets/mini_workout_bar.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/design_system/app_text_scale_limits.dart';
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

  @override
  Widget build(BuildContext context) {
    final workoutState = context.watch<ActiveWorkoutCubit>().state;
    final nativeIOS = PlatformInfo.isIOS26OrHigher();

    return PopScope(
      canPop: false,
      child: Scaffold(
        extendBody: nativeIOS,
        body: navigationShell,
        bottomNavigationBar: MediaQuery.withClampedTextScaling(
          maxScaleFactor: AppTextScaleLimits.bottomActionBar,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (workoutState case WorkoutReady(
                session: final session?,
                writing: final writing,
              ))
                MiniWorkoutBar(
                  session: session,
                  isWriting: writing != null,
                  onOpen: () => openActiveWorkout(GoRouter.of(context)),
                ),
              _buildNavigationBar(context, nativeIOS: nativeIOS),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationBar(BuildContext context, {required bool nativeIOS}) {
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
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
      return IOS26NativeTabBar(
        destinations: destinations,
        selectedIndex: selectedIndex,
        onTap: _selectBranch,
        tint: colors.primary,
        minimizeBehavior: TabBarMinimizeBehavior.never,
      );
    }

    if (PlatformInfo.isIOS) {
      return CupertinoTabBar(
        currentIndex: selectedIndex,
        onTap: _selectBranch,
        activeColor: colors.primary,
        inactiveColor: colors.onSurfaceVariant,
        height: 64,
        items: [
          for (final destination in destinations)
            BottomNavigationBarItem(
              icon: Icon(destination.icon as IconData, applyTextScaling: false),
              label: destination.label,
            ),
        ],
      );
    }

    return AndroidNavigationBar(
      destinations: destinations,
      selectedIndex: selectedIndex,
      onTap: _selectBranch,
    );
  }
}
