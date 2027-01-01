import 'dart:async';

import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTabBar;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:round_by_round/app/navigation/app_route_guard.dart';
import 'package:round_by_round/app/navigation/main_navigation_shell.dart';
import 'package:round_by_round/app/workout_start_page.dart';
import 'package:round_by_round/features/account_setup/account_profile.dart';
import 'package:round_by_round/features/exercises/data/asset_exercise_catalog_repository.dart';
import 'package:round_by_round/features/exercises/domain/exercise_definition.dart';
import 'package:round_by_round/features/exercises/presentation/catalog/exercise_catalog_cubit.dart';
import 'package:round_by_round/features/exercises/presentation/catalog/exercise_catalog_page.dart';
import 'package:round_by_round/features/history/presentation/history_page.dart';
import 'package:round_by_round/features/profile/presentation/profile_page.dart';
import 'package:round_by_round/features/routines/domain/routine.dart';
import 'package:round_by_round/features/routines/presentation/routine_details_page.dart';
import 'package:round_by_round/features/routines/presentation/widgets/routine_card.dart';
import 'package:round_by_round/features/workouts/domain/workout_session.dart';
import 'package:round_by_round/features/routines/presentation/cubit/routine_list_cubit.dart';
import 'package:round_by_round/features/workouts/domain/workout_drop.dart';
import 'package:round_by_round/features/workouts/presentation/active_workout_page.dart';
import 'package:round_by_round/features/workouts/presentation/cubit/active_workout_cubit.dart';
import 'package:round_by_round/features/workouts/presentation/workout_finish_page.dart';
import 'package:round_by_round/features/workouts/presentation/widgets/mini_workout_bar.dart';
import 'package:round_by_round/features/workouts/presentation/widgets/workout_content.dart';
import 'package:round_by_round/shared/widgets/app_hours_minutes_sheet.dart';
import 'package:round_by_round/shared/widgets/app_switch.dart';
import 'package:round_by_round/shared/widgets/app_wheel_picker.dart';
import 'package:round_by_round/shared/widgets/app_superset_badge.dart';
import 'package:round_by_round/shared/widgets/app_reorderable_sliver_list.dart';
import 'package:round_by_round/shared/design_system/app_radius.dart';

import '../support/mock_device_orientation.dart';
import '../support/test_auth_gateway.dart';
import '../support/test_preferences.dart';
import '../support/test_routine_repository.dart';
import '../support/test_workout_repository.dart';

