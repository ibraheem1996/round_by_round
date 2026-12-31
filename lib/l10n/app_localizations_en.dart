// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Round by Round';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get backToStart => 'Back to start';

  @override
  String get onboardingLogTitle => 'Log every set.';

  @override
  String get onboardingLogEmphasis => 'Build your progress.';

  @override
  String get onboardingLogDescription =>
      'Track weights and reps easily and stay focused on your workout.';

  @override
  String get onboardingPreviousTitle => 'Every workout starts';

  @override
  String get onboardingPreviousEmphasis => 'with your last lift.';

  @override
  String get onboardingPreviousDescription =>
      'See your previous weight and reps before each set, so you know where to pick up.';

  @override
  String get onboardingRoutinesTitle => 'Ready-made routines,';

  @override
  String get onboardingRoutinesEmphasis => 'a faster start.';

  @override
  String get onboardingRoutinesDescription =>
      'Pick a routine and start your workout with a plan.';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get onboardingSaveFailed =>
      'Couldn’t save your onboarding progress. Try again.';

  @override
  String get authWelcome => 'Welcome to your training companion';

  @override
  String get authDescription =>
      'Sign in to keep your workout history with your account.';

  @override
  String get authContinueApple => 'Continue with Apple';

  @override
  String get authContinueGoogle => 'Continue with Google';

  @override
  String get authInternetRequired =>
      'Connect to the internet to sign in for the first time.';

  @override
  String get authRestoring => 'Checking your session…';

  @override
  String get authStartupFailed => 'Couldn’t check your session. Try again.';

  @override
  String get authRetry => 'Try again';

  @override
  String get authSigningIn => 'Signing in…';

  @override
  String get authOffline => 'Check your internet connection and try again.';

  @override
  String get authProviderUnavailable =>
      'This sign-in option is unavailable. Try again later.';

  @override
  String get authAccountConflict =>
      'Sign in with the provider you originally used for this account.';

  @override
  String get authSignInFailed => 'Couldn’t sign in. Try again.';

  @override
  String get accountChecking => 'Checking your account…';

  @override
  String get accountCheckFailed => 'Couldn’t check your account. Try again.';

  @override
  String get accountWeightTitle => 'Enter your current weight';

  @override
  String get accountWeightUnit => 'kg';

  @override
  String accountWeightReading(String weight) {
    return '$weight kilograms';
  }

  @override
  String get accountWeightContinue => 'Let’s start';

  @override
  String get accountWeightSaveFailed => 'Couldn’t save your weight. Try again.';

  @override
  String get exerciseLibrary => 'Library';

  @override
  String get allExercises => 'All exercises';

  @override
  String get searchExercises => 'Search exercises';

  @override
  String get clearExerciseSearch => 'Clear search';

  @override
  String get exerciseMuscles => 'Muscles';

  @override
  String get exerciseEquipment => 'Equipment';

  @override
  String get exerciseRetry => 'Retry';

  @override
  String get exerciseLoadFailed => 'Could not load exercises';

  @override
  String get noMatchingExercises => 'No matching exercises';

  @override
  String get exerciseDetailsComing => 'Exercise details are coming soon';

  @override
  String exerciseMusclesCount(int count) {
    return 'Muscles ($count)';
  }

  @override
  String exerciseEquipmentCount(int count) {
    return 'Equipment ($count)';
  }

  @override
  String exerciseResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String get muscleChest => 'Chest';

  @override
  String get muscleBack => 'Back';

  @override
  String get muscleShoulders => 'Shoulders';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleOther => 'Other';

  @override
  String get muscleCardio => 'Cardio';

  @override
  String get equipmentMachines => 'Machines';

  @override
  String get equipmentNoEquipment => 'No equipment';

  @override
  String get equipmentDumbbell => 'Dumbbell';

  @override
  String get equipmentBarbell => 'Barbell';

  @override
  String get equipmentBands => 'Resistance bands and suspension straps';

  @override
  String get equipmentKettlebell => 'Kettlebell';

  @override
  String get equipmentOther => 'Other';

  @override
  String get exerciseLegs => 'Legs';

  @override
  String get customExerciseBadge => 'Custom';

  @override
  String get customExerciseCreate => 'Create exercise';

  @override
  String get customExerciseCreateAction => 'Create';

  @override
  String get customExerciseEdit => 'Edit exercise';

  @override
  String get customExerciseDelete => 'Delete exercise';

  @override
  String get customExerciseDeleteConfirm =>
      'Remove this exercise from the library and all routines?';

  @override
  String get customExerciseName => 'Exercise name';

  @override
  String get customExerciseGroup => 'Exercise group';

  @override
  String get customExerciseTracking => 'Tracking type';

  @override
  String get customExerciseSave => 'Save';

  @override
  String get customExerciseNote => 'Personal note';

  @override
  String get customExerciseRequired => 'Required';

  @override
  String get customExerciseChoose => 'Select';

  @override
  String get customExerciseUnspecifiedEquipment => 'Unspecified';

  @override
  String get customExerciseUnavailable =>
      'This exercise is unavailable on this device.';

  @override
  String get customExerciseActionFailed =>
      'Could not save the change on this device.';

  @override
  String get trackingWeightReps => 'Weight and reps';

  @override
  String get trackingRepsOnly => 'Reps only';

  @override
  String get trackingBodyweightAdded => 'Bodyweight, added weight and reps';

  @override
  String get trackingAssisted => 'Assistance and reps';

  @override
  String get trackingDurationOptionalWeight => 'Duration and optional weight';

  @override
  String get trackingDuration => 'Duration';

  @override
  String get trackingDurationDistance => 'Duration and distance';

  @override
  String get workoutTab => 'Workout';

  @override
  String get historyTab => 'History';

  @override
  String get profileTab => 'Profile';

  @override
  String get workoutStartTitle => 'Workout';

  @override
  String get routinesTitle => 'My routines';

  @override
  String routineCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString routines',
      one: '1 routine',
    );
    return '$_temp0';
  }

  @override
  String get routineCreate => 'Create routine';

  @override
  String get routineDetailsSetColumn => 'Set';

  @override
  String get routineDetails => 'Routine details';

  @override
  String get routineCopy => 'Copy routine';

  @override
  String routineCopyName(String name) {
    return '$name (Copy)';
  }

  @override
  String get routineEdit => 'Edit routine';

  @override
  String get routineDelete => 'Delete routine';

  @override
  String get routineRetry => 'Retry';

  @override
  String get routineSave => 'Save';

  @override
  String get routineName => 'Routine name';

  @override
  String get routineNameRequired => 'Enter a routine name.';

  @override
  String get routineEmpty => 'No routines yet';

  @override
  String get routineEmptyHint =>
      'Create a routine to start planning your workouts.';

  @override
  String get routineListLoadFailed => 'Couldn’t load your routines.';

  @override
  String get routineLoadFailed => 'Couldn’t load this routine.';

  @override
  String get routineUnavailable => 'This routine is unavailable.';

  @override
  String get routineSaveFailed => 'Couldn’t save the routine. Try again.';

  @override
  String get routineDeleteFailed => 'Couldn’t delete the routine. Try again.';

  @override
  String routineDeleteConfirm(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get routineDiscardTitle => 'Discard changes?';

  @override
  String get routineDiscardConfirm =>
      'Your changes to this routine haven’t been saved.';

  @override
  String get routineDiscard => 'Discard';

  @override
  String get routineKeepEditing => 'Keep editing';

  @override
  String get exercisePickerTitle => 'Add exercises';

  @override
  String exercisePickerAdd(int count) {
    return 'Add ($count)';
  }

  @override
  String get exerciseAlreadyAdded => 'Already added';

  @override
  String get routineExercisesTitle => 'Exercises';

  @override
  String get routineExercisesEmpty => 'No exercises yet.';

  @override
  String get routineAddExercise => 'Add exercise';

  @override
  String get routineReplaceExercise => 'Replace exercise';

  @override
  String get routineAddToSuperset => 'Add to Superset';

  @override
  String get routineRemoveFromSuperset => 'Remove from Superset';

  @override
  String get routineRemoveExercise => 'Remove exercise';

  @override
  String get routineReorderExercise => 'Reorder exercise';

  @override
  String get routineExerciseUnavailable => 'Exercise unavailable';

  @override
  String routineExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String get routineReorderExercises => 'Reorder exercises';

  @override
  String get routineFinishReordering => 'Done';

  @override
  String get routineExpandExercise => 'Expand exercise';

  @override
  String get routineCollapseExercise => 'Collapse exercise';

  @override
  String get routineAddSet => 'Add set';

  @override
  String get routineAddDrop => 'Add Drop';

  @override
  String get routineRemoveDrop => 'Remove Drop';

  @override
  String routineSetActions(int position) {
    return 'Set $position options';
  }

  @override
  String get routineRemoveSet => 'Remove set';

  @override
  String get routineWeight => 'Weight';

  @override
  String get routineAddedWeight => 'Added weight';

  @override
  String get routineAssistance => 'Assistance';

  @override
  String get routineReps => 'Reps';

  @override
  String get routineDurationSeconds => 'Duration (s)';

  @override
  String get routineDistance => 'Distance (km)';

  @override
  String get routineCardioDuration => 'Duration';

  @override
  String get durationMinutes => 'Minutes';

  @override
  String get durationSeconds => 'Seconds';

  @override
  String get numericValueInvalid => 'Enter a valid nonnegative value.';

  @override
  String routineSetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planned sets',
      one: '1 planned set',
      zero: 'No planned sets',
    );
    return '$_temp0';
  }

  @override
  String get workoutEmptyStart => 'Start an empty workout';

  @override
  String get workoutStartRoutine => 'Start workout';

  @override
  String get workoutRoutineExerciseUnavailable =>
      'Could not start the workout because an exercise is unavailable.';

  @override
  String get workoutStartNow => 'Start now';

  @override
  String get workoutEmptyDescription => 'Track your exercises freely.';

  @override
  String get activeWorkoutAddExercise => 'Add exercise';

  @override
  String get activeWorkoutReplaceExercise => 'Replace exercise';

  @override
  String get activeWorkoutRemoveExercise => 'Remove exercise';

  @override
  String get activeWorkoutReorder => 'Reorder exercises';

  @override
  String activeWorkoutExercisePosition(int position) {
    final intl.NumberFormat positionNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String positionString = positionNumberFormat.format(position);

    return 'Position $positionString in workout';
  }

  @override
  String get activeWorkoutDone => 'Done';

  @override
  String get activeWorkoutPerformanceNote => 'Performance note';

  @override
  String get activeWorkoutRemoveNote => 'Remove note';

  @override
  String get activeWorkoutAddNote => 'Add note';

  @override
  String get activeWorkoutCompleteSet => 'Complete set';

  @override
  String get activeWorkoutUndoCompletion => 'Undo completion';

  @override
  String get activeWorkoutInvalidSet => 'Enter all required values above zero.';

  @override
  String get activeWorkoutLosePerformance =>
      'Completed sets and changes to this exercise will be lost.';

  @override
  String get activeWorkoutSets => 'Sets';

  @override
  String get activeWorkoutPrevious => 'Previous';

  @override
  String get activeWorkoutTitle => 'Active workout';

  @override
  String activeWorkoutDefaultName(String date) {
    return 'Workout - $date';
  }

  @override
  String get activeWorkoutName => 'Workout name';

  @override
  String get activeWorkoutDuration => 'Elapsed time';

  @override
  String get activeWorkoutFinish => 'Finish';

  @override
  String get activeWorkoutPauseTimer => 'Pause workout timer';

  @override
  String get activeWorkoutResumeTimer => 'Resume workout timer';

  @override
  String get activeWorkoutEmpty => 'No exercises yet';

  @override
  String get activeWorkoutMinimize => 'Minimize workout';

  @override
  String get activeWorkoutDiscard => 'Discard workout';

  @override
  String get activeWorkoutDiscardMessage =>
      'This workout will be permanently deleted.';

  @override
  String get activeWorkoutExists =>
      'You have an active workout. Finish or discard it first.';

  @override
  String get activeWorkoutLoadFailed => 'Could not load the workout.';

  @override
  String get activeWorkoutSaveFailed =>
      'Could not save the workout. Try again.';

  @override
  String get activeWorkoutDiscardFailed =>
      'Could not discard the workout. Try again.';

  @override
  String get activeWorkoutNameRequired => 'Enter a workout name.';

  @override
  String get activeWorkoutRetry => 'Retry';

  @override
  String get activeWorkoutCancel => 'Cancel';

  @override
  String get activeWorkoutClose => 'Close';

  @override
  String get workoutFinishTitle => 'Workout summary';

  @override
  String get workoutFinishSave => 'Finish and save';

  @override
  String get workoutFinishSaveFailed =>
      'Could not save the workout. Try again.';

  @override
  String get workoutFinishSaveAsRoutine => 'Save as a new routine';

  @override
  String get workoutFinishRoutineExercisesExcluded =>
      'Deleted exercises were left out of the routine';

  @override
  String get workoutFinishSaveShort => 'Save';

  @override
  String get workoutFinishCorrectValues =>
      'Correct the highlighted values before finishing.';

  @override
  String get workoutFinishNeedsSet =>
      'Complete at least one valid main set to finish, or discard this workout.';

  @override
  String get workoutFinishBack => 'Back';

  @override
  String get workoutFinishDate => 'Start date';

  @override
  String get workoutFinishDuration => 'Workout duration';

  @override
  String get workoutFinishVolume => 'Training volume (kg)';

  @override
  String get workoutFinishReps => 'Completed reps';

  @override
  String get workoutFinishMainSets => 'Main sets';

  @override
  String get workoutFinishCardioDuration => 'Cardio duration';

  @override
  String get workoutFinishCardioDistance => 'Cardio distance (km)';

  @override
  String get workoutFinishRemoveIncomplete => 'Remove incomplete sets';

  @override
  String workoutFinishIncompleteCounts(int mainSets, int drops) {
    final intl.NumberFormat mainSetsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String mainSetsString = mainSetsNumberFormat.format(mainSets);
    final intl.NumberFormat dropsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String dropsString = dropsNumberFormat.format(drops);

    return 'Main sets: $mainSetsString · Drops: $dropsString';
  }

  @override
  String get durationHours => 'Hours';

  @override
  String get workoutFinishDay => 'Day';

  @override
  String get workoutFinishMonth => 'Month';

  @override
  String get workoutFinishYear => 'Year';

  @override
  String workoutFinishOutOf(int total) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'of $totalString';
  }

  @override
  String get workoutFinishSourceRoutine => 'Update source routine';

  @override
  String get workoutFinishUpdateRoutineValues => 'Update set values';

  @override
  String get workoutFinishUpdateRoutineValuesDescription =>
      'Copy performance values from completed original sets and Drops.';

  @override
  String get workoutFinishUpdateRoutinePlan => 'Update routine plan';

  @override
  String get workoutFinishUpdateRoutinePlanDescription =>
      'Apply exercise, set, Drop, and Superset changes. Include completed new sets and Drops.';

  @override
  String get workoutFinishRoutineNoChanges => 'No applicable changes.';

  @override
  String get routineLockedByWorkout =>
      'Finish or discard the active workout to edit or delete this routine.';
}
