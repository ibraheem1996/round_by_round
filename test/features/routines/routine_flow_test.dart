import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:round_by_round/features/exercises/data/asset_exercise_catalog_repository.dart';
import 'package:round_by_round/features/exercises/domain/exercise_definition.dart';
import 'package:round_by_round/features/exercises/presentation/catalog/exercise_catalog_cubit.dart';
import 'package:round_by_round/features/exercises/presentation/catalog/exercise_catalog_page.dart';
import 'package:round_by_round/features/exercises/presentation/catalog/widgets/exercise_catalog_card.dart';
import 'package:round_by_round/features/routines/domain/routine.dart';
import 'package:round_by_round/features/routines/domain/routine_repository.dart';
import 'package:round_by_round/features/routines/presentation/cubit/routine_editor_cubit.dart';
import 'package:round_by_round/features/routines/presentation/routine_editor_page.dart';
import 'package:round_by_round/features/routines/presentation/widgets/routine_card.dart';
import 'package:round_by_round/features/routines/presentation/widgets/routine_exercises_section.dart';

import '../../support/mock_device_orientation.dart';
import '../../support/test_auth_gateway.dart';
import '../../support/test_custom_exercise_repository.dart';
import '../../support/test_preferences.dart';

void main() {
  setUpAll(_catalog.loadAll);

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

      final home = find.text('Round by Round');
      final router = GoRouter.of(tester.element(home));
      router.go('/library/pick');
      await tester.pumpAndSettle();
      expect(find.text('Choose an exercise'), findsOneWidget);
      expect(find.text('210 exercises'), findsOneWidget);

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
      expect(router.canPop(), isFalse);
      expect(
        find.byType(ExerciseCatalogPage, skipOffstage: false),
        findsNothing,
      );
      expect(previousEditor.isClosed, isTrue);
      expect(previousPicker.isClosed, isTrue);

      router.go('/training/routines/new');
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
        activity: ExerciseActivity.cardio,
        trackingType: ExerciseTrackingType.durationDistance,
        group: ExerciseGroup.cardio,
        sortOrder: 0,
      );
      final customExercises = TestCustomExerciseRepository();
      final routines = _Routines([
        const Routine(
          routineId: routineId,
          name: 'Existing routine',
          exerciseIds: [exerciseId],
        ),
      ]);
      await _openWorkout(tester, routines, customExercises: customExercises);

      final routineCard = find.byKey(const ValueKey(routineId));
      final menu = find.descendant(
        of: routineCard,
        matching: find.byWidgetPredicate((widget) => widget is PopupMenuButton),
      );
      await _tap(tester, menu);
      await _tap(tester, find.text('Edit routine'));
      await tester.enterText(find.byType(TextFormField), 'Work in progress');
      expect(find.text('Exercise unavailable'), findsOneWidget);
      expect(_exerciseTileOrder(tester), [exerciseId]);

      await customExercises.save('account-b', definition, create: true);
      await tester.pumpAndSettle();
      expect(find.text('Exercise unavailable'), findsOneWidget);

      await customExercises.save('account-a', definition, create: true);
      await tester.pumpAndSettle();
      final exerciseTile = tester.widget<RoutineExerciseTile>(
        find.byKey(const ValueKey(exerciseId)),
      );
      expect(exerciseTile.definition, definition);
      expect(find.text('Intervals arrived'), findsOneWidget);
      expect(find.text('Work in progress'), findsOneWidget);
      expect(_exerciseTileOrder(tester), [exerciseId]);

      await _tap(tester, find.text('Save'));
      expect(routines.routines.single.exerciseIds, [exerciseId]);
      expect(find.text('Intervals arrived'), findsOneWidget);
    },
  );

  testWidgets(
    'picks one exercise at a time, preserves drafts, and saves the edited order',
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
      await _tap(tester, find.text('Add exercise'));
      expect(find.text('Choose an exercise'), findsOneWidget);
      await _searchForExercise(tester, 'Barbell Bench Press');
      await _tap(tester, find.byKey(const ValueKey(benchId)));
      expect(find.text('Mixed routine'), findsOneWidget);

      await _tap(tester, find.text('Add exercise'));
      await _searchForExercise(tester, 'Barbell Bench Press');
      final alreadyAddedCard = find.descendant(
        of: find.byKey(const ValueKey(benchId)),
        matching: find.byType(ExerciseCatalogCard),
      );
      expect(
        tester.widget<ExerciseCatalogCard>(alreadyAddedCard).onTap,
        isNull,
      );
      expect(find.text('Added'), findsOneWidget);
      await tester.tap(alreadyAddedCard);
      await tester.pumpAndSettle();
      expect(find.text('Choose an exercise'), findsOneWidget);

      await _searchForExercise(tester, customName);
      await _tap(tester, find.byKey(const ValueKey(customId)));
      expect(find.text(customName), findsOneWidget);
      await _tap(tester, find.text('Add exercise'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(RoutineExerciseTile), findsNWidgets(2));

      await _openExerciseMenu(tester, benchId);
      await _tap(tester, find.text('Replace exercise'));
      await _searchForExercise(tester, customName);
      expect(find.text('Added'), findsOneWidget);
      await _searchForExercise(tester, 'treadmill');
      await _tap(tester, find.byKey(const ValueKey(treadmillId)));
      expect(_exerciseTileOrder(tester), [treadmillId, customId]);

      final dragHandle = find.descendant(
        of: find.byKey(const ValueKey(treadmillId)),
        matching: find.byIcon(Icons.drag_handle),
      );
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

      await _openExerciseMenu(tester, treadmillId);
      await _tap(tester, find.text('Move up'));
      expect(_exerciseTileOrder(tester), [treadmillId, customId]);

      await _openExerciseMenu(tester, treadmillId);
      await _tap(tester, find.text('Remove exercise'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await _tap(tester, find.text('Keep editing'));
      await _tap(tester, find.text('Save'));

      expect(routines.routines.single.exerciseIds, [customId]);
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
          exerciseIds: ['builtin:barbell_bench_press'],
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
      await tester.ensureVisible(find.text('حفظ'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'تمرين جديد');

      await _tap(tester, find.text('حفظ'));

      mockDeviceOrientation('LandscapeLeft');
      for (final width in [599.0, 600.0, 839.0, 840.0, 1024.0]) {
        tester.view.physicalSize = Size(width, 360);
        await tester.pumpAndSettle();
        expect(find.text('تمرين جديد').hitTestable(), findsOneWidget);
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
    matching: find.byWidgetPredicate((widget) => widget is PopupMenuButton),
  );
  await _tap(tester, menu);
}

List<String> _exerciseTileOrder(WidgetTester tester) {
  final section = tester.widget<RoutineExercisesSection>(
    find.byType(RoutineExercisesSection),
  );
  return section.exerciseIds;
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
  await _tap(tester, find.text(language == 'ar' ? 'تمرين' : 'Workout'));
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
  Future<void> create({
    required String uid,
    required String name,
    List<String> exerciseIds = const [],
  }) async {
    createCalls++;
    await beforeCreate?.call();
    routines.insert(
      0,
      Routine(
        routineId: 'created-$createCalls',
        name: name,
        exerciseIds: exerciseIds,
      ),
    );
    changes.add(List.of(routines));
  }

  @override
  Future<void> update({
    required String uid,
    required String routineId,
    required String name,
    required List<String> exerciseIds,
  }) async {
    final index = routines.indexWhere(
      (routine) => routine.routineId == routineId,
    );
    routines[index] = routines[index].copyWith(
      name: name,
      exerciseIds: exerciseIds,
    );
    changes.add(List.of(routines));
  }

  @override
  Future<void> remove(String uid, String routineId) async {
    routines.removeWhere((routine) => routine.routineId == routineId);
    changes.add(List.of(routines));
  }
}
