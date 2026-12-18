import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:round_by_round/features/exercises/data/asset_exercise_catalog_repository.dart';
import 'package:round_by_round/features/exercises/domain/exercise_catalog_repository.dart';
import 'package:round_by_round/features/exercises/domain/exercise_definition.dart';
import 'package:round_by_round/features/exercises/presentation/catalog/exercise_catalog_cubit.dart';
import 'package:round_by_round/features/exercises/presentation/catalog/exercise_catalog_page.dart';
import 'package:round_by_round/features/exercises/presentation/details/exercise_detail_placeholder_page.dart';

import 'package:round_by_round/shared/design_system/app_icon_sizes.dart';
import 'package:round_by_round/shared/design_system/app_text_scale_limits.dart';
import 'package:round_by_round/shared/widgets/app_toolbar_title.dart';

import '../../support/mock_device_orientation.dart';
import '../../support/test_auth_gateway.dart';
import '../../support/test_custom_exercise_repository.dart';
import '../../support/test_preferences.dart';

void main() {
  final repository = AssetExerciseCatalogRepository();
  setUpAll(repository.loadAll);
  setUp(() => mockDeviceOrientation('PortraitUp'));

  testWidgets(
    'opens the packaged catalog and restores filtered results after details',
    (tester) async {
      final auth = TestAuthGateway(userId: 'owner');
      addTearDown(auth.close);
      tester.platformDispatcher.localesTestValue = const [Locale('en')];
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(
        testApp(
          TestPreferences(completed: true),
          auth,
          createExerciseCatalog: (uid) => ExerciseCatalogCubit(
            repository,
            TestCustomExerciseRepository(),
            uid,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();
      expect(find.text('210 exercises'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Muscles'));
      await tester.pumpAndSettle();
      final cardio = find.widgetWithText(CheckboxListTile, 'Cardio');
      await tester.scrollUntilVisible(
        cardio,
        150,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(cardio);
      await tester.pumpAndSettle();
      await tester.tap(cardio);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(find.text('14 exercises'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'treadmill');
      tester.testTextInput.hide();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(find.text('1 exercise'), findsOneWidget);
      final treadmill = find.byWidgetPredicate(
        (widget) =>
            widget is Text && (widget.data?.contains('Treadmill') ?? false),
      );
      await tester.ensureVisible(treadmill.first);
      await tester.tap(treadmill.first);
      await tester.pumpAndSettle();
      final details = tester.widget<ExerciseDetailPlaceholderPage>(
        find.byType(ExerciseDetailPlaceholderPage),
      );
      expect(details.exerciseId, 'builtin:treadmill_run');
      GoRouter.of(tester.element(find.byType(ExerciseDetailPlaceholderPage)))
          .pop();
      await tester.pumpAndSettle();
      expect(find.text('1 exercise'), findsOneWidget);
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      expect(find.text('14 exercises'), findsOneWidget);
    },
  );

  testWidgets('renders catalog in Arabic with large text on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 610);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.localesTestValue = const [Locale('ar')];
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final auth = TestAuthGateway(userId: 'owner');
    addTearDown(auth.close);
    final cubit = ExerciseCatalogCubit(
      repository,
      TestCustomExerciseRepository(),
      'user',
    );
    await tester.pumpWidget(
      testApp(
        TestPreferences(completed: true),
        auth,
        createExerciseCatalog: (_) => cubit,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('المكتبة'));
    await tester.pumpAndSettle();
    expect(find.byType(ExerciseCatalogPage), findsOneWidget);
    double scaleFor(Finder finder) =>
        MediaQuery.textScalerOf(tester.element(finder)).scale(10) / 10;

    expect(scaleFor(find.byType(TextField)), AppTextScaleLimits.textField);
    final create = find.widgetWithText(FilledButton, 'إنشاء');
    expect(create.hitTestable(), findsOneWidget);
    expect(scaleFor(create), AppTextScaleLimits.toolbar);
    final title = find.descendant(
      of: find.byType(AppToolbarTitle),
      matching: find.byType(Text),
    );
    expect(scaleFor(title), lessThanOrEqualTo(AppTextScaleLimits.toolbar));
    final back = find.byType(BackButton);
    final backIcon = find.descendant(of: back, matching: find.byType(Icon));
    final appBarMaterial = find
        .descendant(of: find.byType(AppBar), matching: find.byType(Material))
        .first;
    final colors = Theme.of(tester.element(back)).colorScheme;
    expect(
      tester.widget<Material>(appBarMaterial).color,
      colors.surfaceContainerLow,
    );
    expect(
      IconTheme.of(tester.element(backIcon)).color,
      colors.onSurfaceVariant,
    );

    expect(
      tester.getSize(backIcon).width,
      AppIconSizes.toolbarControl(tester.element(back)),
    );
    final filters = find.descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(FilledButton),
    );
    expect(scaleFor(filters.first), AppTextScaleLimits.compactButton);
    expect(scaleFor(filters.last), AppTextScaleLimits.compactButton);
    expect(scaleFor(find.text('كل التمارين')), 3);
    cubit.toggleEquipment(Equipment.resistanceBand);
    await tester.pumpAndSettle();
    final chipLabel = find.text('أشرطة مقاومة وحبال تعليق').last;
    expect(scaleFor(chipLabel), AppTextScaleLimits.compactButton);
    final localizations = MaterialLocalizations.of(tester.element(chipLabel));
    final delete = find.byTooltip(localizations.deleteButtonTooltip);
    for (var i = 0; i < 5 && delete.hitTestable().evaluate().isEmpty; i++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -180));
      await tester.pumpAndSettle();
    }
    await tester.tap(delete.hitTestable());
    await tester.pumpAndSettle();
    expect(cubit.state.equipment, isEmpty);
    expect(tester.takeException(), isNull);
    for (var i = 0; i < 5 && find.byType(Card).evaluate().isEmpty; i++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
      await tester.pumpAndSettle();
    }
    await tester.pumpAndSettle();
    expect(scaleFor(find.byType(Card).first), AppTextScaleLimits.contentCard);
    final scrollPosition = tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(CustomScrollView),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    expect(scrollPosition.pixels, greaterThan(0));
    expect(
      tester.widget<Material>(appBarMaterial).color,
      colors.surfaceContainerLow,
    );

    expect(tester.takeException(), isNull);

    await tester.tap(create);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'اسم التمرين'), findsOneWidget);
    expect(
      tester.widget<Material>(appBarMaterial).color,
      colors.surfaceContainerLow,
    );
    tester.view.physicalSize = const Size(610, 320);
    await tester.pumpAndSettle();
    final save = find.widgetWithText(FilledButton, 'حفظ');
    await tester.scrollUntilVisible(
      save,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    expect(save.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'retries a failed catalog and keeps results when images are missing',
    (tester) async {
      final auth = TestAuthGateway(userId: 'owner');
      addTearDown(auth.close);
      tester.platformDispatcher.localesTestValue = const [Locale('en')];
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final failing = _RetryCatalog([
        for (final exercise in await repository.loadAll())
          exercise.copyWith(imageRef: 'assets/exercise_library/missing.webp'),
      ]);
      await tester.pumpWidget(
        testApp(
          TestPreferences(completed: true),
          auth,
          createExerciseCatalog: (uid) => ExerciseCatalogCubit(
            failing,
            TestCustomExerciseRepository(),
            uid,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();
      expect(find.text('Could not load exercises'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('210 exercises'), findsOneWidget);
      expect(find.byIcon(Icons.image_outlined), findsWidgets);
      await tester.enterText(find.byType(TextField), 'zzzzzz');
      await tester.pumpAndSettle();
      expect(find.text('No matching exercises'), findsOneWidget);
    },
  );

  testWidgets(
    'creates, edits and deletes a custom exercise without losing a failed draft',
    (tester) async {
      final auth = TestAuthGateway(userId: 'owner');
      final custom = TestCustomExerciseRepository()..failSave = true;
      addTearDown(auth.close);
      tester.platformDispatcher.localesTestValue = const [Locale('en')];
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(
        testApp(
          TestPreferences(completed: true),
          auth,
          customExercises: custom,
          createExerciseCatalog: (uid) =>
              ExerciseCatalogCubit(repository, custom, uid),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Create'));
      await tester.pumpAndSettle();
      final name = find.widgetWithText(TextFormField, 'Exercise name');
      final note = find.widgetWithText(TextFormField, 'Personal note');
      await tester.enterText(name, 'Morning walk');
      await tester.tap(find.widgetWithText(ListTile, 'Exercise group'));
      await tester.pumpAndSettle();
      final cardio = find.widgetWithText(ListTile, 'Cardio');
      await tester.scrollUntilVisible(
        cardio,
        160,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(cardio);
      await tester.pumpAndSettle();
      await tester.tap(cardio);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Tracking type'));
      await tester.pumpAndSettle();
      expect(find.text('Weight and reps'), findsNothing);
      await tester.tap(find.text('Duration and distance'));
      await tester.pumpAndSettle();
      await tester.enterText(note, 'A private note');
      final save = find.widgetWithText(FilledButton, 'Save');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(
        find.text('Could not save the change on this device.'),
        findsOneWidget,
      );
      expect(find.text('Morning walk'), findsOneWidget);
      expect(find.text('A private note'), findsOneWidget);

      custom.failSave = false;
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('211 exercises'), findsOneWidget);
      expect(find.text('Custom'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Morning walk');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(Card, 'Morning walk'));
      await tester.pumpAndSettle();
      expect(find.text('A private note'), findsOneWidget);

      await tester.tap(find.text('Edit exercise'));
      await tester.pumpAndSettle();
      final trackingTile = tester.widget<ListTile>(
        find.widgetWithText(ListTile, 'Tracking type'),
      );
      expect(trackingTile.onTap, isNull);
      final groupTile = tester.widget<ListTile>(
        find.widgetWithText(ListTile, 'Exercise group'),
      );
      expect(groupTile.onTap, isNull);
      await tester.ensureVisible(note);
      await tester.enterText(note, '');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('A private note'), findsNothing);

      await tester.tap(find.text('Delete exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Morning walk'), findsOneWidget);
      await tester.tap(find.text('Delete exercise'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextButton, 'Delete exercise'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No matching exercises'), findsOneWidget);
      expect(find.text('Morning walk'), findsOneWidget);
    },
  );
}

class _RetryCatalog implements ExerciseCatalogRepository {
  _RetryCatalog(this.definitions);

  final List<ExerciseDefinition> definitions;
  var _attempts = 0;

  @override
  Future<List<ExerciseDefinition>> loadAll() async {
    if (_attempts++ == 0) throw const FormatException('Bad catalog');
    return definitions;
  }
}
