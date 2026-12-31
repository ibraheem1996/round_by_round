import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:round_by_round/app/workout_start_page.dart';
import 'package:round_by_round/app/navigation/main_navigation_shell.dart';
import 'package:round_by_round/features/exercises/data/asset_exercise_catalog_repository.dart';
import 'package:round_by_round/features/exercises/domain/exercise_definition.dart';
import 'package:round_by_round/features/exercises/presentation/catalog/exercise_catalog_cubit.dart';
import 'package:round_by_round/features/exercises/presentation/catalog/exercise_catalog_page.dart';
import 'package:round_by_round/features/exercises/presentation/catalog/widgets/exercise_catalog_card.dart';
import 'package:round_by_round/features/routines/domain/routine.dart';
import 'package:round_by_round/features/routines/domain/routine_repository.dart';
import 'package:round_by_round/features/routines/presentation/cubit/routine_editor_cubit.dart';
import 'package:round_by_round/features/routines/presentation/cubit/routine_editor_state.dart';
import 'package:round_by_round/features/routines/presentation/routine_details_page.dart';
import 'package:round_by_round/features/routines/presentation/routine_editor_page.dart';
import 'package:round_by_round/features/routines/presentation/widgets/routine_details_exercise_card.dart';
import 'package:round_by_round/features/routines/presentation/widgets/routine_card.dart';
import 'package:round_by_round/features/routines/presentation/widgets/routine_planned_set_row.dart';
import 'package:round_by_round/features/routines/presentation/widgets/routine_exercises_section.dart';
import 'package:round_by_round/shared/design_system/app_aspect_ratios.dart';
import 'package:round_by_round/shared/design_system/app_icon_sizes.dart';
import 'package:round_by_round/shared/design_system/app_radius.dart';
import 'package:round_by_round/shared/design_system/app_text_scale_limits.dart';
import 'package:round_by_round/shared/widgets/app_exercise_thumbnail.dart';
import 'package:round_by_round/shared/widgets/app_wheel_picker.dart';
import 'package:round_by_round/shared/widgets/app_superset_badge.dart';

import '../../support/mock_device_orientation.dart';
import '../../support/test_auth_gateway.dart';
import '../../support/test_custom_exercise_repository.dart';
import '../../support/test_preferences.dart';

