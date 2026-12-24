import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:round_by_round/app/theme/app_theme.dart';
import 'package:round_by_round/app/app.dart';
import 'package:round_by_round/features/exercises/domain/exercise_definition.dart';
import 'package:round_by_round/features/exercises/set_field_formatting.dart';
import 'package:round_by_round/features/workouts/domain/workout_session_exercise.dart';
import 'package:round_by_round/features/workouts/domain/workout_set.dart';
import 'package:round_by_round/features/workouts/presentation/widgets/workout_exercise_card.dart';
import 'package:round_by_round/features/workouts/presentation/widgets/workout_set_value_field.dart';
import 'package:round_by_round/features/workouts/presentation/widgets/workout_sets_section.dart';
import 'package:round_by_round/shared/widgets/app_exercise_thumbnail.dart';
import 'package:round_by_round/l10n/app_localizations.dart';

void main() {
  testWidgets('renders each tracking type, previous and completion controls', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var added = 0;
    final removed = <String>[];
    for (final language in ['en', 'ar']) {
      for (final trackingType in ExerciseTrackingType.values) {
        final exercise = WorkoutSessionExercise(
          id: 'exercise',
          exerciseId: 'definition',
          nameAr: 'تمرين',
          nameEn: 'Exercise',
          trackingType: trackingType,
          exerciseGroup: ExerciseGroup.legs,
          sets: [
            const WorkoutSet(
              id: 'set',
              weightKg: 0,
              reps: 0,
              durationSeconds: 0,
              distanceMeters: 0,
            ),
            const WorkoutSet(
              id: 'long',
              weightKg: 12345678.625,
              reps: 12345678,
              durationSeconds: 999999,
              distanceMeters: 123456789.123,
            ),
          ],
        );
        for (final size in [
          const Size(320, 680),
          const Size(600, 350),
          const Size(840, 400),
        ]) {
          tester.view.physicalSize = size;
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(language),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: language == 'ar' ? darkTheme : lightTheme,
              builder: (context, child) => MediaQuery.withClampedTextScaling(
                maxScaleFactor: 2.3,
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(size.width == 840 ? 1 : 2.3),
                  ),
                  child: child!,
                ),
              ),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: WorkoutSetsSection(
                      key: ValueKey((language, trackingType, size)),
                      exercise: exercise,
                      canEdit: true,
                      onAddSet: () => added++,
                      onRemoveSet: removed.add,
                      onEditValue: ({required set, required field}) {},
                      onToggleCompletion: (_) {},
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final context = tester.element(find.byType(WorkoutSetsSection));
          final strings = AppLocalizations.of(context)!;
          for (final field in trackingType.setFields) {
            final label = setFieldLabel(
              strings: strings,
              trackingType: trackingType,
              field: field,
            );
            expect(find.text(label), findsWidgets);
            final zero = formatSetValue(
              field: field,
              trackingType: trackingType,
              value: 0,
              locale: language,
            );
            expect(find.text(zero), findsWidgets);
          }
          expect(find.text(strings.activeWorkoutPrevious), findsWidgets);
          expect(find.text('—'), findsNWidgets(2));
          expect(
            find.byTooltip(strings.activeWorkoutCompleteSet),
            findsNWidgets(2),
          );
          expect(tester.takeException(), isNull);
          final add = find.text(strings.routineAddSet);
          await tester.ensureVisible(add);
          expect(add.hitTestable(), findsOneWidget);
          if (size.width == 840 &&
              trackingType == ExerciseTrackingType.weightReps) {
            await tester.tap(add);
            await tester.pumpAndSettle();
            final row = find.byKey(const ValueKey('set'));
            await tester.ensureVisible(row);
            final completion = find.descendant(
              of: row,
              matching: find.byTooltip(strings.activeWorkoutCompleteSet),
            );
            await tester.tap(completion);
            await tester.pumpAndSettle();
            expect(find.text(strings.activeWorkoutInvalidSet), findsOneWidget);
            final originalSize = tester.getSize(row);
            await tester.drag(row, Offset(language == 'ar' ? 200 : -200, 0));
            await tester.pumpAndSettle();
            expect(tester.getSize(row), originalSize);
            final remove = find.descendant(
              of: row,
              matching: find.byTooltip(strings.routineRemoveSet),
            );
            await tester.tap(remove);
            await tester.pumpAndSettle();
          }
        }
      }
    }
    expect(added, 2);
    expect(removed, ['set', 'set']);
  });

  testWidgets(
    'stacks the exercise header and fields under width or text pressure',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      const exercise = WorkoutSessionExercise(
        id: 'exercise',
        exerciseId: 'definition',
        nameAr: 'القرفصاء بالبار',
        nameEn: 'Barbell squat',
        trackingType: ExerciseTrackingType.weightReps,
        exerciseGroup: ExerciseGroup.legs,
        sets: [
          WorkoutSet(id: 'set', weightKg: 25, reps: 12, isCompleted: true),
        ],
      );

      for (final (width, scale, isStacked) in [
        (390.0, 1.0, false),
        (320.0, 1.0, true),
        (390.0, 2.3, true),
        (320.0, 2.3, true),
      ]) {
        tester.view.physicalSize = Size(width, 740);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: lightTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: WorkoutExerciseCard(
                  exercise: exercise,
                  isCollapsed: false,
                  canEdit: true,
                  onToggle: () {},
                  onReplace: () {},
                  onRemove: () {},
                  onReorder: null,
                  onEditNote: () {},
                  onRemoveNote: () {},
                  onAddSet: () {},
                  onRemoveSet: (_) {},
                  onEditValue: ({required set, required field}) {},
                  onToggleCompletion: (_) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final name = tester.getRect(find.text(exercise.nameEn));
        final thumbnail = tester.getRect(find.byType(AppExerciseThumbnail));
        final toggle = tester.getCenter(find.byTooltip('Collapse exercise'));
        final fields = find.byType(WorkoutSetValueField);
        final firstField = tester.getRect(fields.first);
        final secondField = tester.getRect(fields.last);
        expect(toggle.dy, closeTo(thumbnail.center.dy, 1));
        if (isStacked) {
          expect(name.bottom, lessThan(thumbnail.top));
          expect(secondField.top, greaterThan(firstField.bottom));
          expect(firstField.width, greaterThan(240));
        } else {
          expect(name.center.dy, closeTo(thumbnail.center.dy, 1));
          expect(firstField.center.dy, closeTo(secondField.center.dy, 1));
        }
        expect(find.byIcon(Icons.check_circle), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );
}
