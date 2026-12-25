import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';
import 'package:round_by_round/app/theme/app_theme.dart';
import 'package:round_by_round/app/app.dart';
import 'package:round_by_round/features/exercises/domain/exercise_definition.dart';
import 'package:round_by_round/features/exercises/set_field_formatting.dart';
import 'package:round_by_round/features/workouts/domain/workout_drop.dart';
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
    final removedDrops = <String>[];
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
              drops: [WorkoutDrop(id: 'drop')],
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
          var currentExercise = exercise;
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(language),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: language == 'ar' ? darkTheme : lightTheme,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(size.width == 840 ? 1 : 3.2),
                ),
                child: child!,
              ),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: StatefulBuilder(
                      key: ValueKey((language, trackingType, size)),
                      builder: (context, setState) => WorkoutSetsSection(
                        exercise: currentExercise,
                        canEdit: true,
                        onAddSet: () => added++,
                        onRemoveSet: removed.add,
                        onEditValue: ({required set, required field}) {},
                        onToggleCompletion: (_) {},
                        onAddDrop: (setId) => setState(() {
                          currentExercise = currentExercise.addDrop(
                            setId: setId,
                          );
                        }),
                        onEditDropValue: ({
                          required setId,
                          required drop,
                          required field,
                        }) {},
                        onToggleDropCompletion: ({
                          required setId,
                          required dropId,
                        }) {},
                        onRemoveDrop: ({required setId, required dropId}) {
                          removedDrops.add(dropId);
                          setState(() {
                            currentExercise = currentExercise.removeDrop(
                              setId: setId,
                              dropId: dropId,
                            );
                          });
                        },
                      ),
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
          expect(find.text('—'), findsNWidgets(3));
          expect(
            find.byTooltip(strings.activeWorkoutCompleteSet),
            findsNWidgets(3),
          );
          expect(tester.takeException(), isNull);
          final add = find.text(strings.routineAddSet);
          await tester.ensureVisible(add);
          expect(add.hitTestable(), findsOneWidget);
          if (size.width == 840 &&
              trackingType == ExerciseTrackingType.weightReps) {
            await tester.tap(add);
            await tester.pumpAndSettle();
            final menu = find.byTooltip(strings.routineSetActions(1));
            await tester.ensureVisible(menu);
            await tester.tap(menu);
            await tester.pumpAndSettle();
            await tester.tap(find.text(strings.routineAddDrop));
            await tester.pumpAndSettle();
            final drops = currentExercise.sets.first.drops;
            expect(drops, hasLength(2));
            final dropRow = find.byKey(const ValueKey('drop'));
            final nextDropRow = find.byKey(ValueKey(drops.last.id));
            final numbers = NumberFormat.decimalPattern(language);
            final secondBadge = find.text('D${numbers.format(2)}');
            expect(
              find.descendant(of: nextDropRow, matching: secondBadge),
              findsOneWidget,
            );
            final dropBounds = tester.getRect(dropRow);
            final setBounds = tester.getRect(find.byKey(const ValueKey('set')));
            if (language == 'ar') {
              expect(dropBounds.right, lessThan(setBounds.right));
              expect(dropBounds.left, setBounds.left);
            } else {
              expect(dropBounds.left, greaterThan(setBounds.left));
              expect(dropBounds.right, setBounds.right);
            }
            await tester.ensureVisible(dropRow);
            await tester.tap(
              find.descendant(
                of: dropRow,
                matching: find.byTooltip(strings.activeWorkoutCompleteSet),
              ),
            );
            await tester.pumpAndSettle();
            final warning = find.text(strings.activeWorkoutInvalidSet);
            expect(
              find.descendant(of: dropRow, matching: warning),
              findsOneWidget,
            );
            final originalDropSize = tester.getSize(dropRow);
            await tester.drag(
              dropRow,
              Offset(language == 'ar' ? 200 : -200, 0),
            );
            await tester.pumpAndSettle();
            expect(tester.getSize(dropRow), originalDropSize);
            await tester.tap(
              find.descendant(
                of: dropRow,
                matching: find.byTooltip(strings.routineRemoveDrop),
              ),
            );
            await tester.pumpAndSettle();
            expect(dropRow, findsNothing);
            expect(warning, findsNothing);
            expect(nextDropRow, findsOneWidget);
            expect(
              find.descendant(
                of: nextDropRow,
                matching: find.text('D${numbers.format(1)}'),
              ),
              findsOneWidget,
            );

            final row = find.byKey(const ValueKey('set'));
            await tester.ensureVisible(row);
            final completion = find
                .descendant(
                  of: row,
                  matching: find.byTooltip(strings.activeWorkoutCompleteSet),
                )
                .first;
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
    expect(removedDrops, ['drop', 'drop']);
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
                  onAddDrop: (_) {},
                  onEditDropValue: ({
                    required setId,
                    required drop,
                    required field,
                  }) {},
                  onToggleDropCompletion: ({
                    required setId,
                    required dropId,
                  }) {},
                  onRemoveDrop: ({required setId, required dropId}) {},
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