void main() {
  setUpAll(_catalog.loadAll);

  testWidgets('reads the live plan and copies it through the create editor', (
    tester,
  ) async {
    mockDeviceOrientation('PortraitUp');
    tester.view.physicalSize = const Size(340, 650);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 3.2;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.view.reset);
    const benchId = 'builtin:barbell_bench_press';
    const missingId = 'custom_00000000000000000001';
    const routine = Routine(
      routineId: 'original',
      name: 'Strength and conditioning with a long display name',
      exercises: [
        PlannedExercise(
          exerciseId: benchId,
          supersetId: 1,
          sets: [
            PlannedSet(
              setId: 'bench',
              reps: 0,
              drops: [PlannedDrop(dropId: 'drop', reps: 9)],
            ),
            PlannedSet(setId: 'second', reps: 4),
          ],
        ),
        PlannedExercise(
          exerciseId: missingId,
          supersetId: 1,
          sets: [PlannedSet(setId: 'missing', reps: 987)],
        ),
      ],
    );
    final routines = _Routines([routine]);
    final customExercises = TestCustomExerciseRepository();
    await _openWorkout(tester, routines, customExercises: customExercises);
    final routineName = find.text(routine.name);
    for (
      var attempt = 0;
      attempt < 25 && routineName.hitTestable().evaluate().isEmpty;
      attempt++
    ) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -80));
      await tester.pumpAndSettle();
    }
    await tester.pumpAndSettle();
    final menuIcon = tester.element(find.byIcon(Icons.more_vert));
    expect(
      IconTheme.of(menuIcon).color,
      Theme.of(menuIcon).colorScheme.onSurfaceVariant,
    );
    await _tap(tester, routineName);
    expect(find.byType(RoutineDetailsPage), findsOneWidget);
    final back = find.byType(BackButton);
    final backIcon = find.descendant(of: back, matching: find.byType(Icon));
    final largeBackIconSize = tester.getSize(backIcon);
    tester.platformDispatcher.textScaleFactorTestValue = 1;
    await tester.pumpAndSettle();
    expect(tester.getSize(backIcon).width, lessThan(largeBackIconSize.width));
    tester.platformDispatcher.textScaleFactorTestValue = 3.2;
    await tester.pumpAndSettle();
    final toolbarIconSize = AppIconSizes.toolbarControl(tester.element(back));
    expect(largeBackIconSize.width, toolbarIconSize);
    expect(tester.getSize(find.byIcon(Icons.more_vert)).width, toolbarIconSize);
    double scaleFor(Finder finder) {
      return MediaQuery.textScalerOf(tester.element(finder)).scale(10) / 10;
    }

    expect(
      scaleFor(find.text('Routine details')),
      lessThanOrEqualTo(AppTextScaleLimits.toolbar),
    );
    final initialBackPosition = tester.getCenter(back);
    final appBarMaterial = find
        .descendant(of: find.byType(AppBar), matching: find.byType(Material))
        .first;
    final appBarColor = tester.widget<Material>(appBarMaterial).color;
    expect(appBarColor, Theme.of(tester.element(back)).scaffoldBackgroundColor);
    expect(Theme.of(tester.element(back)).brightness, Brightness.dark);
    expect(
      IconTheme.of(tester.element(backIcon)).color,
      Theme.of(tester.element(back)).colorScheme.onSurfaceVariant,
    );
    await tester.scrollUntilVisible(find.text('3 planned sets'), 100);
    expect(find.text('3 planned sets'), findsOneWidget);
    expect(find.byType(RoutinePlannedSetRow), findsNothing);
    final first = find.byKey(const ValueKey(benchId));
    await tester.scrollUntilVisible(find.text('D1'), 150);
    expect(scaleFor(find.text('D1')), AppTextScaleLimits.contentCard);
    expect(
      find.descendant(of: first, matching: find.text('0')),
      findsOneWidget,
    );
    expect(find.descendant(of: first, matching: find.text('—')), findsWidgets);
    await tester.scrollUntilVisible(find.text('Exercise unavailable'), 150);
    expect(find.text('987'), findsNothing);
    await customExercises.save(
      'account-a',
      const ExerciseDefinition(
        exerciseId: missingId,
        source: ExerciseSource.custom,
        customName: 'Restored exercise',
        aliases: [],
        activity: ExerciseActivity.strength,
        trackingType: ExerciseTrackingType.repsOnly,
        group: ExerciseGroup.chest,
        sortOrder: 0,
      ),
      create: true,
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('987'), 100);
    expect(find.text('Exercise unavailable'), findsNothing);
    final customCard = find.byKey(const ValueKey(missingId));
    expect(
      find.descendant(of: customCard, matching: find.text('Custom')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: first, matching: find.text('Custom')),
      findsNothing,
    );
    expect(find.byType(AppSupersetBadge), findsWidgets);
    expect(tester.getCenter(back), initialBackPosition);
    expect(tester.widget<Material>(appBarMaterial).color, appBarColor);
    final badgeWrap = find.descendant(
      of: customCard,
      matching: find.byType(Wrap),
    );
    expect(
      tester.widget<Wrap>(badgeWrap).children.first,
      isA<AppSupersetBadge>(),
    );
    final customBadge = find.descendant(
      of: customCard,
      matching: find.text('Custom'),
    );
    expect(scaleFor(customBadge), AppTextScaleLimits.badge);
    expect(tester.takeException(), isNull);

    await _tap(tester, find.byIcon(Icons.more_vert));
    await _tap(tester, find.text('Copy routine'));
    expect(find.text('${routine.name} (Copy)'), findsOneWidget);
    expect(routines.createCalls, 0);
    await _tap(tester, find.text('Save'));
    expect(routines.createCalls, 1);
    expect(routines.routines.first.exercises, routine.exercises);
    expect(routines.routines.first.routineId, isNot(routine.routineId));
    expect(find.byType(RoutineDetailsPage), findsOneWidget);

    final editButton = find.widgetWithText(TextButton, 'Edit routine');
    await tester.scrollUntilVisible(editButton.hitTestable(), -100);
    await tester.pumpAndSettle();
    await _tap(tester, editButton);
    await tester.enterText(find.byType(TextFormField), 'Renamed original');
    await _tap(tester, find.text('Save'));
    expect(find.byType(RoutineDetailsPage), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Renamed original'), -100);
    expect(find.text('Renamed original'), findsOneWidget);
    expect(routines.routines.first.name, '${routine.name} (Copy)');

    await routines.remove('account-a', routine.routineId);
    await tester.pumpAndSettle();
    expect(find.text('This routine is unavailable.'), findsOneWidget);
    expect(find.byType(RoutineDetailsExerciseCard), findsNothing);
  });

  testWidgets(
    'copies from the Arabic card and handles confirmation and deletion',
    (tester) async {
      mockDeviceOrientation('PortraitUp');
      final routines = _Routines([
        const Routine(routineId: 'original', name: 'روتين'),
      ]);
      await _openWorkout(tester, routines, language: 'ar');
      await _tap(tester, find.byIcon(Icons.more_vert));
      await _tap(tester, find.text('نسخ الروتين'));
      expect(find.text('روتين (نسخة)'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(routines.createCalls, 0);

      await _tap(tester, find.byIcon(Icons.more_vert));
      await _tap(tester, find.text('نسخ الروتين'));
      await tester.enterText(find.byType(TextFormField), 'نسختي');
      await _tap(tester, find.text('حفظ'));
      expect(routines.routines.first.name, 'نسختي');

      await _tap(tester, find.text('روتين'));
      final menu = find.byIcon(Icons.more_vert);
      final delete = find.text('حذف الروتين');
      await _tap(tester, menu);
      await _tap(tester, delete);
      final strings = MaterialLocalizations.of(
        tester.element(find.byType(AlertDialog)),
      );
      await _tap(tester, find.text(strings.cancelButtonLabel));
      expect(routines.routines.length, 2);

      routines.failNextRemove = true;
      await _tap(tester, menu);
      await _tap(tester, delete);
      await _tap(tester, find.widgetWithText(TextButton, 'حذف الروتين'));
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.byType(RoutineDetailsPage), findsOneWidget);
      await _tap(tester, menu);
      await _tap(tester, delete);
      await _tap(tester, find.widgetWithText(TextButton, 'حذف الروتين'));
      expect(find.byType(RoutineDetailsPage), findsNothing);
      expect(find.text('نسختي'), findsOneWidget);
      expect(routines.routines.length, 1);
    },
  );

  for (final language in ['en', 'ar']) {
    testWidgets('adds a Superset from the ordered sheet in $language', (
      tester,
    ) async {
      mockDeviceOrientation('PortraitUp');
      tester.view.physicalSize = const Size(340, 660);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      final definitions = (await _catalog.loadAll()).take(3).toList();
      final exercises = [
        for (final definition in definitions)
          PlannedExercise(exerciseId: definition.exerciseId),
      ];
      await _openWorkout(
        tester,
        _Routines([
          Routine(routineId: 'mixed', name: 'Mixed', exercises: exercises),
        ]),
        language: language,
      );
      await _tap(
        tester,
        find
            .byWidgetPredicate(
              (widget) => widget is PopupMenuButton && widget.tooltip == null,
            )
            .first,
      );
      await _tap(
        tester,
        find.text(language == 'ar' ? 'تعديل الروتين' : 'Edit routine'),
      );

      final exerciseId = exercises.first.exerciseId;
      final add = find.text(
        language == 'ar' ? 'إضافة إلى Superset' : 'Add to Superset',
      );
      final remove = find.text(
        language == 'ar' ? 'إزالة من Superset' : 'Remove from Superset',
      );
      final sheet = find.byType(BottomSheet);
      final exerciseMenu = find.descendant(
        of: find.byKey(ValueKey(exerciseId)),
        matching: find.byWidgetPredicate(
          (widget) => widget is PopupMenuButton && widget.tooltip == null,
        ),
      );
      await tester.scrollUntilVisible(
        exerciseMenu,
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await _openExerciseMenu(tester, exerciseId);
      await _tap(tester, add);
      final candidates = find.descendant(
        of: sheet,
        matching: find.byType(ListTile),
      );
      expect(
        tester
            .widgetList<ListTile>(candidates)
            .map((tile) => (tile.title as Text).data),
        definitions
            .skip(1)
            .map((definition) => definition.displayName(language)),
      );
      Navigator.of(tester.element(sheet)).pop();
      await tester.pumpAndSettle();
      expect(find.text('Superset'), findsNothing);
      await _openExerciseMenu(tester, exerciseId);
      await _tap(tester, add);
      await _tap(tester, candidates.first);
      final badges = tester.widgetList<AppSupersetBadge>(
        find.byType(AppSupersetBadge),
      );
      expect(badges.map((badge) => badge.color).toSet(), hasLength(1));
      expect(find.text('Superset'), findsAtLeastNWidgets(1));
      await _openExerciseMenu(tester, exerciseId);
      expect(add, findsNothing);
      await _tap(tester, remove);
      expect(find.text('Superset'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  test('Superset colors are unique and independent of exercise order in both themes', () {
    final memberships = List<int>.generate(1500, (index) => index + 1);
    for (final brightness in Brightness.values) {
      final colors = AppSupersetBadge.colorsFor(
        supersetIds: memberships,
        brightness: brightness,
      );
      expect(colors.values.toSet(), hasLength(memberships.length));
      expect(
        AppSupersetBadge.colorsFor(
          supersetIds: [...memberships.reversed, 1],
          brightness: brightness,
        ),
        colors,
      );
      expect(colors[1], isNot(colors[2]));
    }
  });

  testWidgets('retries the routine list after its stream ends with an error', (
    tester,
  ) async {
    mockDeviceOrientation('PortraitUp');
    final routines = _Routines()..failNextListRead = true;
    await _openWorkout(tester, routines);

    expect(find.text('Couldn’t load your routines.'), findsOneWidget);
    await _tap(tester, find.text('Retry'));
    expect(find.text('No routines yet'), findsOneWidget);
  });

  testWidgets('opens Workout and protects the draft on failure and back', (
    tester,
  ) async {
    mockDeviceOrientation('PortraitUp');
    final routines = _Routines();
    await _openWorkout(tester, routines);
    expect(find.text('No routines yet'), findsOneWidget);
    final createButton = find.widgetWithText(FilledButton, 'Create routine');
    final buttonMaterial = find
        .descendant(of: createButton, matching: find.byType(Material))
        .first;
    final shape = tester.widget<Material>(buttonMaterial).shape;
    expect(shape, isA<RoundedRectangleBorder>());
    expect(
      (shape as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(AppRadius.primaryButtonRadius),
    );
    await _tap(tester, find.text('Create routine'));
    await _tap(tester, find.text('Save'));
    expect(find.text('Enter a routine name.'), findsOneWidget);

    const name = 'Upper body';
    await tester.enterText(find.byType(TextFormField), name);
    final attempt = Completer<void>();
    routines.beforeCreate = () => attempt.future;
    await tester.tap(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(routines.createCalls, 1);

    attempt.completeError(StateError('Write failed'));
    await tester.pumpAndSettle();
    expect(find.text('Couldn’t save the routine. Try again.'), findsOneWidget);
    expect(find.text(name), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await _tap(tester, find.text('Keep editing'));
    expect(find.text(name), findsOneWidget);

    routines.beforeCreate = null;
    await _tap(tester, find.text('Save'));
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text(name), findsOneWidget);
    expect(find.text('1 routine'), findsOneWidget);

    await _tap(tester, find.text('Create routine'));
    await tester.enterText(find.byType(TextFormField), 'Discard me');
    await _tap(tester, find.byTooltip('Back'));
    await _tap(tester, find.text('Discard'));
    expect(find.text('Discard me'), findsNothing);
    expect(find.text('1 routine'), findsOneWidget);
  });

  testWidgets(
    'opens protected links and clears the editor and picker on account change',
    (tester) async {
      mockDeviceOrientation('PortraitUp');
      final gateway = TestAuthGateway(userId: 'account-a');
      final customExercises = TestCustomExerciseRepository();
      addTearDown(gateway.close);
      tester.platformDispatcher.localesTestValue = const [Locale('en')];
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(
        testApp(
          TestPreferences(completed: true),
          gateway,
          customExercises: customExercises,
          exerciseCatalog: _catalog,
        ),
      );
      await tester.pumpAndSettle();

      final home = find.byType(WorkoutStartPage);
      final router = GoRouter.of(tester.element(home));
      router.go('/library/pick');
      await tester.pumpAndSettle();
      expect(find.text('Add exercises'), findsOneWidget);
      expect(find.text('210 exercises'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/library');
      expect(find.byType(MainNavigationShell), findsOneWidget);

      router.go('/training/routines/new');
      await tester.pumpAndSettle();
      final editorPage = find.byType(RoutineEditorPage);
      final nameField = find.byType(TextFormField);
      final previousEditor = tester
          .element(editorPage)
          .read<RoutineEditorCubit>();
      await tester.enterText(nameField, 'Previous account draft');
      await _tap(tester, find.text('Add exercise'));
      final pickerPage = find.byType(ExerciseCatalogPage);
      final previousPicker = tester
          .element(pickerPage)
          .read<ExerciseCatalogCubit>();
      expect(router.canPop(), isTrue);

      gateway.emitSession('account-b');
      await tester.pumpAndSettle();
      // Let the catalog's subscription cancellation finish outside fake time.
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      expect(home, findsOneWidget);
      final nextRouter = GoRouter.of(tester.element(home));
      expect(nextRouter.canPop(), isFalse);
      expect(
        find.byType(ExerciseCatalogPage, skipOffstage: false),
        findsNothing,
      );
      expect(previousEditor.isClosed, isTrue);
      expect(previousPicker.isClosed, isTrue);

      nextRouter.go('/training/routines/new');
      await tester.pumpAndSettle();
      final newNameField = tester.widget<EditableText>(
        find.byType(EditableText),
      );
      expect(newNameField.controller.text, isEmpty);
    },
  );

  testWidgets(
    'resolves a missing definition live for the active account without changing the draft',
    (tester) async {
      mockDeviceOrientation('PortraitUp');
      const exerciseId = 'custom_00000000000000000001';
      const routineId = 'existing-routine';
      const definition = ExerciseDefinition(
        exerciseId: exerciseId,
        source: ExerciseSource.custom,
        customName: 'Intervals arrived',
        aliases: [],
        activity: ExerciseActivity.strength,
        trackingType: ExerciseTrackingType.weightReps,
        group: ExerciseGroup.chest,
        sortOrder: 0,
      );
      const storedSet = PlannedSet(setId: 'retained', weightKg: 2.125, reps: 0);
      final customExercises = TestCustomExerciseRepository();
      final routines = _Routines([
        const Routine(
          routineId: routineId,
          name: 'Existing routine',
          exercises: [
            PlannedExercise(exerciseId: exerciseId, sets: [storedSet]),
          ],
        ),
      ]);
      await _openWorkout(tester, routines, customExercises: customExercises);

      final routineCard = find.byKey(const ValueKey(routineId));
      final menu = find.descendant(
        of: routineCard,
        matching: find.byWidgetPredicate(
          (widget) => widget is PopupMenuButton && widget.tooltip == null,
        ),
      );
      await _tap(tester, menu);
      await _tap(tester, find.text('Edit routine'));
      await tester.enterText(find.byType(TextFormField), 'Work in progress');
      expect(find.text('Exercise unavailable'), findsWidgets);
      expect(find.text('Weight'), findsNothing);
      expect(_exerciseTileOrder(tester), [exerciseId]);

      await customExercises.save('account-b', definition, create: true);
      await tester.pumpAndSettle();
      expect(find.text('Exercise unavailable'), findsOneWidget);

      await customExercises.save('account-a', definition, create: true);
      await tester.pumpAndSettle();
      expect(find.text('Intervals arrived'), findsOneWidget);
      expect(find.text('2.125'), findsOneWidget);
      expect(find.text('Work in progress'), findsOneWidget);
      expect(_exerciseTileOrder(tester), [exerciseId]);

      await _tap(tester, find.text('Save'));
      expect(
        routines.routines.single.exercises.map(
          (exercise) => exercise.exerciseId,
        ),
        [exerciseId],
      );
      expect(routines.routines.single.exercises.single.sets, [storedSet]);
      expect(find.text('Intervals arrived'), findsOneWidget);
    },
  );

  testWidgets(
    'adds multiple exercises, replaces one, and saves the edited order',
    (tester) async {
      mockDeviceOrientation('PortraitUp');
      final routines = _Routines();
      final custom = TestCustomExerciseRepository();
      const customId = 'custom_00000000000000000001';
      const benchId = 'builtin:barbell_bench_press';
      const treadmillId = 'builtin:treadmill_run';
      const customName = 'Evening track intervals';
      const customExercise = ExerciseDefinition(
        exerciseId: customId,
        source: ExerciseSource.custom,
        customName: customName,
        aliases: [],
        activity: ExerciseActivity.cardio,
        trackingType: ExerciseTrackingType.duration,
        group: ExerciseGroup.cardio,
        sortOrder: 0,
      );
      await custom.save('account-a', customExercise, create: true);
      await _openWorkout(tester, routines, customExercises: custom);

      await _tap(tester, find.text('Create routine'));
      await tester.enterText(find.byType(TextFormField), 'Mixed routine');
      final editor = tester
          .element(find.byType(RoutineEditorPage))
          .read<RoutineEditorCubit>();
      await _tap(tester, find.text('Add exercise'));
      expect(find.text('Add exercises'), findsOneWidget);
      final pickerContext = tester.element(find.byType(ExerciseCatalogPage));
      final router = GoRouter.of(pickerContext);
      expect(
        Navigator.of(pickerContext),
        same(router.routerDelegate.navigatorKey.currentState),
      );
      final hiddenShell = tester.widget<MainNavigationShell>(
        find.byType(MainNavigationShell, skipOffstage: false),
      );
      expect(hiddenShell.navigationShell.currentIndex, 0);
      expect(find.byType(MainNavigationShell), findsNothing);

      final picker = pickerContext.read<ExerciseCatalogCubit>();
      await _tap(tester, find.widgetWithText(FilledButton, 'Create'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        tester
            .element(find.byType(ExerciseCatalogPage))
            .read<ExerciseCatalogCubit>(),
        same(picker),
      );
      final emptyConfirmation = find.widgetWithText(FilledButton, 'Add (0)');
      expect(tester.widget<FilledButton>(emptyConfirmation).onPressed, isNull);

      await _searchForExercise(tester, 'Barbell Bench Press');
      final bench = find.byKey(const ValueKey(benchId));
      await _tap(tester, bench);
      final benchCard = find.descendant(of: bench, matching: find.byType(Card));
      final border =
          tester.widget<Card>(benchCard).shape as RoundedRectangleBorder;
      expect(
        border.side.color.withValues(alpha: 1),
        Theme.of(tester.element(benchCard)).colorScheme.primary,
      );
      expect(border.side.width, 2);
      expect(
        find.descendant(of: bench, matching: find.widgetWithText(Badge, '1')),
        findsOneWidget,
      );
      expect(find.text('Add (1)'), findsOneWidget);

      await _searchForExercise(tester, customName);
      final customCard = find.byKey(const ValueKey(customId));
      await _tap(tester, customCard);
      expect(find.text('Add (2)'), findsOneWidget);
      final customBadge = find.descendant(
        of: customCard,
        matching: find.widgetWithText(Badge, '2'),
      );
      expect(customBadge, findsOneWidget);
      await _tap(tester, customCard);
      expect(customBadge, findsNothing);
      expect(find.text('Add (1)'), findsOneWidget);
      await _tap(tester, customCard);
      await _tap(tester, find.text('Add (2)'));
      expect(find.text('Mixed routine'), findsOneWidget);
      expect(
        tester
            .element(find.byType(RoutineEditorPage))
            .read<RoutineEditorCubit>(),
        same(editor),
      );
      expect(_exerciseTileOrder(tester), [benchId, customId]);

      final addExercise = find.text('Add exercise');
      await tester.scrollUntilVisible(
        addExercise,
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await _tap(tester, addExercise);
      await _searchForExercise(tester, 'Barbell Bench Press');
      final alreadyAddedCard = find.descendant(
        of: find.byKey(const ValueKey(benchId)),
        matching: find.byType(ExerciseCatalogCard),
      );
      final addedLabel = find.descendant(
        of: alreadyAddedCard,
        matching: find.text('Already added'),
      );
      final labelSize = tester.getRect(addedLabel).size;
      await tester.tap(alreadyAddedCard);
      await tester.pump();
      expect(tester.getRect(addedLabel).width, greaterThan(labelSize.width));
      expect(tester.widget<FilledButton>(emptyConfirmation).onPressed, isNull);
      await tester.pumpAndSettle();
      expect(tester.getRect(addedLabel).size, labelSize);
      expect(find.text('Add exercises'), findsOneWidget);

      await _searchForExercise(tester, 'treadmill');
      await _tap(tester, find.byKey(const ValueKey(treadmillId)));
      expect(find.text('Add (1)'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(_exerciseTileOrder(tester), [benchId, customId]);

      await _openExerciseMenu(tester, benchId);
      await _tap(tester, find.text('Add to Superset'));
      await _tap(
        tester,
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(customName),
        ),
      );
      await _openExerciseMenu(tester, benchId);
      await _tap(tester, find.text('Replace exercise'));
      expect(find.widgetWithText(AppBar, 'Replace exercise'), findsOneWidget);
      expect(find.text('Add (0)'), findsNothing);
      await _searchForExercise(tester, customName);
      expect(find.text('Already added'), findsOneWidget);
      await _tap(tester, customCard);
      expect(find.widgetWithText(AppBar, 'Replace exercise'), findsOneWidget);
      await _searchForExercise(tester, 'treadmill');
      await _tap(tester, find.byKey(const ValueKey(treadmillId)));
      expect(_exerciseTileOrder(tester), [treadmillId, customId]);

      await tester.longPress(
        find
            .descendant(
              of: find.byKey(const ValueKey(treadmillId)),
              matching: find.byType(InkWell),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Done'), findsOneWidget);
      expect(find.text('Save'), findsNothing);
      final dragHandle = find.descendant(
        of: find.byKey(const ValueKey(treadmillId)),
        matching: find.byIcon(Icons.drag_handle),
      );
      final treadmillBadge = find.descendant(
        of: find.byKey(const ValueKey(treadmillId)),
        matching: find.byType(AppSupersetBadge),
      );
      final supersetColor = tester
          .widget<AppSupersetBadge>(treadmillBadge)
          .color;
      final dragStart = tester.getCenter(dragHandle);
      final nextTile = tester.getCenter(find.byKey(const ValueKey(customId)));
      final dragDistance = nextTile.dy - dragStart.dy;
      final drag = await tester.startGesture(dragStart);
      for (var step = 0; step < 6; step++) {
        await drag.moveBy(Offset(0, dragDistance / 4));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await drag.up();
      await tester.pumpAndSettle();
      expect(_exerciseTileOrder(tester), [customId, treadmillId]);
      expect(
        tester.widget<AppSupersetBadge>(treadmillBadge).color,
        supersetColor,
      );

      await _tap(tester, dragHandle);
      await _tap(tester, find.text('Move up'));
      expect(_exerciseTileOrder(tester), [treadmillId, customId]);
      await _tap(tester, find.text('Done'));
      expect(routines.createCalls, 0);
      expect(find.byIcon(Icons.drag_handle), findsNothing);
      await _tap(tester, find.text('Reorder exercises'));
      expect(find.byIcon(Icons.drag_handle), findsWidgets);
      await _tap(tester, find.text('Done'));

      await _openExerciseMenu(tester, treadmillId);
      await _tap(tester, find.text('Remove exercise'));
      expect(find.byType(AppSupersetBadge), findsNothing);
      await _openExerciseMenu(tester, customId);
      expect(find.text('Add to Superset'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await _tap(tester, find.text('Keep editing'));
      await _tap(tester, find.text('Save'));

      expect(
        routines.routines.single.exercises.map(
          (exercise) => exercise.exerciseId,
        ),
        [customId],
      );
      expect(find.text('1 exercise'), findsOneWidget);
      expect(find.text(customName), findsOneWidget);
      await custom.save(
        'account-a',
        customExercise.copyWith(customName: 'Renamed intervals'),
        create: false,
      );
      await tester.pumpAndSettle();
      expect(find.text('Renamed intervals'), findsOneWidget);
    },
  );

  testWidgets(
    'keeps Done reachable after scrolling compact RTL cards and restores folding',
    (tester) async {
      mockDeviceOrientation('PortraitUp');
      tester.view.physicalSize = const Size(320, 580);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);

      final definitions = await _catalog.loadAll();
      final exercises = [
        for (final (index, definition)
            in definitions
                .where(
                  (definition) =>
                      definition.trackingType ==
                      ExerciseTrackingType.weightReps,
                )
                .take(14)
                .indexed)
          PlannedExercise(
            exerciseId: definition.exerciseId,
            sets: [PlannedSet(setId: 'set-$index', reps: index)],
          ),
      ];
      final routines = _Routines([
        Routine(
          routineId: 'ordered',
          name: 'روتين الترتيب',
          exercises: exercises,
        ),
      ]);
      await _openWorkout(tester, routines, language: 'ar');
      await _tap(
        tester,
        find
            .byWidgetPredicate(
              (widget) => widget is PopupMenuButton && widget.tooltip == null,
            )
            .first,
      );
      await _tap(tester, find.text('تعديل الروتين'));

      final firstCard = find.byKey(ValueKey(exercises.first.exerciseId));
      final thumbnail = find.descendant(
        of: firstCard,
        matching: find.byType(AppExerciseThumbnail),
      );
      final fold = find.descendant(
        of: firstCard,
        matching: find.byTooltip('طي التمرين'),
      );
      await tester.scrollUntilVisible(
        fold,
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      final menu = find.descendant(
        of: firstCard,
        matching: find.byWidgetPredicate(
          (widget) => widget is PopupMenuButton && widget.tooltip == null,
        ),
      );
      final foldBounds = tester.getRect(fold);
      final menuBounds = tester.getRect(menu);
      final thumbnailBounds = tester.getRect(thumbnail);
      final exerciseName = definitions
          .firstWhere(
            (definition) => definition.exerciseId == exercises.first.exerciseId,
          )
          .displayName('ar');
      final name = find.descendant(
        of: firstCard,
        matching: find.text(exerciseName),
      );
      final nameText = tester.widget<Text>(name);
      expect(nameText.maxLines, 2);
      expect(nameText.overflow, TextOverflow.ellipsis);
      expect(tester.getCenter(name).dy, closeTo(foldBounds.center.dy, 0.01));
      expect(thumbnailBounds.center.dy, closeTo(foldBounds.center.dy, 0.01));
      expect(foldBounds.left, menuBounds.left);
      expect(menuBounds.top, greaterThanOrEqualTo(foldBounds.bottom));
      final cardSets = find.descendant(
        of: firstCard,
        matching: find.text('إضافة جولة'),
      );
      expect(cardSets, findsOneWidget);
      await _tap(tester, fold);
      expect(cardSets, findsNothing);
      expect(menu.hitTestable(), findsOneWidget);
      final expand = find.descendant(
        of: firstCard,
        matching: find.byTooltip('توسيع التمرين'),
      );
      expect(expand, findsOneWidget);
      final thumbnailSize = tester.getSize(thumbnail);
      expect(thumbnailSize.aspectRatio, AppAspectRatios.cardThumbnail);
      final save = find.widgetWithText(FilledButton, 'حفظ');
      final savePosition = tester.getTopLeft(save);
      final appBar = find.byType(AppBar);
      expect(
        tester.widget<AppBar>(appBar).backgroundColor,
        Theme.of(tester.element(appBar)).colorScheme.surfaceContainerLow,
      );
      final addExercise = find.widgetWithText(FilledButton, 'إضافة تمرين');
      expect(addExercise.hitTestable(), findsNothing);
      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(addExercise, 300, scrollable: scrollable);
      await tester.pumpAndSettle();
      expect(addExercise.hitTestable(), findsOneWidget);
      expect(save.hitTestable(), findsOneWidget);
      expect(tester.getTopLeft(save), savePosition);

      tester.state<ScrollableState>(scrollable).position.jumpTo(0);
      await tester.pumpAndSettle();
      final enter = find.widgetWithText(OutlinedButton, 'ترتيب التمارين');
      await tester.scrollUntilVisible(enter, 120, scrollable: scrollable);
      await tester.pumpAndSettle();
      await _tap(tester, enter);
      expect(addExercise, findsNothing);
      final done = find.widgetWithText(FilledButton, 'تم');
      final visibleThumbnail = find
          .byType(AppExerciseThumbnail)
          .hitTestable()
          .first;
      expect(tester.getSize(visibleThumbnail), thumbnailSize);
      expect(done.hitTestable(), findsOneWidget);
      expect(find.text('إضافة جولة'), findsNothing);
      final donePosition = tester.getTopLeft(done);

      final list = find.byType(CustomScrollView);
      await tester.drag(list, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(done), donePosition);
      expect(done.hitTestable(), findsOneWidget);
      await _tap(tester, done);
      expect(routines.routines.single.exercises, exercises);

      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(0);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        expand,
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(expand.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'edits a planned set by wheel and exact numeric input, then saves',
    (tester) async {
      mockDeviceOrientation('PortraitUp');
      const benchId = 'builtin:barbell_bench_press';
      final routines = _Routines();
      await _openWorkout(tester, routines);
      await _tap(tester, find.text('Create routine'));
      await tester.enterText(find.byType(TextFormField), 'Planned bench');
      await _tap(tester, find.text('Add exercise'));
      await _searchForExercise(tester, 'Barbell Bench Press');
      await _tap(tester, find.byKey(const ValueKey(benchId)));
      await _tap(tester, find.text('Add (1)'));
      await _tap(tester, find.text('Add set'));
      expect(find.text('Weight and reps'), findsNothing);
      expect(find.text('Weight'), findsOneWidget);
      expect(find.text('Reps'), findsOneWidget);
      final weightField = find.byTooltip('Weight');
      final repsField = find.byTooltip('Reps');

      await _tap(tester, weightField.first);
      final editor = tester
          .element(find.byType(RoutineEditorPage))
          .read<RoutineEditorCubit>();
      List<PlannedSet> draftSets() {
        return (editor.state as RoutineEditing).draft.exercises.single.sets;
      }

      final wheel = tester.widget<AppWheelPicker>(find.byType(AppWheelPicker));
      final scroll = wheel.controller.animateToItem(
        5,
        duration: const Duration(milliseconds: 400),
        curve: Curves.linear,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(draftSets().first.weightKg, isNull);
      await tester.pumpAndSettle();
      await scroll;
      expect(draftSets().map((set) => set.weightKg), [2, 2]);
      expect(find.text('Apply'), findsNothing);
      expect(find.text('Clear value'), findsNothing);

      final wheelNumber = find.descendant(
        of: find.byType(AppWheelPicker),
        matching: find.widgetWithText(TextButton, '2'),
      );
      await _tap(tester, wheelNumber);
      final input = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      );
      final editable = tester.widget<EditableText>(
        find.descendant(of: input, matching: find.byType(EditableText)),
      );
      expect(editable.focusNode.hasFocus, isTrue);
      expect(editable.controller.text, '2');
      expect(
        editable.controller.selection,
        const TextSelection(baseOffset: 0, extentOffset: 1),
      );
      await tester.enterText(input, '-1');
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid nonnegative value.'), findsOneWidget);
      expect(draftSets().first.weightKg, 2);

      await tester.enterText(input, '١٢٫١٢٥');
      await tester.pumpAndSettle();
      expect(draftSets().map((set) => set.weightKg), [12.125, 12.125]);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      final exactNumber = find.descendant(
        of: find.byType(AppWheelPicker),
        matching: find.widgetWithText(TextButton, '12.125'),
      );
      await _tap(tester, exactNumber);
      expect(tester.widget<TextField>(input).controller!.text, '12.125');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await _tap(tester, repsField.first);
      tester
          .widget<AppWheelPicker>(find.byType(AppWheelPicker))
          .controller
          .jumpToItem(1);
      await tester.pumpAndSettle();
      expect(draftSets().map((set) => set.reps), [0, 0]);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await _tap(tester, repsField.last);
      tester
          .widget<AppWheelPicker>(find.byType(AppWheelPicker))
          .controller
          .jumpToItem(0);
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await _tap(tester, find.text('Add set'));
      final thirdSet = find.byKey(ValueKey(draftSets().last.setId));
      await tester.ensureVisible(thirdSet);
      await tester.pumpAndSettle();
      final removeSet = find.byTooltip('Remove set').hitTestable();
      await tester.drag(thirdSet, const Offset(150, 0));
      await tester.pumpAndSettle();
      expect(removeSet, findsNothing);
      await tester.drag(thirdSet, const Offset(-150, 0));
      await tester.pumpAndSettle();
      await _tap(tester, removeSet);
      expect(find.byType(AlertDialog), findsNothing);

      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(0);
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Save'));
      final sets = routines.routines.single.exercises.single.sets;
      expect(sets.map((set) => set.weightKg), [12.125, 12.125]);
      expect(sets.map((set) => set.reps), [0, null]);
      expect(sets.map((set) => set.setId).toSet(), hasLength(2));
      expect(find.text('2 planned sets'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('edits cardio distance and duration on a compact RTL screen', (
    tester,
  ) async {
    mockDeviceOrientation('PortraitUp');
    tester.view.physicalSize = const Size(320, 680);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);

    final routines = _Routines([
      const Routine(
        routineId: 'cardio',
        name: 'هدف الكارديو',
        exercises: [
          PlannedExercise(
            exerciseId: 'builtin:treadmill_run',
            sets: [PlannedSet(setId: 'cardio-set')],
          ),
        ],
      ),
    ]);
    await _openWorkout(tester, routines, language: 'ar');
    final card = find.byType(RoutineCard);
    final menu = find.byTooltip(
      MaterialLocalizations.of(tester.element(card)).showMenuTooltip,
    );
    await _tap(tester, menu);
    await _tap(tester, find.text('تعديل الروتين'));
    final editor = tester
        .element(find.byType(RoutineEditorPage))
        .read<RoutineEditorCubit>();
    PlannedSet draftSet() {
      return (editor.state as RoutineEditing)
          .draft
          .exercises
          .single
          .sets
          .single;
    }

    final duration = find.byTooltip('المدة');
    await tester.ensureVisible(duration);
    await tester.pumpAndSettle();
    await _tap(tester, duration);
    final sheet = find.byType(BottomSheet);
    final wheel = find.byType(AppWheelPicker);
    final durationWheels = find.descendant(of: sheet, matching: wheel);
    expect(sheet, findsOneWidget);
    expect(durationWheels, findsNWidgets(2));
    expect(
      find.descendant(of: sheet, matching: find.byType(TextField)),
      findsNothing,
    );

    final minutes = tester
        .widget<AppWheelPicker>(durationWheels.at(0))
        .controller;
    final seconds = tester
        .widget<AppWheelPicker>(durationWheels.at(1))
        .controller;
    minutes.jumpToItem(13);
    await tester.pumpAndSettle();
    expect(draftSet().durationSeconds, 720);
    seconds.jumpToItem(35);
    await tester.pumpAndSettle();
    expect(draftSet().durationSeconds, 754);
    minutes.jumpToItem(0);
    await tester.pumpAndSettle();
    expect(draftSet().durationSeconds, 34);
    seconds.jumpToItem(0);
    await tester.pumpAndSettle();
    expect(draftSet().durationSeconds, isNull);
    minutes.jumpToItem(13);
    seconds.jumpToItem(35);
    await tester.pumpAndSettle();
    expect(draftSet().durationSeconds, 754);
    expect(tester.takeException(), isNull);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await _tap(tester, duration);
    expect(
      tester
          .widget<AppWheelPicker>(durationWheels.at(0))
          .controller
          .selectedItem,
      13,
    );
    expect(
      tester
          .widget<AppWheelPicker>(durationWheels.at(1))
          .controller
          .selectedItem,
      35,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    final input = find.descendant(of: sheet, matching: find.byType(TextField));
    final distance = find.byTooltip('المسافة (كم)');
    await tester.ensureVisible(distance);
    await tester.pumpAndSettle();
    await _tap(tester, distance);
    tester.widget<AppWheelPicker>(wheel).controller.jumpToItem(2);
    await tester.pumpAndSettle();
    expect(draftSet().distanceMeters, 100);
    final selectedDistance = find.descendant(
      of: wheel,
      matching: find.byWidgetPredicate((widget) {
        return widget is TextButton &&
            widget.child is Text &&
            RegExp(r'^[٠0][٫.][١1]$')
                .hasMatch((widget.child as Text).data ?? '');
      }),
    );
    await _tap(tester, selectedDistance);
    for (final invalid in ['-1', 'NaN', '1e999', '1e308']) {
      await tester.enterText(input, invalid);
      await tester.pumpAndSettle();
      expect(draftSet().distanceMeters, 100);
    }
    await tester.enterText(input, '١٫٢٣٤٥٦٧٨٩');
    await tester.pumpAndSettle();
    expect(draftSet().distanceMeters, 1.23456789 * 1000);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    final setMenu = find.byTooltip('خيارات الجولة 1');
    for (var index = 0; index < 2; index++) {
      await tester.ensureVisible(setMenu);
      await tester.pumpAndSettle();
      await _tap(tester, setMenu);
      await _tap(tester, find.text('إضافة Drop'));
    }
    expect(draftSet().drops.map((drop) => drop.durationSeconds), [754, 754]);
    expect(find.textContaining(RegExp(r'^D[٢2]$')), findsOneWidget);

    expect(find.text('المدة'), findsOneWidget);
    expect(find.text('المسافة (كم)'), findsOneWidget);
    final firstDrop = find.ancestor(
      of: find.textContaining(RegExp(r'^D[١1]$')),
      matching: find.byType(RoutinePlannedSetRow),
    );
    await tester.ensureVisible(firstDrop);
    await tester.pumpAndSettle();
    final firstDropRemove = find.descendant(
      of: firstDrop,
      matching: find.byTooltip('حذف Drop'),
    );
    final originalSize = tester.getSize(firstDrop);
    final mainSet = find.byKey(const ValueKey('cardio-set'));
    expect(tester.getSize(mainSet).width, greaterThan(originalSize.width));
    expect(
      tester.getTopRight(firstDrop).dx,
      lessThan(tester.getTopRight(mainSet).dx),
    );
    expect(firstDropRemove.hitTestable(), findsNothing);
    await tester.drag(firstDrop, const Offset(145, 0));
    await tester.pumpAndSettle();
    expect(firstDropRemove.hitTestable(), findsOneWidget);
    expect(tester.getSize(firstDrop), originalSize);
    await tester.drag(firstDrop, const Offset(-145, 0));
    await tester.pumpAndSettle();
    expect(firstDropRemove.hitTestable(), findsNothing);
    await tester.drag(firstDrop, const Offset(145, 0));
    await tester.pumpAndSettle();
    await _tap(tester, firstDropRemove);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.textContaining(RegExp(r'^D[٢2]$')), findsNothing);
    expect(find.textContaining(RegExp(r'^D[١1]$')), findsOneWidget);
    final retainedDrop = draftSet().drops.single;

    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    await _tap(tester, find.text('حفظ'));
    expect(
      routines.routines.single.exercises.single.sets.single,
      PlannedSet(
        setId: 'cardio-set',
        durationSeconds: 754,
        distanceMeters: 1.23456789 * 1000,
        drops: [retainedDrop],
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'lays out long names and confirms or cancels delete across responsive constraints',
    (tester) async {
      mockDeviceOrientation('PortraitUp');
      tester.view.physicalSize = const Size(320, 610);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 28, bottom: 16);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.view.reset);
      const longName = 'تمارين الجزء العلوي من الجسم لليوم الأول من الأسبوع';
      final routines = _Routines([
        const Routine(
          routineId: 'first',
          name: longName,
          exercises: [
            PlannedExercise(exerciseId: 'builtin:barbell_bench_press'),
          ],
        ),
      ]);
      await _openWorkout(tester, routines, language: 'ar');
      final card = find.byType(RoutineCard);
      final menu = find.byTooltip(
        MaterialLocalizations.of(tester.element(card)).showMenuTooltip,
      );
      expect(tester.getSize(card).width, lessThan(320));
      expect(find.text(longName), findsOneWidget);
      expect(find.text('ضغط صدر — بار — مستوٍ'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await _tap(tester, menu);
      routines.failNextRead = true;
      await _tap(tester, find.text('تعديل الروتين'));
      expect(find.text('تعذّر تحميل هذا الروتين.'), findsOneWidget);
      await _tap(tester, find.text('إعادة المحاولة'));
      final field = find.byType(TextFormField);
      await tester.showKeyboard(field);
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        field,
        80,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        longName,
      );
      expect(tester.takeException(), isNull);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('حفظ'),
        -80,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'تمرين جديد');

      await _tap(tester, find.text('حفظ'));

      mockDeviceOrientation('LandscapeLeft');
      for (final width in [599.0, 600.0, 839.0, 840.0, 1024.0]) {
        tester.view.physicalSize = Size(width, 360);
        await tester.pumpAndSettle();
        final renamedRoutine = find.text('تمرين جديد');
        if (renamedRoutine.hitTestable().evaluate().isEmpty) {
          final list = find.descendant(
            of: find.byType(WorkoutStartPage),
            matching: find.byType(Scrollable),
          );
          await tester.scrollUntilVisible(renamedRoutine, 80, scrollable: list);
          await Scrollable.ensureVisible(
            tester.element(renamedRoutine),
            alignment: 0.5,
          );
          await tester.pumpAndSettle();
        }
        expect(renamedRoutine.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      await _tap(tester, menu);
      await _tap(tester, find.text('حذف الروتين'));
      final dialog = find.byType(AlertDialog);
      final strings = MaterialLocalizations.of(tester.element(dialog));
      await _tap(tester, find.text(strings.cancelButtonLabel));
      expect(find.text('تمرين جديد'), findsOneWidget);

      await _tap(tester, menu);
      await _tap(tester, find.text('حذف الروتين'));
      await _tap(tester, find.widgetWithText(TextButton, 'حذف الروتين'));
      expect(find.text('لا توجد روتينات بعد'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

final _catalog = AssetExerciseCatalogRepository();

Future<void> _searchForExercise(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(TextField), query);
  tester.testTextInput.hide();
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

Future<void> _openExerciseMenu(WidgetTester tester, String exerciseId) async {
  final tile = find.byKey(ValueKey(exerciseId));
  final menu = find.descendant(
    of: tile,
    matching: find.byWidgetPredicate(
      (widget) => widget is PopupMenuButton && widget.tooltip == null,
    ),
  );
  await tester.ensureVisible(menu);
  await _tap(tester, menu);
}

List<String> _exerciseTileOrder(WidgetTester tester) {
  final section = tester.widget<RoutineExercisesSection>(
    find.byType(RoutineExercisesSection),
  );
  return section.exercises.map((exercise) => exercise.exerciseId).toList();
}

Future<void> _openWorkout(
  WidgetTester tester,
  _Routines routines, {
  String language = 'en',
  TestCustomExerciseRepository? customExercises,
}) async {
  final auth = TestAuthGateway(userId: 'account-a');
  addTearDown(auth.close);
  addTearDown(routines.changes.close);
  tester.platformDispatcher.localesTestValue = [Locale(language)];
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final custom = customExercises ?? TestCustomExerciseRepository();
  await tester.pumpWidget(
    testApp(
      TestPreferences(completed: true),
      auth,
      routines: routines,
      customExercises: custom,
      exerciseCatalog: _catalog,
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(WorkoutStartPage), findsOneWidget);
  if (routines.routines.isNotEmpty) {
    final firstCard = find.byKey(ValueKey(routines.routines.first.routineId));
    final menu = find.descendant(
      of: firstCard,
      matching: find.byWidgetPredicate((widget) => widget is PopupMenuButton),
    );
    for (
      var attempt = 0;
      attempt < 10 && menu.hitTestable().evaluate().isEmpty;
      attempt++
    ) {
      await tester.drag(
        find.descendant(
          of: find.byType(WorkoutStartPage),
          matching: find.byType(CustomScrollView),
        ),
        const Offset(0, -80),
      );
      await tester.pumpAndSettle();
    }
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  expect(finder.hitTestable(), findsOneWidget);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

class _Routines implements RoutineRepository {
  _Routines([List<Routine> initial = const []]) : routines = [...initial];

  final List<Routine> routines;
  final changes = StreamController<List<Routine>>.broadcast();
  Future<void> Function()? beforeCreate;
  int createCalls = 0;
  bool failNextListRead = false;
  bool failNextRead = false;
  bool failNextRemove = false;

  @override
  Stream<List<Routine>> watchAll(String uid) async* {
    if (failNextListRead) {
      failNextListRead = false;
      throw StateError('Read failed');
    }
    yield List.of(routines);
    yield* changes.stream;
  }

  @override
  Stream<Routine?> watch({required String uid, required String routineId}) {
    return watchAll(uid).map((routines) {
      return routines
          .where((routine) => routine.routineId == routineId)
          .firstOrNull;
    });
  }

  @override
  Future<Routine?> get(String uid, String routineId) async {
    if (failNextRead) {
      failNextRead = false;
      throw StateError('Read failed');
    }
    return routines
        .where((routine) => routine.routineId == routineId)
        .firstOrNull;
  }

  @override
  Future<Set<String>> create({
    required String uid,
    required String name,
    List<PlannedExercise> exercises = const [],
  }) async {
    createCalls++;
    await beforeCreate?.call();
    routines.insert(
      0,
      Routine(
        routineId: 'created-$createCalls',
        name: name,
        exercises: exercises,
      ),
    );
    changes.add(List.of(routines));
    return const {};
  }

  @override
  Future<Set<String>> findDeletedExerciseIds({
    required String uid,
    required Set<String> exerciseIds,
  }) async => const {};

  @override
  Future<void> update({
    required String uid,
    required String routineId,
    required String name,
    required List<PlannedExercise> exercises,
  }) async {
    final index = routines.indexWhere(
      (routine) => routine.routineId == routineId,
    );
    routines[index] = routines[index].copyWith(
      name: name,
      exercises: exercises,
    );
    changes.add(List.of(routines));
  }

  @override
  Future<void> remove(String uid, String routineId) async {
    if (failNextRemove) {
      failNextRemove = false;
      throw StateError('Delete failed');
    }
    routines.removeWhere((routine) => routine.routineId == routineId);
    changes.add(List.of(routines));
  }
}
