import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:round_by_round/features/routines/domain/routine.dart';
import 'package:round_by_round/features/routines/domain/routine_repository.dart';
import 'package:round_by_round/features/routines/presentation/widgets/routine_card.dart';

import '../../support/mock_device_orientation.dart';
import '../../support/test_auth_gateway.dart';
import '../../support/test_preferences.dart';

void main() {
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
        const Routine(routineId: 'first', name: longName),
      ]);
      await _openWorkout(tester, routines, language: 'ar');
      final card = find.byType(RoutineCard);
      final menu = find.byTooltip(
        MaterialLocalizations.of(tester.element(card)).showMenuTooltip,
      );
      expect(tester.getSize(card).width, lessThan(320));
      expect(find.text(longName), findsOneWidget);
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

Future<void> _openWorkout(
  WidgetTester tester,
  _Routines routines, {
  String language = 'en',
}) async {
  final auth = TestAuthGateway(userId: 'account-a');
  addTearDown(auth.close);
  addTearDown(routines.changes.close);
  tester.platformDispatcher.localesTestValue = [Locale(language)];
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    testApp(TestPreferences(completed: true), auth, routines: routines),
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
  Future<void> create(String uid, String name) async {
    createCalls++;
    await beforeCreate?.call();
    routines.insert(0, Routine(routineId: 'created-$createCalls', name: name));
    changes.add(List.of(routines));
  }

  @override
  Future<void> rename(String uid, String routineId, String name) async {
    final index = routines.indexWhere(
      (routine) => routine.routineId == routineId,
    );
    routines[index] = routines[index].copyWith(name: name);
    changes.add(List.of(routines));
  }

  @override
  Future<void> remove(String uid, String routineId) async {
    routines.removeWhere((routine) => routine.routineId == routineId);
    changes.add(List.of(routines));
  }
}