void main() {
  final repository = AssetExerciseCatalogRepository();
  setUpAll(repository.loadAll);
  setUp(() => mockDeviceOrientation('PortraitUp'));

  testWidgets(
    'starts from the routine card and details and keeps the originating page',
    (tester) async {
      final auth = TestAuthGateway(userId: 'account-a');
      addTearDown(auth.close);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      tester.platformDispatcher.localesTestValue = const [Locale('en')];
      const routine = Routine(routineId: 'saved', name: 'Saved routine');
      final workouts = TestWorkoutRepository();
      await tester.pumpWidget(
        testApp(
          TestPreferences(completed: true),
          auth,
          routines: const TestRoutineRepository(routine: routine),
          workouts: workouts,
        ),
      );
      await tester.pumpAndSettle();
      final router = GoRouter.of(tester.element(find.byType(WorkoutStartPage)));
      final startButton = find.widgetWithText(FilledButton, 'Start workout');
      final cardTitle = find.descendant(
        of: find.byType(RoutineCard),
        matching: find.text(routine.name),
      );

      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(startButton);
      expect(find.byType(ActiveWorkoutPage), findsOneWidget);
      final started = workouts.sessions['account-a']!;
      expect(started.source, WorkoutSource.routine);
      expect(started.sourceId, routine.routineId);
      expect(started.name, routine.name);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(WorkoutStartPage), findsOneWidget);

      await tap(cardTitle);
      expect(find.byType(RoutineDetailsPage), findsOneWidget);
      expect(tester.widget<FilledButton>(startButton).onPressed, isNotNull);
      await tap(startButton);
      expect(
        find.text('You have an active workout. Finish or discard it first.'),
        findsOneWidget,
      );
      expect(workouts.startCalls, 1);
      expect(workouts.reads, 1);
      expect(workouts.sessions['account-a'], started);
      await tap(find.text('Close'));

      router.pop();
      await tester.pumpAndSettle();
      await tap(find.byTooltip('Discard workout'));
      await tap(find.text('Discard workout').last);
      await tap(cardTitle);
      await tap(startButton);
      expect(find.byType(ActiveWorkoutPage), findsOneWidget);
      expect(workouts.startCalls, 2);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(RoutineDetailsPage), findsOneWidget);
    },
  );

  testWidgets('shows the unavailable exercise alert in narrow Arabic layout', (
    tester,
  ) async {
    final auth = TestAuthGateway(userId: 'account-a');
    addTearDown(auth.close);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.localesTestValue = const [Locale('ar')];
    tester.platformDispatcher.textScaleFactorTestValue = 3.2;
    const routine = Routine(
      routineId: 'missing',
      name: 'روتين محفوظ',
      exercises: [PlannedExercise(exerciseId: 'missing')],
    );
    final workouts = TestWorkoutRepository(catalog: repository);
    await tester.pumpWidget(
      testApp(
        TestPreferences(completed: true),
        auth,
        exerciseCatalog: repository,
        routines: const TestRoutineRepository(routine: routine),
        workouts: workouts,
      ),
    );
    await tester.pumpAndSettle();
    final startButton = find.widgetWithText(FilledButton, 'بدء الحصة');
    await tester.scrollUntilVisible(startButton.hitTestable(), 150);
    await tester.tap(startButton);
    await tester.pumpAndSettle();
    expect(
      find.text('تعذّر بدء الحصة لأن أحد التمارين غير متاح.'),
      findsOneWidget,
    );
    expect(find.byType(ActiveWorkoutPage), findsNothing);
    expect(workouts.sessions, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('restores and minimizes a workout, then discards it', (
    tester,
  ) async {
    final auth = TestAuthGateway(userId: 'account-a');
    addTearDown(auth.close);
    tester.platformDispatcher.localesTestValue = const [Locale('en')];
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final workouts = TestWorkoutRepository();
    await workouts.start(
      uid: 'account-a',
      name: 'Saved workout',
      startedAt: DateTime.now(),
      bodyWeightKg: 72.5,
    );
    await tester.pumpWidget(
      testApp(
        TestPreferences(completed: true),
        auth,
        exerciseCatalog: repository,
        workouts: workouts,
        accounts: TestAccountRepository(
          profile: const AccountProfile(bodyWeightKg: 76.5),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ActiveWorkoutPage), findsOneWidget);
    expect(find.byType(MiniWorkoutBar), findsNothing);
    final router = GoRouter.of(tester.element(find.byType(ActiveWorkoutPage)));
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byType(MiniWorkoutBar), findsOneWidget);
    tester.platformDispatcher.textScaleFactorTestValue = 3.2;
    await tester.pumpAndSettle();
    expect(
      MediaQuery.textScalerOf(tester.element(find.byType(MiniWorkoutBar)))
          .scale(10),
      20,
    );
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    await tester.pumpAndSettle();
    router.push(AppRoutes.routineCreate);
    await tester.pumpAndSettle();
    expect(find.byType(MiniWorkoutBar), findsNothing);
    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved workout'));
    await tester.pumpAndSettle();
    expect(find.byType(ActiveWorkoutPage), findsOneWidget);
    final nameField = find.byType(TextField);
    await tester.enterText(nameField, 'Saved workout ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(workouts.renameCalls, 0);

    workouts.failRename = true;
    await tester.enterText(nameField, 'Renamed');
    await tester.pumpAndSettle();
    expect(workouts.renameCalls, 0);
    await tester.tap(find.text('No exercises yet'));
    await tester.pumpAndSettle();
    expect(workouts.renameCalls, 1);
    expect(workouts.sessions['account-a']?.name, 'Saved workout');
    expect(find.text('Could not save the workout. Try again.'), findsOneWidget);
    workouts.failRename = false;
    await tester.tap(nameField);
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(workouts.renameCalls, 2);
    expect(workouts.sessions['account-a']?.name, 'Renamed');
    await tester.tap(find.byTooltip('Elapsed time'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.byType(AppWheelPicker), findsNothing);

    await tester.tap(find.byTooltip('Elapsed time'));
    await tester.pumpAndSettle();
    final wheel = tester.widget<AppWheelPicker>(find.byType(AppWheelPicker));
    expect(wheel.itemCount, 241);
    wheel.controller.jumpToItem(65);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppWheelPicker),
        matching: find.text('1h 5min'),
      ),
      findsOneWidget,
    );
    final savedTimer = workouts.sessions['account-a']!;
    expect(savedTimer.elapsedAt(DateTime.now()).inMinutes, 65);
    expect(find.byType(AppWheelPicker), findsOneWidget);

    await tester.ensureVisible(find.text('Pause workout timer'));
    await tester.tap(find.text('Pause workout timer'));
    await tester.pumpAndSettle();
    expect(workouts.sessions['account-a'], savedTimer);
    expect(find.text('Resume workout timer'), findsOneWidget);
    expect(find.byType(AppWheelPicker), findsOneWidget);

    await tester.ensureVisible(find.text('Resume workout timer'));
    await tester.tap(find.text('Resume workout timer'));
    await tester.pumpAndSettle();
    expect(find.text('Pause workout timer'), findsOneWidget);
    expect(find.byType(AppWheelPicker), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.byType(AppWheelPicker), findsNothing);

    await tester.tap(find.text('Discard workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard workout').last);
    await tester.pumpAndSettle();
    expect(find.byType(ActiveWorkoutPage), findsNothing);
    expect(find.byType(MiniWorkoutBar), findsNothing);
    expect(workouts.sessions, isEmpty);
    expect(workouts.reads, 1);

    await tester.tap(find.text('Start now'));
    await tester.pumpAndSettle();
    expect(find.byType(ActiveWorkoutPage), findsOneWidget);
    expect(workouts.sessions, hasLength(1));
    expect(workouts.sessions['account-a']!.bodyWeightKg, 76.5);
    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start now'));
    await tester.pumpAndSettle();
    expect(
      find.text('You have an active workout. Finish or discard it first.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(ActiveWorkoutPage), findsNothing);
    await tester.tap(find.byTooltip('Discard workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard workout').last);
    await tester.pumpAndSettle();
    expect(workouts.sessions, isEmpty);
    expect(find.byType(WorkoutStartPage), findsOneWidget);
  });

  testWidgets(
    'excludes used workout definitions and saves notes and final order',
    (tester) async {
      final auth = TestAuthGateway(userId: 'account-a');
      addTearDown(auth.close);
      tester.platformDispatcher.localesTestValue = const [Locale('en')];
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final workouts = TestWorkoutRepository(catalog: repository);
      await workouts.start(
        uid: 'account-a',
        name: 'Before editing',
        startedAt: DateTime.now(),
        bodyWeightKg: 72.5,
      );
      await tester.pumpWidget(
        testApp(
          TestPreferences(completed: true),
          auth,
          exerciseCatalog: repository,
          workouts: workouts,
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      Future<void> searchForExercise(String query) async {
        await tester.enterText(find.byType(TextField), query);
        tester.testTextInput.hide();
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
      }

      final inclineBench = find.byKey(
        const ValueKey('builtin:incline_bench_press'),
      );
      final flatBench = find.byKey(
        const ValueKey('builtin:barbell_bench_press'),
      );
      await tap(find.text('Add exercise'));
      await searchForExercise('Incline Bench Press');
      await tap(inclineBench);
      await tap(find.text('Add (1)'));

      await tap(find.text('Add exercise'));
      await searchForExercise('Incline Bench Press');
      expect(find.text('Already added'), findsOneWidget);
      await tap(inclineBench);
      expect(find.text('Add (1)'), findsNothing);
      await searchForExercise('Barbell Bench Press');
      await tap(flatBench);
      await tap(find.text('Add (1)'));

      final exercises = workouts.sessions['account-a']!.exercises;
      expect(exercises, hasLength(2));
      expect(exercises.first.id, isNot(exercises.last.id));
      final firstCard = find.byKey(ValueKey(exercises.first.id));
      final secondCard = find.byKey(ValueKey(exercises.last.id));
      Finder menuFor(Finder card) {
        return find.descendant(
          of: card,
          matching: find.byIcon(Icons.more_vert),
        );
      }

      Finder badgeFor(Finder card) {
        return find.descendant(
          of: card,
          matching: find.byType(AppSupersetBadge),
        );
      }

      final workoutScroll = find
          .descendant(
            of: find.byType(WorkoutContent),
            matching: find.byType(Scrollable),
          )
          .first;
      await tap(menuFor(secondCard));
      await tap(find.text('Replace exercise'));
      await searchForExercise('Incline Bench Press');
      expect(find.text('Already added'), findsOneWidget);
      await tap(inclineBench);
      expect(find.widgetWithText(AppBar, 'Replace exercise'), findsOneWidget);
      await searchForExercise('Barbell Bench Press');
      expect(
        find.descendant(of: flatBench, matching: find.text('Already added')),
        findsNothing,
      );
      await tap(flatBench);
      final replacement = workouts.sessions['account-a']!.exercises.last;
      expect(replacement.id, exercises.last.id);
      expect(replacement.sets.single.id, isNot(exercises.last.sets.single.id));
      tester.state<ScrollableState>(workoutScroll).position.jumpTo(0);
      await tester.pumpAndSettle();

      await tap(menuFor(firstCard));
      expect(find.text('Remove from Superset'), findsNothing);
      await tap(find.text('Add to Superset'));
      expect(find.text('Position 1 in workout'), findsNothing);
      expect(find.text('Position 2 in workout'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(workouts.supersetWrites, 0);

      await tap(menuFor(firstCard));
      await tap(find.text('Add to Superset'));
      await tap(find.text('Position 2 in workout'));
      expect(workouts.supersetWrites, 1);
      expect(badgeFor(firstCard), findsOneWidget);

      tester.state<ScrollableState>(workoutScroll).position.jumpTo(0);
      await tester.pumpAndSettle();
      final name = find.byType(TextField).first;
      await tester.ensureVisible(name);
      await tester.enterText(name, 'Workout test');
      await tap(find.descendant(of: firstCard, matching: find.text('Add set')));
      expect(
        workouts.sessions['account-a']!.exercises.first.sets,
        hasLength(2),
      );
      expect(workouts.sessions['account-a']!.exercises.last.sets, hasLength(1));
      final addedSet =
          workouts.sessions['account-a']!.exercises.first.sets.last;
      final setRow = find.byKey(ValueKey(addedSet.id));
      await tester.ensureVisible(setRow);
      await tester.drag(setRow, const Offset(-200, 0));
      await tester.pumpAndSettle();
      await tap(
        find.descendant(of: setRow, matching: find.byTooltip('Remove set')),
      );
      expect(
        workouts.sessions['account-a']!.exercises.first.sets,
        hasLength(1),
      );
      expect(workouts.setWrites, 2);
      expect(workouts.sessions['account-a']!.name, 'Workout test');
      tester.state<ScrollableState>(workoutScroll).position.jumpTo(0);
      await tester.pumpAndSettle();
      await tap(
        find.descendant(
          of: firstCard,
          matching: find.byTooltip('Collapse exercise'),
        ),
      );
      expect(badgeFor(firstCard), findsOneWidget);
      await tap(
        find.descendant(of: secondCard, matching: find.text('Add note')),
      );
      await tester.enterText(find.byType(TextFormField), '  Separate note  ');
      await tester.pumpAndSettle();
      expect(workouts.noteCalls, 0);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(workouts.noteCalls, 1);
      expect(
        workouts.sessions['account-a']!.exercises.last.performanceNote,
        'Separate note',
      );
      expect(
        workouts.sessions['account-a']!.exercises.first.performanceNote,
        isNull,
      );
      await tap(
        find.descendant(of: secondCard, matching: find.text('Separate note')),
      );
      await tester.enterText(find.byType(TextFormField), '');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(workouts.noteCalls, 2);
      expect(
        workouts.sessions['account-a']!.exercises.last.performanceNote,
        isNull,
      );
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(workouts.noteCalls, 2);

      await tap(
        find.descendant(of: secondCard, matching: find.text('Add note')),
      );
      workouts.failExerciseWrite = true;
      await tester.enterText(find.byType(TextFormField), 'Retry note');
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(workouts.noteCalls, 3);
      expect(
        workouts.sessions['account-a']!.exercises.last.performanceNote,
        isNull,
      );
      workouts.failExerciseWrite = false;
      await tap(find.text('Retry'));
      expect(workouts.noteCalls, 4);
      expect(
        workouts.sessions['account-a']!.exercises.last.performanceNote,
        'Retry note',
      );
      final savedNote = find.descendant(
        of: secondCard,
        matching: find.text('Retry note'),
      );
      await tester.ensureVisible(savedNote);
      await tester.drag(savedNote, const Offset(-160, 0));
      await tester.pumpAndSettle();
      await tap(find.byTooltip('Remove note'));
      expect(workouts.noteCalls, 5);
      expect(
        workouts.sessions['account-a']!.exercises.last.performanceNote,
        isNull,
      );
      expect(
        find.descendant(of: secondCard, matching: find.text('Add note')),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.descendant(
          of: secondCard,
          matching: find.text('Chest Press — Barbell — Flat'),
        ),
      );
      await tester.longPress(
        find.descendant(
          of: secondCard,
          matching: find.text('Chest Press — Barbell — Flat'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppReorderableSliverList), findsOneWidget);
      expect(workouts.reorderCalls, 0);
      expect(badgeFor(firstCard), findsOneWidget);
      expect(badgeFor(secondCard), findsOneWidget);
      expect(
        tester.widget<AppSupersetBadge>(badgeFor(firstCard)).color,
        tester.widget<AppSupersetBadge>(badgeFor(secondCard)).color,
      );
      final secondHandle = find.descendant(
        of: secondCard,
        matching: find.byIcon(Icons.drag_handle),
      );
      final dragStart = tester.getCenter(secondHandle);
      final destination = tester.getCenter(firstCard);
      final drag = await tester.startGesture(dragStart);
      for (var step = 0; step < 6; step++) {
        await drag.moveBy(Offset(0, (destination.dy - dragStart.dy) / 4));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await drag.up();
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(secondCard).dy,
        lessThan(tester.getCenter(firstCard).dy),
      );
      await tap(find.byTooltip('Reorder exercises').first);
      await tap(find.text('Move down'));
      await tap(find.byTooltip('Reorder exercises').last);
      await tap(find.text('Move up'));
      expect(workouts.reorderCalls, 0);
      await tap(find.text('Done'));
      expect(workouts.reorderCalls, 1);
      expect(
        workouts.sessions['account-a']!.exercises.first.id,
        exercises.last.id,
      );
      expect(
        find.descendant(
          of: firstCard,
          matching: find.byTooltip('Expand exercise'),
        ),
        findsOneWidget,
      );
      await tester.longPress(
        find.descendant(
          of: secondCard,
          matching: find.text('Chest Press — Barbell — Flat'),
        ),
      );
      await tester.pumpAndSettle();
      await tap(find.text('Done'));
      expect(workouts.reorderCalls, 1);
      await tester.longPress(
        find.descendant(
          of: secondCard,
          matching: find.text('Chest Press — Barbell — Flat'),
        ),
      );
      await tester.pumpAndSettle();
      await tap(find.byTooltip('Reorder exercises').first);
      await tap(find.text('Move down'));
      await tap(find.byTooltip('Minimize workout'));
      await tester.pumpAndSettle();
      expect(workouts.reorderCalls, 1);
      await tap(find.text('Workout test'));
      expect(find.byType(AppReorderableSliverList), findsNothing);

      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 3.2;
      tester.platformDispatcher.localesTestValue = const [Locale('ar')];
      addTearDown(tester.view.reset);
      for (final size in [
        const Size(320, 680),
        const Size(600, 350),
        const Size(840, 400),
        const Size(900, 500),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      tester.view.physicalSize = const Size(320, 680);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      Future<void> openScaledExerciseMenu() async {
        final menu = menuFor(secondCard);
        await Scrollable.ensureVisible(tester.element(menu), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(menu);
        await tester.pumpAndSettle();
      }

      await openScaledExerciseMenu();
      expect(find.text('إضافة إلى Superset'), findsNothing);
      await tap(find.text('إزالة من Superset'));
      expect(workouts.supersetWrites, 2);
      expect(badgeFor(secondCard), findsNothing);
      await openScaledExerciseMenu();
      await tap(find.text('إضافة إلى Superset'));
      await tap(find.textContaining('في الحصة'));
      expect(workouts.supersetWrites, 3);
      expect(badgeFor(secondCard), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(workouts.reads, 1);
    },
  );

  testWidgets('previews finish, resets local edits and confirms discard once', (
    tester,
  ) async {
    final auth = TestAuthGateway(userId: 'account-a');
    addTearDown(auth.close);
    tester.platformDispatcher.localesTestValue = const [Locale('en')];
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final workouts = TestWorkoutRepository(catalog: repository);
    final started = await workouts.start(
      uid: 'account-a',
      name: 'Workout to finish',
      startedAt: DateTime.now(),
      bodyWeightKg: 72.5,
    );

    await tester.pumpWidget(
      testApp(
        TestPreferences(completed: true),
        auth,
        exerciseCatalog: repository,
        workouts: workouts,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Complete at least one valid main set'),
      findsOneWidget,
    );
    await tester.tap(find.text('Back').last);
    await tester.pumpAndSettle();

    final occurrence = (await workouts.addExercises(
      uid: 'account-a',
      workoutId: started.session.id,
      exerciseIds: ['builtin:barbell_bench_press'],
    )).single;
    final mainSet = occurrence.sets.single.copyWith(
      reps: 5,
      weightKg: 10,
      drops: [
        const WorkoutDrop(id: 'drop', reps: 3, weightKg: 8, isCompleted: true),
      ],
    );
    await workouts.updateSets(
      uid: 'account-a',
      workoutId: started.session.id,
      workoutExerciseId: occurrence.id,
      sets: [mainSet.copyWith(reps: 0)],
      autoFillEnabled: true,
    );
    final cubit = tester
        .element(find.byType(ActiveWorkoutPage))
        .read<ActiveWorkoutCubit>();
    await cubit.restore();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(
      find.text('Correct the highlighted values before finishing.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Close').last);
    await tester.pumpAndSettle();

    await workouts.updateSets(
      uid: 'account-a',
      workoutId: started.session.id,
      workoutExerciseId: occurrence.id,
      sets: [
        mainSet,
        mainSet.copyWith(id: 'unfinished', reps: 4, drops: []),
      ],
      autoFillEnabled: true,
    );
    await cubit.restore();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();

    expect(find.text('Workout summary'), findsOneWidget);
    final save = find.widgetWithText(AdaptiveButton, 'Finish and save');
    expect(tester.widget<AdaptiveButton>(save).enabled, isTrue);
    expect(find.text('74'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Workout duration')).dy,
      tester.getTopLeft(find.text('Training volume (kg)')).dy,
    );
    expect(
      tester.getSize(find.widgetWithText(Card, 'Completed reps')).height,
      tester.getSize(find.widgetWithText(Card, 'Main sets')).height,
    );
    expect(find.text('of 12'), findsOneWidget);
    expect(find.text('of 2'), findsOneWidget);

    await tester.tap(find.text('Start date'));
    await tester.pumpAndSettle();
    expect(find.byType(AppLabeledWheel), findsNWidgets(3));
    final day = tester.widget<AppLabeledWheel>(
      find.byType(AppLabeledWheel).first,
    );
    final selectedDay = day.controller.selectedItem == 0 ? 2 : 1;
    day.controller.jumpToItem(selectedDay - 1);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    final material = MaterialLocalizations.of(
      tester.element(find.byType(WorkoutFinishPage)),
    );
    expect(
      find.text(
        material.formatFullDate(
          started.session.startedAt.toLocal().copyWith(day: selectedDay),
        ),
      ),
      findsOneWidget,
    );
    expect(
      workouts.sessions['account-a']!.startedAt,
      started.session.startedAt,
    );

    await tester.tap(find.text('Workout duration'));
    await tester.pumpAndSettle();
    final wheels = tester
        .widgetList<AppLabeledWheel>(find.byType(AppLabeledWheel))
        .toList();
    expect(wheels, hasLength(2));
    wheels[0].controller.jumpToItem(1);
    wheels[1].controller.jumpToItem(30);
    await tester.pumpAndSettle();
    final sheetTop = tester
        .getRect(find.byType(AppHoursMinutesSheet))
        .topCenter;
    await tester.dragFrom(sheetTop - const Offset(0, 6), const Offset(0, 430));
    await tester.pumpAndSettle();
    expect(find.text('\u206601:30\u2069'), findsOneWidget);

    await tester.tap(find.text('Workout duration'));
    await tester.pumpAndSettle();
    final minutes = tester.widget<AppLabeledWheel>(
      find.byType(AppLabeledWheel).last,
    );
    minutes.controller.jumpToItem(31);
    await tester.tap(find.text('Done').last);
    await tester.pumpAndSettle();
    expect(find.text('\u206601:31\u2069'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Temporary title');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(workouts.sessions['account-a']!.name, 'Workout to finish');
    expect(
      workouts.sessions['account-a']!.exercises.single.sets.first.isCompleted,
      isFalse,
    );

    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('Workout to finish'), findsOneWidget);
    expect(find.text('\u206601:31\u2069'), findsNothing);
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 3.2;
    await tester.pumpAndSettle();
    tester.platformDispatcher.localesTestValue = const [Locale('ar')];
    await tester.pumpAndSettle();
    final page = find.byType(WorkoutFinishPage);
    expect(Directionality.of(tester.element(page)), TextDirection.rtl);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('حفظ')),
      findsOneWidget,
    );
    final finishScroll = find.descendant(
      of: page,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.down,
      ),
    );
    await tester.scrollUntilVisible(
      find.text('مدة الحصة'),
      120,
      scrollable: finishScroll,
    );
    expect(
      tester.getTopLeft(find.text('الحجم التدريبي (كجم)')).dy,
      greaterThan(tester.getTopLeft(find.text('مدة الحصة')).dy),
    );
    tester.platformDispatcher.localesTestValue = const [Locale('en')];
    await tester.pumpAndSettle();
    final discard = find.widgetWithText(AdaptiveButton, 'Discard workout');
    await tester.scrollUntilVisible(
      discard,
      180,
      scrollable: find
          .descendant(
            of: find.byType(WorkoutFinishPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(discard);
    await tester.pumpAndSettle();
    await tester.tap(discard.hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard workout').last);
    await tester.pumpAndSettle();
    expect(workouts.sessions['account-a'], isNull);
    expect(find.byType(WorkoutStartPage), findsOneWidget);
    expect(find.byType(MiniWorkoutBar), findsNothing);
  });

  for (final locale in ['en', 'ar']) {
    final isArabic = locale == 'ar';
    testWidgets('shows local source options at narrow large text in $locale', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 690);
      tester.platformDispatcher.textScaleFactorTestValue = 3.2;
      tester.platformDispatcher.localesTestValue = [Locale(locale)];
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final auth = TestAuthGateway(userId: 'account-a');
      addTearDown(auth.close);
      final workouts = TestWorkoutRepository(catalog: repository);
      final started = await workouts.start(
        uid: 'account-a',
        name: 'Original',
        startedAt: DateTime.now(),
        bodyWeightKg: 72.5,
        routine: const Routine(
          routineId: 'source',
          name: 'Original',
          exercises: [
            PlannedExercise(
              exerciseId: 'builtin:barbell_bench_press',
              sets: [PlannedSet(setId: 'original', reps: 5)],
            ),
          ],
        ),
      );
      final exercise = started.session.exercises.single;
      await workouts.updateSets(
        uid: 'account-a',
        workoutId: started.session.id,
        workoutExerciseId: exercise.id,
        sets: [exercise.sets.single.copyWith(reps: 8, isCompleted: true)],
        autoFillEnabled: false,
      );

      await tester.pumpWidget(
        testApp(
          TestPreferences(completed: true),
          auth,
          exerciseCatalog: repository,
          workouts: workouts,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(isArabic ? 'إنهاء' : 'Finish'));
      await tester.pumpAndSettle();

      final values = find.descendant(
        of: find.widgetWithText(
          ListTile,
          isArabic ? 'تحديث قيم الجولات' : 'Update set values',
        ),
        matching: find.byType(AppSwitch),
      );
      final plan = find.descendant(
        of: find.widgetWithText(
          ListTile,
          isArabic ? 'تحديث خطة الروتين' : 'Update routine plan',
        ),
        matching: find.byType(AppSwitch),
      );
      await tester.scrollUntilVisible(
        plan,
        180,
        scrollable: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<AppSwitch>(values).value, isTrue);
      expect(tester.widget<AppSwitch>(values).onChanged, isNotNull);
      expect(tester.widget<AppSwitch>(plan).value, isFalse);
      expect(tester.widget<AppSwitch>(plan).onChanged, isNotNull);
      await tester.tap(plan);
      await tester.pumpAndSettle();
      expect(tester.widget<AppSwitch>(plan).value, isTrue);
      expect(
        find.text(isArabic ? 'حفظ كروتين جديد' : 'Save as a new routine'),
        findsNothing,
      );
      final finishGate = Completer<void>();
      workouts.finishGate = finishGate.future;
      await tester.tap(
        find.widgetWithText(AdaptiveButton, isArabic ? 'حفظ' : 'Save'),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<AppSwitch>(values).onChanged, isNull);
      expect(tester.widget<AppSwitch>(plan).onChanged, isNull);

      finishGate.complete();
      await tester.pumpAndSettle();
      expect(workouts.completedWorkout?.id, started.session.id);
      expect(workouts.savedRoutineDraft, isNull);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'retries saving a workout as a routine and reports excluded exercises',
    (tester) async {
      final auth = TestAuthGateway(userId: 'account-a');
      addTearDown(auth.close);
      tester.platformDispatcher.localesTestValue = const [Locale('en')];
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final workouts = TestWorkoutRepository(catalog: repository);
      final started = await workouts.start(
        uid: 'account-a',
        name: 'Original name',
        startedAt: DateTime.now(),
        bodyWeightKg: 72.5,
      );
      final exercise = (await workouts.addExercises(
        uid: 'account-a',
        workoutId: started.session.id,
        exerciseIds: ['builtin:barbell_bench_press'],
      )).single;
      await workouts.updateSets(
        uid: 'account-a',
        workoutId: started.session.id,
        workoutExerciseId: exercise.id,
        sets: [
          exercise.sets.single.copyWith(
            reps: 5,
            weightKg: 10,
            isCompleted: true,
          ),
        ],
        autoFillEnabled: false,
      );

      await tester.pumpWidget(
        testApp(
          TestPreferences(completed: true),
          auth,
          exerciseCatalog: repository,
          workouts: workouts,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();

      final nameField = find.byType(TextFormField);
      await tester.enterText(nameField, 'Edited name');
      FocusScope.of(tester.element(nameField)).unfocus();
      await tester.pumpAndSettle();

      final saveAsRoutine = find.descendant(
        of: find.widgetWithText(ListTile, 'Save as a new routine'),
        matching: find.byType(AppSwitch),
      );
      await tester.scrollUntilVisible(
        saveAsRoutine,
        200,
        scrollable: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<AppSwitch>(saveAsRoutine).value, isFalse);
      await tester.tap(saveAsRoutine);
      await tester.pumpAndSettle();

      final save = find.widgetWithText(AdaptiveButton, 'Finish and save');
      workouts.failFinish = true;
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(
        find.text('Could not save the workout. Try again.'),
        findsOneWidget,
      );
      expect(workouts.sessions['account-a']?.name, 'Original name');
      await tester.tap(find.text('Close').last);
      await tester.pumpAndSettle();
      expect(find.byType(WorkoutFinishPage), findsOneWidget);

      workouts.failFinish = false;
      workouts.excludedExerciseIds = {exercise.exerciseId};
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(workouts.completedWorkout?.id, started.session.id);
      expect(workouts.completedWorkout?.name, 'Edited name');
      expect(workouts.savedRoutineDraft?.name, 'Edited name');
      expect(workouts.sessions['account-a'], isNull);
      expect(
        find.text('Deleted exercises were left out of the routine'),
        findsOneWidget,
      );
      expect(find.text(exercise.nameEn), findsOneWidget);
      await tester.tap(find.text('Close').last);
      await tester.pumpAndSettle();
      expect(find.byType(WorkoutStartPage), findsOneWidget);
      expect(find.byType(WorkoutFinishPage), findsNothing);
      expect(find.byType(MiniWorkoutBar), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    },
  );

  testWidgets('protects an exercise when only an invalid Drop is marked', (
    tester,
  ) async {
    final auth = TestAuthGateway(userId: 'account-a');
    addTearDown(auth.close);
    tester.platformDispatcher.localesTestValue = const [Locale('en')];
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final workouts = TestWorkoutRepository(catalog: repository);
    final started = await workouts.start(
      uid: 'account-a',
      name: 'Workout',
      startedAt: DateTime.now(),
      bodyWeightKg: 72.5,
    );
    final occurrence = (await workouts.addExercises(
      uid: 'account-a',
      workoutId: started.session.id,
      exerciseIds: ['builtin:barbell_bench_press'],
    )).single;
    final parentSet = occurrence.sets.single;
    await workouts.updateSets(
      uid: 'account-a',
      workoutId: started.session.id,
      workoutExerciseId: occurrence.id,
      sets: [
        parentSet.copyWith(
          drops: [const WorkoutDrop(id: 'marked-drop', isCompleted: true)],
        ),
      ],
      autoFillEnabled: true,
    );

    await tester.pumpWidget(
      testApp(
        TestPreferences(completed: true),
        auth,
        exerciseCatalog: repository,
        workouts: workouts,
      ),
    );
    await tester.pumpAndSettle();
    final dropRow = find.byKey(const ValueKey('marked-drop'));
    expect(
      find.descendant(of: dropRow, matching: find.byIcon(Icons.check)),
      findsOneWidget,
    );
    final card = find.byKey(ValueKey(occurrence.id));
    final menu = find.descendant(
      of: card,
      matching: find.byIcon(Icons.more_vert),
    );
    const warning = 'Completed sets and changes to this exercise will be lost.';
    for (final action in ['Replace exercise', 'Remove exercise']) {
      await tester.ensureVisible(menu);
      await tester.tap(menu);
      await tester.pumpAndSettle();
      expect(find.text('Add to Superset'), findsNothing);
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
      expect(find.text(warning), findsOneWidget);
      expect(
        workouts.sessions['account-a']!.exercises.single.id,
        occurrence.id,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text(warning), findsNothing);
    }

    final setMenu = find.byTooltip('Set 1 options');
    await tester.ensureVisible(setMenu);
    await tester.tap(setMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Drop'));
    await tester.pumpAndSettle();
    final savedSet =
        workouts.sessions['account-a']!.exercises.single.sets.single;
    expect(savedSet.drops, hasLength(2));
    expect(savedSet.drops.last.isCompleted, isFalse);
    expect(workouts.setWrites, 2);

    final reps = find.descendant(of: dropRow, matching: find.byTooltip('Reps'));
    await tester.ensureVisible(reps);
    await tester.tap(reps);
    await tester.pumpAndSettle();
    final wheel = tester.widget<AppWheelPicker>(find.byType(AppWheelPicker));
    wheel.controller.jumpToItem(9);
    await tester.pumpAndSettle();
    expect(workouts.setWrites, 2);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    final editedSet =
        workouts.sessions['account-a']!.exercises.single.sets.single;
    expect(editedSet.reps, 0);
    expect(editedSet.drops.first.reps, 8);
    expect(editedSet.drops.first.isCompleted, isTrue);
    expect(editedSet.drops.last.reps, 0);
    expect(workouts.setWrites, 3);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'keeps tab state through navigation and discards it on account change',
    (tester) async {
      final auth = TestAuthGateway(userId: 'account-a');
      addTearDown(auth.close);
      tester.platformDispatcher.localesTestValue = const [Locale('en')];
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(
        testApp(
          TestPreferences(completed: true),
          auth,
          exerciseCatalog: repository,
        ),
      );
      await tester.pumpAndSettle();

      final workout = find.byType(WorkoutStartPage);
      final catalog = find.byType(ExerciseCatalogPage);
      final router = GoRouter.of(tester.element(workout));
      final firstList = tester.element(workout).read<RoutineListCubit>();
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.training,
      );

      Future<void> select(String label) async {
        await tester.tap(
          find.descendant(
            of: find.byType(SegmentedButton<int>),
            matching: find.text(label),
          ),
        );
        await tester.pumpAndSettle();
      }

      await select('Library');
      final firstCatalog = tester.element(catalog).read<ExerciseCatalogCubit>();
      await tester.enterText(find.byType(TextField), 'treadmill');
      await tester.pumpAndSettle();
      await select('Library');
      expect(firstCatalog.state.search, 'treadmill');

      await select('History');
      expect(find.byType(HistoryPage), findsOneWidget);
      await select('Profile');
      expect(find.byType(ProfilePage), findsOneWidget);
      await select('Workout');
      expect(tester.element(workout).read<RoutineListCubit>(), same(firstList));
      await select('Library');
      expect(
        tester.element(catalog).read<ExerciseCatalogCubit>(),
        same(firstCatalog),
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'treadmill',
      );

      await tester.enterText(find.byType(TextField), 'press');
      firstCatalog.toggleGroup(ExerciseGroup.chest);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      final results = find.descendant(
        of: catalog,
        matching: find.byType(CustomScrollView),
      );
      await tester.drag(results, const Offset(0, -200));
      await tester.pumpAndSettle();
      final scrollable = find.descendant(
        of: results,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      );
      final scrollOffset = tester
          .state<ScrollableState>(scrollable)
          .position
          .pixels;
      expect(scrollOffset, greaterThan(0));
      await select('Library');
      expect(
        tester.state<ScrollableState>(scrollable).position.pixels,
        scrollOffset,
      );
      await select('History');
      await select('Library');
      expect(firstCatalog.state.groups, {ExerciseGroup.chest});
      expect(firstCatalog.state.search, 'press');
      expect(
        tester.state<ScrollableState>(scrollable).position.pixels,
        scrollOffset,
      );

      await select('Profile');
      auth.emitSession('account-b');
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      expect(workout, findsOneWidget);
      expect(firstList.isClosed, isTrue);
      expect(firstCatalog.isClosed, isTrue);
      expect(
        tester.element(workout).read<RoutineListCubit>(),
        isNot(same(firstList)),
      );
      await select('Library');
      final secondCatalog = tester
          .element(catalog)
          .read<ExerciseCatalogCubit>();
      expect(secondCatalog.uid, 'account-b');
      expect(secondCatalog.state.search, isEmpty);

      await tester.enterText(find.byType(TextField), 'private search');
      await tester.pumpAndSettle();
      auth.emitSession(null);
      await tester.pumpAndSettle();
      expect(find.byType(MainNavigationShell), findsNothing);
      auth.emitSession('account-a');
      await tester.pumpAndSettle();
      expect(workout, findsOneWidget);
      await select('Library');
      expect(
        tester.element(catalog).read<ExerciseCatalogCubit>().state.search,
        isEmpty,
      );
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      expect(secondCatalog.isClosed, isTrue);
    },
  );

  testWidgets('blocks system back on every root and preserves direct links', (
    tester,
  ) async {
    final auth = TestAuthGateway(userId: 'owner');
    addTearDown(auth.close);
    await tester.pumpWidget(
      testApp(
        TestPreferences(completed: true),
        auth,
        exerciseCatalog: repository,
      ),
    );
    await tester.pumpAndSettle();
    final router = GoRouter.of(
      tester.element(find.byType(MainNavigationShell)),
    );
    for (final (index, path) in [
      AppRoutes.training,
      AppRoutes.exerciseCatalog,
      AppRoutes.history,
      AppRoutes.profile,
    ].indexed) {
      router.go(path);
      await tester.pumpAndSettle();
      final navigation = find.byType(SegmentedButton<int>);
      final bar = tester.widget<SegmentedButton<int>>(navigation);
      expect(bar.selected, {index});
      final selectedDestination = bar.segments[index].label as Container;
      final selectedDecoration =
          selectedDestination.decoration! as BoxDecoration;
      expect(
        selectedDecoration.color,
        Theme.of(tester.element(navigation)).colorScheme.primary,
      );
      expect(
        selectedDecoration.borderRadius,
        BorderRadius.circular(AppRadius.navigationDestinationRadius),
      );
      expect(selectedDestination.child, isA<Column>());
      expect(find.byType(BackButton), findsNothing);
      expect(await router.routerDelegate.popRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, path);
    }
  });

  testWidgets('uses the package native tab bar on iOS 26', (tester) async {
    PlatformInfo.debugIsIOSOverride = true;
    PlatformInfo.debugIOSVersionOverride = 26;
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() {
      PlatformInfo.debugIsIOSOverride = null;
      PlatformInfo.debugIOSVersionOverride = null;
      debugDefaultTargetPlatformOverride = null;
    });
    final auth = TestAuthGateway(userId: 'owner');
    addTearDown(auth.close);
    await tester.pumpWidget(
      testApp(
        TestPreferences(completed: true),
        auth,
        exerciseCatalog: repository,
      ),
    );
    await tester.pumpAndSettle();
    final nativeBar = find.byType(IOS26NativeTabBar);
    expect(tester.widget<IOS26NativeTabBar>(nativeBar).selectedIndex, 0);
    tester.widget<IOS26NativeTabBar>(nativeBar).onTap(1);
    await tester.pumpAndSettle();
    expect(find.byType(ExerciseCatalogPage), findsOneWidget);
    expect(tester.widget<IOS26NativeTabBar>(nativeBar).selectedIndex, 1);
    expect(find.byType(SegmentedButton<int>), findsNothing);

    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(844, 390);
    tester.view.padding = const FakeViewPadding(bottom: 20);
    mockDeviceOrientation('LandscapeLeft');
    await tester.pumpAndSettle();
    final catalog = find.byType(ExerciseCatalogPage);
    final cubit = tester.element(catalog).read<ExerciseCatalogCubit>();
    await tester.enterText(find.byType(TextField), 'press');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final scrollable = find.descendant(
      of: catalog,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.down,
      ),
    );
    final lastExercise = find.byKey(
      ValueKey(cubit.state.results.last.exerciseId),
    );
    await tester.scrollUntilVisible(lastExercise, 200, scrollable: scrollable);
    final position = tester.state<ScrollableState>(scrollable).position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(
      tester.getRect(lastExercise).bottom,
      lessThanOrEqualTo(tester.getRect(nativeBar).top),
    );
    await tester.tap(lastExercise);
    await tester.pumpAndSettle();
    expect(nativeBar, findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(nativeBar, findsOneWidget);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets(
      'preserves branch state when window layout and direction change on ${platform.name}',
      (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        PlatformInfo.debugIsIOSOverride = platform == TargetPlatform.iOS;
        PlatformInfo.debugIOSVersionOverride = 18;
        addTearDown(() {
          debugDefaultTargetPlatformOverride = null;
          PlatformInfo.debugIsIOSOverride = null;
          PlatformInfo.debugIOSVersionOverride = null;
        });
        final auth = TestAuthGateway(userId: 'owner');
        addTearDown(auth.close);
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 640);
        tester.platformDispatcher.localesTestValue = const [Locale('ar')];
        tester.platformDispatcher.textScaleFactorTestValue = 3.2;
        await tester.pumpWidget(
          testApp(
            TestPreferences(completed: true),
            auth,
            exerciseCatalog: repository,
          ),
        );
        await tester.pumpAndSettle();
        final navigation = find.byType(SegmentedButton<int>);
        final isIOS = platform == TargetPlatform.iOS;
        Finder destination(String label) => isIOS
            ? find
                  .descendant(
                    of: find.byType(CupertinoTabBar),
                    matching: find.text(label),
                  )
                  .last
            : find.descendant(of: navigation, matching: find.text(label));
        expect(
          tester.getCenter(destination('التمرين')).dx,
          greaterThan(tester.getCenter(destination('المكتبة')).dx),
        );
        await tester.tap(destination('المكتبة'));
        await tester.pumpAndSettle();
        final catalog = find.byType(ExerciseCatalogPage);
        final cubit = tester.element(catalog).read<ExerciseCatalogCubit>();
        expect(MediaQuery.textScalerOf(tester.element(catalog)).scale(10), 32);
        expect(
          MediaQuery.textScalerOf(tester.element(destination('المكتبة')))
              .scale(10),
          20,
        );
        await tester.enterText(find.byType(TextField), 'bench');
        await tester.pumpAndSettle();

        for (final size in [
          const Size(599, 720),
          const Size(600, 720),
          const Size(839, 460),
          const Size(840, 460),
          const Size(900, 320),
          const Size(1120, 800),
          const Size(320, 640),
        ]) {
          tester.view.physicalSize = size;
          await tester.pumpAndSettle();
          expect(
            tester.element(catalog).read<ExerciseCatalogCubit>(),
            same(cubit),
          );
          expect(cubit.state.search, 'bench');
          expect(navigation, isIOS ? findsNothing : findsOneWidget);
          expect(find.byType(ChoiceChip), findsNothing);
          final workoutLabel = tester.getRect(destination('التمرين'));
          final libraryLabel = tester.getRect(destination('المكتبة'));
          expect(workoutLabel.center.dx, greaterThan(libraryLabel.center.dx));
          expect(workoutLabel.bottom, greaterThan(size.height / 2));
          expect(tester.takeException(), isNull);
        }

        tester.platformDispatcher.localesTestValue = const [Locale('en')];
        tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
        await tester.pumpAndSettle();
        expect(
          tester.getCenter(destination('Workout')).dx,
          lessThan(tester.getCenter(destination('Library')).dx),
        );
        expect(
          tester.element(catalog).read<ExerciseCatalogCubit>(),
          same(cubit),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
