// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Round by Round'**
  String get appName;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @backToStart.
  ///
  /// In en, this message translates to:
  /// **'Back to start'**
  String get backToStart;

  /// No description provided for @onboardingLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Log every set.'**
  String get onboardingLogTitle;

  /// No description provided for @onboardingLogEmphasis.
  ///
  /// In en, this message translates to:
  /// **'Build your progress.'**
  String get onboardingLogEmphasis;

  /// No description provided for @onboardingLogDescription.
  ///
  /// In en, this message translates to:
  /// **'Track weights and reps easily and stay focused on your workout.'**
  String get onboardingLogDescription;

  /// No description provided for @onboardingPreviousTitle.
  ///
  /// In en, this message translates to:
  /// **'Every workout starts'**
  String get onboardingPreviousTitle;

  /// No description provided for @onboardingPreviousEmphasis.
  ///
  /// In en, this message translates to:
  /// **'with your last lift.'**
  String get onboardingPreviousEmphasis;

  /// No description provided for @onboardingPreviousDescription.
  ///
  /// In en, this message translates to:
  /// **'See your previous weight and reps before each set, so you know where to pick up.'**
  String get onboardingPreviousDescription;

  /// No description provided for @onboardingRoutinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready-made routines,'**
  String get onboardingRoutinesTitle;

  /// No description provided for @onboardingRoutinesEmphasis.
  ///
  /// In en, this message translates to:
  /// **'a faster start.'**
  String get onboardingRoutinesEmphasis;

  /// No description provided for @onboardingRoutinesDescription.
  ///
  /// In en, this message translates to:
  /// **'Pick a routine and start your workout with a plan.'**
  String get onboardingRoutinesDescription;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingStart;

  /// No description provided for @onboardingSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save your onboarding progress. Try again.'**
  String get onboardingSaveFailed;

  /// No description provided for @authWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to your training companion'**
  String get authWelcome;

  /// No description provided for @authDescription.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep your workout history with your account.'**
  String get authDescription;

  /// No description provided for @authContinueApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get authContinueApple;

  /// No description provided for @authContinueGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueGoogle;

  /// No description provided for @authInternetRequired.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to sign in for the first time.'**
  String get authInternetRequired;

  /// No description provided for @authRestoring.
  ///
  /// In en, this message translates to:
  /// **'Checking your session…'**
  String get authRestoring;

  /// No description provided for @authStartupFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t check your session. Try again.'**
  String get authStartupFailed;

  /// No description provided for @authRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get authRetry;

  /// No description provided for @authSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get authSigningIn;

  /// No description provided for @authOffline.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get authOffline;

  /// No description provided for @authProviderUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This sign-in option is unavailable. Try again later.'**
  String get authProviderUnavailable;

  /// No description provided for @authAccountConflict.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the provider you originally used for this account.'**
  String get authAccountConflict;

  /// No description provided for @authSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t sign in. Try again.'**
  String get authSignInFailed;

  /// No description provided for @accountChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking your account…'**
  String get accountChecking;

  /// No description provided for @accountCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t check your account. Try again.'**
  String get accountCheckFailed;

  /// No description provided for @accountWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your current weight'**
  String get accountWeightTitle;

  /// No description provided for @accountWeightUnit.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get accountWeightUnit;

  /// No description provided for @accountWeightReading.
  ///
  /// In en, this message translates to:
  /// **'{weight} kilograms'**
  String accountWeightReading(String weight);

  /// No description provided for @accountWeightContinue.
  ///
  /// In en, this message translates to:
  /// **'Let’s start'**
  String get accountWeightContinue;

  /// No description provided for @accountWeightSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save your weight. Try again.'**
  String get accountWeightSaveFailed;

  /// No description provided for @exerciseLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get exerciseLibrary;

  /// No description provided for @allExercises.
  ///
  /// In en, this message translates to:
  /// **'All exercises'**
  String get allExercises;

  /// No description provided for @searchExercises.
  ///
  /// In en, this message translates to:
  /// **'Search exercises'**
  String get searchExercises;

  /// No description provided for @clearExerciseSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearExerciseSearch;

  /// No description provided for @exerciseMuscles.
  ///
  /// In en, this message translates to:
  /// **'Muscles'**
  String get exerciseMuscles;

  /// No description provided for @exerciseEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get exerciseEquipment;

  /// No description provided for @exerciseRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get exerciseRetry;

  /// No description provided for @exerciseLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load exercises'**
  String get exerciseLoadFailed;

  /// No description provided for @noMatchingExercises.
  ///
  /// In en, this message translates to:
  /// **'No matching exercises'**
  String get noMatchingExercises;

  /// No description provided for @exerciseDetailsComing.
  ///
  /// In en, this message translates to:
  /// **'Exercise details are coming soon'**
  String get exerciseDetailsComing;

  /// No description provided for @exerciseMusclesCount.
  ///
  /// In en, this message translates to:
  /// **'Muscles ({count})'**
  String exerciseMusclesCount(int count);

  /// No description provided for @exerciseEquipmentCount.
  ///
  /// In en, this message translates to:
  /// **'Equipment ({count})'**
  String exerciseEquipmentCount(int count);

  /// No description provided for @exerciseResults.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 exercise} other{{count} exercises}}'**
  String exerciseResults(int count);

  /// No description provided for @muscleChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get muscleChest;

  /// No description provided for @muscleBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get muscleBack;

  /// No description provided for @muscleShoulders.
  ///
  /// In en, this message translates to:
  /// **'Shoulders'**
  String get muscleShoulders;

  /// No description provided for @muscleBiceps.
  ///
  /// In en, this message translates to:
  /// **'Biceps'**
  String get muscleBiceps;

  /// No description provided for @muscleTriceps.
  ///
  /// In en, this message translates to:
  /// **'Triceps'**
  String get muscleTriceps;

  /// No description provided for @muscleOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get muscleOther;

  /// No description provided for @muscleCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get muscleCardio;

  /// No description provided for @equipmentMachines.
  ///
  /// In en, this message translates to:
  /// **'Machines'**
  String get equipmentMachines;

  /// No description provided for @equipmentNoEquipment.
  ///
  /// In en, this message translates to:
  /// **'No equipment'**
  String get equipmentNoEquipment;

  /// No description provided for @equipmentDumbbell.
  ///
  /// In en, this message translates to:
  /// **'Dumbbell'**
  String get equipmentDumbbell;

  /// No description provided for @equipmentBarbell.
  ///
  /// In en, this message translates to:
  /// **'Barbell'**
  String get equipmentBarbell;

  /// No description provided for @equipmentBands.
  ///
  /// In en, this message translates to:
  /// **'Resistance bands and suspension straps'**
  String get equipmentBands;

  /// No description provided for @equipmentKettlebell.
  ///
  /// In en, this message translates to:
  /// **'Kettlebell'**
  String get equipmentKettlebell;

  /// No description provided for @equipmentOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get equipmentOther;

  /// No description provided for @exerciseLegs.
  ///
  /// In en, this message translates to:
  /// **'Legs'**
  String get exerciseLegs;

  /// No description provided for @customExerciseBadge.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customExerciseBadge;

  /// No description provided for @customExerciseCreate.
  ///
  /// In en, this message translates to:
  /// **'Create exercise'**
  String get customExerciseCreate;

  /// No description provided for @customExerciseCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get customExerciseCreateAction;

  /// No description provided for @customExerciseEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit exercise'**
  String get customExerciseEdit;

  /// No description provided for @customExerciseDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete exercise'**
  String get customExerciseDelete;

  /// No description provided for @customExerciseDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove this exercise from the library and all routines?'**
  String get customExerciseDeleteConfirm;

  /// No description provided for @customExerciseName.
  ///
  /// In en, this message translates to:
  /// **'Exercise name'**
  String get customExerciseName;

  /// No description provided for @customExerciseGroup.
  ///
  /// In en, this message translates to:
  /// **'Exercise group'**
  String get customExerciseGroup;

  /// No description provided for @customExerciseTracking.
  ///
  /// In en, this message translates to:
  /// **'Tracking type'**
  String get customExerciseTracking;

  /// No description provided for @customExerciseSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get customExerciseSave;

  /// No description provided for @customExerciseNote.
  ///
  /// In en, this message translates to:
  /// **'Personal note'**
  String get customExerciseNote;

  /// No description provided for @customExerciseRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get customExerciseRequired;

  /// No description provided for @customExerciseChoose.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get customExerciseChoose;

  /// No description provided for @customExerciseUnspecifiedEquipment.
  ///
  /// In en, this message translates to:
  /// **'Unspecified'**
  String get customExerciseUnspecifiedEquipment;

  /// No description provided for @customExerciseUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This exercise is unavailable on this device.'**
  String get customExerciseUnavailable;

  /// No description provided for @customExerciseActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the change on this device.'**
  String get customExerciseActionFailed;

  /// No description provided for @trackingWeightReps.
  ///
  /// In en, this message translates to:
  /// **'Weight and reps'**
  String get trackingWeightReps;

  /// No description provided for @trackingRepsOnly.
  ///
  /// In en, this message translates to:
  /// **'Reps only'**
  String get trackingRepsOnly;

  /// No description provided for @trackingBodyweightAdded.
  ///
  /// In en, this message translates to:
  /// **'Bodyweight, added weight and reps'**
  String get trackingBodyweightAdded;

  /// No description provided for @trackingAssisted.
  ///
  /// In en, this message translates to:
  /// **'Assistance and reps'**
  String get trackingAssisted;

  /// No description provided for @trackingDurationOptionalWeight.
  ///
  /// In en, this message translates to:
  /// **'Duration and optional weight'**
  String get trackingDurationOptionalWeight;

  /// No description provided for @trackingDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get trackingDuration;

  /// No description provided for @trackingDurationDistance.
  ///
  /// In en, this message translates to:
  /// **'Duration and distance'**
  String get trackingDurationDistance;

  /// No description provided for @workoutTab.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get workoutTab;

  /// No description provided for @historyTab.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTab;

  /// No description provided for @profileTab.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTab;

  /// No description provided for @workoutStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get workoutStartTitle;

  /// No description provided for @routinesTitle.
  ///
  /// In en, this message translates to:
  /// **'My routines'**
  String get routinesTitle;

  /// No description provided for @routineCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 routine} other{{count} routines}}'**
  String routineCount(int count);

  /// No description provided for @routineCreate.
  ///
  /// In en, this message translates to:
  /// **'Create routine'**
  String get routineCreate;

  /// No description provided for @routineDetailsSetColumn.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get routineDetailsSetColumn;

  /// No description provided for @routineDetails.
  ///
  /// In en, this message translates to:
  /// **'Routine details'**
  String get routineDetails;

  /// No description provided for @routineCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy routine'**
  String get routineCopy;

  /// No description provided for @routineCopyName.
  ///
  /// In en, this message translates to:
  /// **'{name} (Copy)'**
  String routineCopyName(String name);

  /// No description provided for @routineEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit routine'**
  String get routineEdit;

  /// No description provided for @routineDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete routine'**
  String get routineDelete;

  /// No description provided for @routineRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get routineRetry;

  /// No description provided for @routineSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get routineSave;

  /// No description provided for @routineName.
  ///
  /// In en, this message translates to:
  /// **'Routine name'**
  String get routineName;

  /// No description provided for @routineNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a routine name.'**
  String get routineNameRequired;

  /// No description provided for @routineEmpty.
  ///
  /// In en, this message translates to:
  /// **'No routines yet'**
  String get routineEmpty;

  /// No description provided for @routineEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Create a routine to start planning your workouts.'**
  String get routineEmptyHint;

  /// No description provided for @routineListLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your routines.'**
  String get routineListLoadFailed;

  /// No description provided for @routineLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load this routine.'**
  String get routineLoadFailed;

  /// No description provided for @routineUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This routine is unavailable.'**
  String get routineUnavailable;

  /// No description provided for @routineSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the routine. Try again.'**
  String get routineSaveFailed;

  /// No description provided for @routineDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t delete the routine. Try again.'**
  String get routineDeleteFailed;

  /// No description provided for @routineDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String routineDeleteConfirm(String name);

  /// No description provided for @routineDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get routineDiscardTitle;

  /// No description provided for @routineDiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Your changes to this routine haven’t been saved.'**
  String get routineDiscardConfirm;

  /// No description provided for @routineDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get routineDiscard;

  /// No description provided for @routineKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get routineKeepEditing;

  /// No description provided for @exercisePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add exercises'**
  String get exercisePickerTitle;

  /// No description provided for @exercisePickerAdd.
  ///
  /// In en, this message translates to:
  /// **'Add ({count})'**
  String exercisePickerAdd(int count);

  /// No description provided for @exerciseAlreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'Already added'**
  String get exerciseAlreadyAdded;

  /// No description provided for @routineExercisesTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get routineExercisesTitle;

  /// No description provided for @routineExercisesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No exercises yet.'**
  String get routineExercisesEmpty;

  /// No description provided for @routineAddExercise.
  ///
  /// In en, this message translates to:
  /// **'Add exercise'**
  String get routineAddExercise;

  /// No description provided for @routineReplaceExercise.
  ///
  /// In en, this message translates to:
  /// **'Replace exercise'**
  String get routineReplaceExercise;

  /// No description provided for @routineAddToSuperset.
  ///
  /// In en, this message translates to:
  /// **'Add to Superset'**
  String get routineAddToSuperset;

  /// No description provided for @routineRemoveFromSuperset.
  ///
  /// In en, this message translates to:
  /// **'Remove from Superset'**
  String get routineRemoveFromSuperset;

  /// No description provided for @routineRemoveExercise.
  ///
  /// In en, this message translates to:
  /// **'Remove exercise'**
  String get routineRemoveExercise;

  /// No description provided for @routineReorderExercise.
  ///
  /// In en, this message translates to:
  /// **'Reorder exercise'**
  String get routineReorderExercise;

  /// No description provided for @routineExerciseUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Exercise unavailable'**
  String get routineExerciseUnavailable;

  /// No description provided for @routineExerciseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 exercise} other{{count} exercises}}'**
  String routineExerciseCount(int count);

  /// No description provided for @routineReorderExercises.
  ///
  /// In en, this message translates to:
  /// **'Reorder exercises'**
  String get routineReorderExercises;

  /// No description provided for @routineFinishReordering.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get routineFinishReordering;

  /// No description provided for @routineExpandExercise.
  ///
  /// In en, this message translates to:
  /// **'Expand exercise'**
  String get routineExpandExercise;

  /// No description provided for @routineCollapseExercise.
  ///
  /// In en, this message translates to:
  /// **'Collapse exercise'**
  String get routineCollapseExercise;

  /// No description provided for @routineAddSet.
  ///
  /// In en, this message translates to:
  /// **'Add set'**
  String get routineAddSet;

  /// No description provided for @routineAddDrop.
  ///
  /// In en, this message translates to:
  /// **'Add Drop'**
  String get routineAddDrop;

  /// No description provided for @routineRemoveDrop.
  ///
  /// In en, this message translates to:
  /// **'Remove Drop'**
  String get routineRemoveDrop;

  /// No description provided for @routineSetActions.
  ///
  /// In en, this message translates to:
  /// **'Set {position} options'**
  String routineSetActions(int position);

  /// No description provided for @routineRemoveSet.
  ///
  /// In en, this message translates to:
  /// **'Remove set'**
  String get routineRemoveSet;

  /// No description provided for @routineWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get routineWeight;

  /// No description provided for @routineAddedWeight.
  ///
  /// In en, this message translates to:
  /// **'Added weight'**
  String get routineAddedWeight;

  /// No description provided for @routineAssistance.
  ///
  /// In en, this message translates to:
  /// **'Assistance'**
  String get routineAssistance;

  /// No description provided for @routineReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get routineReps;

  /// No description provided for @routineDurationSeconds.
  ///
  /// In en, this message translates to:
  /// **'Duration (s)'**
  String get routineDurationSeconds;

  /// No description provided for @routineDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance (km)'**
  String get routineDistance;

  /// No description provided for @routineCardioDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get routineCardioDuration;

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get durationMinutes;

  /// No description provided for @durationSeconds.
  ///
  /// In en, this message translates to:
  /// **'Seconds'**
  String get durationSeconds;

  /// No description provided for @numericValueInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid nonnegative value.'**
  String get numericValueInvalid;

  /// No description provided for @routineSetCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No planned sets} =1{1 planned set} other{{count} planned sets}}'**
  String routineSetCount(int count);

  /// No description provided for @workoutEmptyStart.
  ///
  /// In en, this message translates to:
  /// **'Start an empty workout'**
  String get workoutEmptyStart;

  /// No description provided for @workoutStartRoutine.
  ///
  /// In en, this message translates to:
  /// **'Start workout'**
  String get workoutStartRoutine;

  /// No description provided for @workoutRoutineExerciseUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not start the workout because an exercise is unavailable.'**
  String get workoutRoutineExerciseUnavailable;

  /// No description provided for @workoutStartNow.
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get workoutStartNow;

  /// No description provided for @workoutEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Track your exercises freely.'**
  String get workoutEmptyDescription;

  /// No description provided for @activeWorkoutAddExercise.
  ///
  /// In en, this message translates to:
  /// **'Add exercise'**
  String get activeWorkoutAddExercise;

  /// No description provided for @activeWorkoutReplaceExercise.
  ///
  /// In en, this message translates to:
  /// **'Replace exercise'**
  String get activeWorkoutReplaceExercise;

  /// No description provided for @activeWorkoutRemoveExercise.
  ///
  /// In en, this message translates to:
  /// **'Remove exercise'**
  String get activeWorkoutRemoveExercise;

  /// No description provided for @activeWorkoutReorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder exercises'**
  String get activeWorkoutReorder;

  /// No description provided for @activeWorkoutExercisePosition.
  ///
  /// In en, this message translates to:
  /// **'Position {position} in workout'**
  String activeWorkoutExercisePosition(int position);

  /// No description provided for @activeWorkoutDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get activeWorkoutDone;

  /// No description provided for @activeWorkoutPerformanceNote.
  ///
  /// In en, this message translates to:
  /// **'Performance note'**
  String get activeWorkoutPerformanceNote;

  /// No description provided for @activeWorkoutRemoveNote.
  ///
  /// In en, this message translates to:
  /// **'Remove note'**
  String get activeWorkoutRemoveNote;

  /// No description provided for @activeWorkoutAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get activeWorkoutAddNote;

  /// No description provided for @activeWorkoutCompleteSet.
  ///
  /// In en, this message translates to:
  /// **'Complete set'**
  String get activeWorkoutCompleteSet;

  /// No description provided for @activeWorkoutUndoCompletion.
  ///
  /// In en, this message translates to:
  /// **'Undo completion'**
  String get activeWorkoutUndoCompletion;

  /// No description provided for @activeWorkoutInvalidSet.
  ///
  /// In en, this message translates to:
  /// **'Enter all required values above zero.'**
  String get activeWorkoutInvalidSet;

  /// No description provided for @activeWorkoutLosePerformance.
  ///
  /// In en, this message translates to:
  /// **'Completed sets and changes to this exercise will be lost.'**
  String get activeWorkoutLosePerformance;

  /// No description provided for @activeWorkoutSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get activeWorkoutSets;

  /// No description provided for @activeWorkoutPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get activeWorkoutPrevious;

  /// No description provided for @activeWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Active workout'**
  String get activeWorkoutTitle;

  /// No description provided for @activeWorkoutDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Workout - {date}'**
  String activeWorkoutDefaultName(String date);

  /// No description provided for @activeWorkoutName.
  ///
  /// In en, this message translates to:
  /// **'Workout name'**
  String get activeWorkoutName;

  /// No description provided for @activeWorkoutDuration.
  ///
  /// In en, this message translates to:
  /// **'Elapsed time'**
  String get activeWorkoutDuration;

  /// No description provided for @activeWorkoutFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get activeWorkoutFinish;

  /// No description provided for @activeWorkoutPauseTimer.
  ///
  /// In en, this message translates to:
  /// **'Pause workout timer'**
  String get activeWorkoutPauseTimer;

  /// No description provided for @activeWorkoutResumeTimer.
  ///
  /// In en, this message translates to:
  /// **'Resume workout timer'**
  String get activeWorkoutResumeTimer;

  /// No description provided for @activeWorkoutEmpty.
  ///
  /// In en, this message translates to:
  /// **'No exercises yet'**
  String get activeWorkoutEmpty;

  /// No description provided for @activeWorkoutMinimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize workout'**
  String get activeWorkoutMinimize;

  /// No description provided for @activeWorkoutDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard workout'**
  String get activeWorkoutDiscard;

  /// No description provided for @activeWorkoutDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'This workout will be permanently deleted.'**
  String get activeWorkoutDiscardMessage;

  /// No description provided for @activeWorkoutExists.
  ///
  /// In en, this message translates to:
  /// **'You have an active workout. Finish or discard it first.'**
  String get activeWorkoutExists;

  /// No description provided for @activeWorkoutLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the workout.'**
  String get activeWorkoutLoadFailed;

  /// No description provided for @activeWorkoutSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the workout. Try again.'**
  String get activeWorkoutSaveFailed;

  /// No description provided for @activeWorkoutDiscardFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not discard the workout. Try again.'**
  String get activeWorkoutDiscardFailed;

  /// No description provided for @activeWorkoutNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a workout name.'**
  String get activeWorkoutNameRequired;

  /// No description provided for @activeWorkoutRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get activeWorkoutRetry;

  /// No description provided for @activeWorkoutCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get activeWorkoutCancel;

  /// No description provided for @activeWorkoutClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get activeWorkoutClose;

  /// No description provided for @workoutFinishTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout summary'**
  String get workoutFinishTitle;

  /// No description provided for @workoutFinishSave.
  ///
  /// In en, this message translates to:
  /// **'Finish and save'**
  String get workoutFinishSave;

  /// No description provided for @workoutFinishSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the workout. Try again.'**
  String get workoutFinishSaveFailed;

  /// No description provided for @workoutFinishSaveAsRoutine.
  ///
  /// In en, this message translates to:
  /// **'Save as a new routine'**
  String get workoutFinishSaveAsRoutine;

  /// No description provided for @workoutFinishRoutineExercisesExcluded.
  ///
  /// In en, this message translates to:
  /// **'Deleted exercises were left out of the routine'**
  String get workoutFinishRoutineExercisesExcluded;

  /// No description provided for @workoutFinishSaveShort.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get workoutFinishSaveShort;

  /// No description provided for @workoutFinishCorrectValues.
  ///
  /// In en, this message translates to:
  /// **'Correct the highlighted values before finishing.'**
  String get workoutFinishCorrectValues;

  /// No description provided for @workoutFinishNeedsSet.
  ///
  /// In en, this message translates to:
  /// **'Complete at least one valid main set to finish, or discard this workout.'**
  String get workoutFinishNeedsSet;

  /// No description provided for @workoutFinishBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get workoutFinishBack;

  /// No description provided for @workoutFinishDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get workoutFinishDate;

  /// No description provided for @workoutFinishDuration.
  ///
  /// In en, this message translates to:
  /// **'Workout duration'**
  String get workoutFinishDuration;

  /// No description provided for @workoutFinishVolume.
  ///
  /// In en, this message translates to:
  /// **'Training volume (kg)'**
  String get workoutFinishVolume;

  /// No description provided for @workoutFinishReps.
  ///
  /// In en, this message translates to:
  /// **'Completed reps'**
  String get workoutFinishReps;

  /// No description provided for @workoutFinishMainSets.
  ///
  /// In en, this message translates to:
  /// **'Main sets'**
  String get workoutFinishMainSets;

  /// No description provided for @workoutFinishCardioDuration.
  ///
  /// In en, this message translates to:
  /// **'Cardio duration'**
  String get workoutFinishCardioDuration;

  /// No description provided for @workoutFinishCardioDistance.
  ///
  /// In en, this message translates to:
  /// **'Cardio distance (km)'**
  String get workoutFinishCardioDistance;

  /// No description provided for @workoutFinishRemoveIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Remove incomplete sets'**
  String get workoutFinishRemoveIncomplete;

  /// No description provided for @workoutFinishIncompleteCounts.
  ///
  /// In en, this message translates to:
  /// **'Main sets: {mainSets} · Drops: {drops}'**
  String workoutFinishIncompleteCounts(int mainSets, int drops);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get durationHours;

  /// No description provided for @workoutFinishDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get workoutFinishDay;

  /// No description provided for @workoutFinishMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get workoutFinishMonth;

  /// No description provided for @workoutFinishYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get workoutFinishYear;

  /// No description provided for @workoutFinishOutOf.
  ///
  /// In en, this message translates to:
  /// **'of {total}'**
  String workoutFinishOutOf(int total);

  /// No description provided for @workoutFinishSourceRoutine.
  ///
  /// In en, this message translates to:
  /// **'Update source routine'**
  String get workoutFinishSourceRoutine;

  /// No description provided for @workoutFinishUpdateRoutineValues.
  ///
  /// In en, this message translates to:
  /// **'Update set values'**
  String get workoutFinishUpdateRoutineValues;

  /// No description provided for @workoutFinishUpdateRoutineValuesDescription.
  ///
  /// In en, this message translates to:
  /// **'Copy performance values from completed original sets and Drops.'**
  String get workoutFinishUpdateRoutineValuesDescription;

  /// No description provided for @workoutFinishUpdateRoutinePlan.
  ///
  /// In en, this message translates to:
  /// **'Update routine plan'**
  String get workoutFinishUpdateRoutinePlan;

  /// No description provided for @workoutFinishUpdateRoutinePlanDescription.
  ///
  /// In en, this message translates to:
  /// **'Apply exercise, set, Drop, and Superset changes. Include completed new sets and Drops.'**
  String get workoutFinishUpdateRoutinePlanDescription;

  /// No description provided for @workoutFinishRoutineNoChanges.
  ///
  /// In en, this message translates to:
  /// **'No applicable changes.'**
  String get workoutFinishRoutineNoChanges;

  /// No description provided for @routineLockedByWorkout.
  ///
  /// In en, this message translates to:
  /// **'Finish or discard the active workout to edit or delete this routine.'**
  String get routineLockedByWorkout;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
