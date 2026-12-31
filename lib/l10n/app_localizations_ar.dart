// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'جولة بجولة';

  @override
  String get pageNotFound => 'الصفحة غير موجودة';

  @override
  String get backToStart => 'العودة إلى البداية';

  @override
  String get onboardingLogTitle => 'سجّل كل جولة.';

  @override
  String get onboardingLogEmphasis => 'اصنع تقدّمك.';

  @override
  String get onboardingLogDescription =>
      'تتبّع أوزانك وتكراراتك بسهولة وركّز على تمرينك.';

  @override
  String get onboardingPreviousTitle => 'كل تمرين يبدأ';

  @override
  String get onboardingPreviousEmphasis => 'من آخر إنجاز.';

  @override
  String get onboardingPreviousDescription =>
      'راجع أوزانك وتكراراتك السابقة قبل كل جولة، واعرف من أين تتابع.';

  @override
  String get onboardingRoutinesTitle => 'الروتينات الجاهزة،';

  @override
  String get onboardingRoutinesEmphasis => 'أسرع انطلاقة.';

  @override
  String get onboardingRoutinesDescription =>
      'اختر روتينًا جاهزًا وابدأ تمرينك بخطة واضحة.';

  @override
  String get onboardingContinue => 'متابعة';

  @override
  String get onboardingStart => 'ابدأ الآن';

  @override
  String get onboardingSaveFailed => 'تعذّر حفظ اكتمال التعريف. حاول مرة أخرى.';

  @override
  String get authWelcome => 'مرحبًا بك في رفيق تدريبك';

  @override
  String get authDescription => 'سجّل الدخول للاحتفاظ بسجل تمارينك في حسابك.';

  @override
  String get authContinueApple => 'المتابعة باستخدام Apple';

  @override
  String get authContinueGoogle => 'المتابعة باستخدام Google';

  @override
  String get authInternetRequired => 'اتصل بالإنترنت لتسجيل الدخول لأول مرة.';

  @override
  String get authRestoring => 'جارٍ التحقق من جلستك…';

  @override
  String get authStartupFailed => 'تعذّر التحقق من جلستك. حاول مرة أخرى.';

  @override
  String get authRetry => 'إعادة المحاولة';

  @override
  String get authSigningIn => 'جارٍ تسجيل الدخول…';

  @override
  String get authOffline => 'تحقّق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get authProviderUnavailable =>
      'خيار الدخول هذا غير متاح. حاول مرة أخرى لاحقًا.';

  @override
  String get authAccountConflict =>
      'سجّل الدخول باستخدام مزوّد الدخول الذي استخدمته أول مرة لهذا الحساب.';

  @override
  String get authSignInFailed => 'تعذّر تسجيل الدخول. حاول مرة أخرى.';

  @override
  String get accountChecking => 'جارٍ التحقق من حسابك…';

  @override
  String get accountCheckFailed => 'تعذّر التحقق من حسابك. حاول مرة أخرى.';

  @override
  String get accountWeightTitle => 'أدخل وزنك الحالي';

  @override
  String get accountWeightUnit => 'كجم';

  @override
  String accountWeightReading(String weight) {
    return '$weight كيلوغرام';
  }

  @override
  String get accountWeightContinue => 'لنبدأ';

  @override
  String get accountWeightSaveFailed => 'تعذّر حفظ وزنك. حاول مرة أخرى.';

  @override
  String get exerciseLibrary => 'المكتبة';

  @override
  String get allExercises => 'كل التمارين';

  @override
  String get searchExercises => 'ابحث عن تمرين';

  @override
  String get clearExerciseSearch => 'مسح البحث';

  @override
  String get exerciseMuscles => 'العضلات';

  @override
  String get exerciseEquipment => 'المعدات';

  @override
  String get exerciseRetry => 'إعادة المحاولة';

  @override
  String get exerciseLoadFailed => 'تعذّر تحميل التمارين';

  @override
  String get noMatchingExercises => 'لا توجد تمارين مطابقة';

  @override
  String get exerciseDetailsComing => 'تفاصيل التمرين قريبًا';

  @override
  String exerciseMusclesCount(int count) {
    return 'العضلات ($count)';
  }

  @override
  String exerciseEquipmentCount(int count) {
    return 'المعدات ($count)';
  }

  @override
  String exerciseResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تمرينًا',
      few: '$count تمارين',
      two: 'تمرينان',
      one: 'تمرين واحد',
      zero: 'لا نتائج',
    );
    return '$_temp0';
  }

  @override
  String get muscleChest => 'الصدر';

  @override
  String get muscleBack => 'الظهر';

  @override
  String get muscleShoulders => 'الأكتاف';

  @override
  String get muscleBiceps => 'البايسبس';

  @override
  String get muscleTriceps => 'الترايسبس';

  @override
  String get muscleOther => 'أخرى';

  @override
  String get muscleCardio => 'كارديو';

  @override
  String get equipmentMachines => 'أجهزة';

  @override
  String get equipmentNoEquipment => 'بدون أدوات';

  @override
  String get equipmentDumbbell => 'دمبل';

  @override
  String get equipmentBarbell => 'بار';

  @override
  String get equipmentBands => 'أشرطة مقاومة وحبال تعليق';

  @override
  String get equipmentKettlebell => 'كيتل بيل';

  @override
  String get equipmentOther => 'أخرى';

  @override
  String get exerciseLegs => 'الأرجل';

  @override
  String get customExerciseBadge => 'خاص';

  @override
  String get customExerciseCreate => 'إنشاء تمرين';

  @override
  String get customExerciseCreateAction => 'إنشاء';

  @override
  String get customExerciseEdit => 'تعديل التمرين';

  @override
  String get customExerciseDelete => 'حذف التمرين';

  @override
  String get customExerciseDeleteConfirm =>
      'هل تريد حذف هذا التمرين من المكتبة وكل الروتينات؟';

  @override
  String get customExerciseName => 'اسم التمرين';

  @override
  String get customExerciseGroup => 'مجموعة التمرين';

  @override
  String get customExerciseTracking => 'نوع التتبع';

  @override
  String get customExerciseSave => 'حفظ';

  @override
  String get customExerciseNote => 'ملاحظة شخصية';

  @override
  String get customExerciseRequired => 'مطلوب';

  @override
  String get customExerciseChoose => 'اختر';

  @override
  String get customExerciseUnspecifiedEquipment => 'غير محددة';

  @override
  String get customExerciseUnavailable =>
      'هذا التمرين غير متاح على هذا الجهاز.';

  @override
  String get customExerciseActionFailed => 'تعذّر حفظ التغيير على هذا الجهاز.';

  @override
  String get trackingWeightReps => 'وزن وتكرارات';

  @override
  String get trackingRepsOnly => 'تكرارات فقط';

  @override
  String get trackingBodyweightAdded => 'وزن الجسم ووزن إضافي وتكرارات';

  @override
  String get trackingAssisted => 'وزن مساعدة وتكرارات';

  @override
  String get trackingDurationOptionalWeight => 'مدة ووزن اختياري';

  @override
  String get trackingDuration => 'مدة';

  @override
  String get trackingDurationDistance => 'مدة ومسافة';

  @override
  String get workoutTab => 'التمرين';

  @override
  String get historyTab => 'السجل';

  @override
  String get profileTab => 'البروفايل';

  @override
  String get workoutStartTitle => 'تمرين';

  @override
  String get routinesTitle => 'روتيناتي';

  @override
  String routineCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString روتين',
      many: '$countString روتينًا',
      few: '$countString روتينات',
      two: 'روتينان',
      one: 'روتين واحد',
      zero: 'لا روتينات',
    );
    return '$_temp0';
  }

  @override
  String get routineCreate => 'إنشاء روتين';

  @override
  String get routineDetailsSetColumn => 'جولة';

  @override
  String get routineDetails => 'تفاصيل الروتين';

  @override
  String get routineCopy => 'نسخ الروتين';

  @override
  String routineCopyName(String name) {
    return '$name (نسخة)';
  }

  @override
  String get routineEdit => 'تعديل الروتين';

  @override
  String get routineDelete => 'حذف الروتين';

  @override
  String get routineRetry => 'إعادة المحاولة';

  @override
  String get routineSave => 'حفظ';

  @override
  String get routineName => 'اسم الروتين';

  @override
  String get routineNameRequired => 'أدخل اسم الروتين.';

  @override
  String get routineEmpty => 'لا توجد روتينات بعد';

  @override
  String get routineEmptyHint => 'أنشئ روتينًا لتبدأ بتخطيط تمارينك.';

  @override
  String get routineListLoadFailed => 'تعذّر تحميل روتيناتك.';

  @override
  String get routineLoadFailed => 'تعذّر تحميل هذا الروتين.';

  @override
  String get routineUnavailable => 'هذا الروتين غير متاح.';

  @override
  String get routineSaveFailed => 'تعذّر حفظ الروتين. حاول مرة أخرى.';

  @override
  String get routineDeleteFailed => 'تعذّر حذف الروتين. حاول مرة أخرى.';

  @override
  String routineDeleteConfirm(String name) {
    return 'هل تريد حذف «$name»؟';
  }

  @override
  String get routineDiscardTitle => 'تجاهل التغييرات؟';

  @override
  String get routineDiscardConfirm => 'لم تُحفظ تغييراتك على هذا الروتين.';

  @override
  String get routineDiscard => 'تجاهل';

  @override
  String get routineKeepEditing => 'متابعة التعديل';

  @override
  String get exercisePickerTitle => 'إضافة تمارين';

  @override
  String exercisePickerAdd(int count) {
    return 'إضافة ($count)';
  }

  @override
  String get exerciseAlreadyAdded => 'مضاف مسبقًا';

  @override
  String get routineExercisesTitle => 'التمارين';

  @override
  String get routineExercisesEmpty => 'لا توجد تمارين بعد.';

  @override
  String get routineAddExercise => 'إضافة تمرين';

  @override
  String get routineReplaceExercise => 'استبدال التمرين';

  @override
  String get routineAddToSuperset => 'إضافة إلى Superset';

  @override
  String get routineRemoveFromSuperset => 'إزالة من Superset';

  @override
  String get routineRemoveExercise => 'إزالة التمرين';

  @override
  String get routineReorderExercise => 'إعادة ترتيب التمرين';

  @override
  String get routineExerciseUnavailable => 'التمرين غير متاح';

  @override
  String routineExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تمرين',
      many: '$count تمرينًا',
      few: '$count تمارين',
      two: 'تمرينان',
      one: 'تمرين واحد',
      zero: 'لا تمارين',
    );
    return '$_temp0';
  }

  @override
  String get routineReorderExercises => 'ترتيب التمارين';

  @override
  String get routineFinishReordering => 'تم';

  @override
  String get routineExpandExercise => 'توسيع التمرين';

  @override
  String get routineCollapseExercise => 'طي التمرين';

  @override
  String get routineAddSet => 'إضافة جولة';

  @override
  String get routineAddDrop => 'إضافة Drop';

  @override
  String get routineRemoveDrop => 'حذف Drop';

  @override
  String routineSetActions(int position) {
    return 'خيارات الجولة $position';
  }

  @override
  String get routineRemoveSet => 'حذف الجولة';

  @override
  String get routineWeight => 'الوزن';

  @override
  String get routineAddedWeight => 'الوزن الإضافي';

  @override
  String get routineAssistance => 'وزن المساعدة';

  @override
  String get routineReps => 'التكرارات';

  @override
  String get routineDurationSeconds => 'المدة (ث)';

  @override
  String get routineDistance => 'المسافة (كم)';

  @override
  String get routineCardioDuration => 'المدة';

  @override
  String get durationMinutes => 'الدقائق';

  @override
  String get durationSeconds => 'الثواني';

  @override
  String get numericValueInvalid => 'أدخل قيمة صالحة غير سالبة.';

  @override
  String routineSetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جولة مجهزة',
      few: '$count جولات مجهزة',
      two: 'جولتان مجهزتان',
      one: 'جولة مجهزة واحدة',
      zero: 'بلا جولات مجهزة',
    );
    return '$_temp0';
  }

  @override
  String get workoutEmptyStart => 'بدء حصة فارغة';

  @override
  String get workoutStartRoutine => 'بدء الحصة';

  @override
  String get workoutRoutineExerciseUnavailable =>
      'تعذّر بدء الحصة لأن أحد التمارين غير متاح.';

  @override
  String get workoutStartNow => 'ابدأ الآن';

  @override
  String get workoutEmptyDescription => 'سجّل تمارينك بحرية دون روتين مسبق.';

  @override
  String get activeWorkoutAddExercise => 'إضافة تمرين';

  @override
  String get activeWorkoutReplaceExercise => 'استبدال التمرين';

  @override
  String get activeWorkoutRemoveExercise => 'حذف التمرين';

  @override
  String get activeWorkoutReorder => 'إعادة ترتيب التمارين';

  @override
  String activeWorkoutExercisePosition(int position) {
    final intl.NumberFormat positionNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String positionString = positionNumberFormat.format(position);

    return 'الموضع $positionString في الحصة';
  }

  @override
  String get activeWorkoutDone => 'تم';

  @override
  String get activeWorkoutPerformanceNote => 'ملاحظة الأداء';

  @override
  String get activeWorkoutRemoveNote => 'حذف الملاحظة';

  @override
  String get activeWorkoutAddNote => 'إضافة ملاحظة';

  @override
  String get activeWorkoutCompleteSet => 'إكمال الجولة';

  @override
  String get activeWorkoutUndoCompletion => 'إلغاء إكمال الجولة';

  @override
  String get activeWorkoutInvalidSet => 'أدخل القيم المطلوبة أكبر من صفر.';

  @override
  String get activeWorkoutLosePerformance =>
      'ستفقد الجولات المكتملة والتعديلات على هذا التمرين.';

  @override
  String get activeWorkoutSets => 'الجولات';

  @override
  String get activeWorkoutPrevious => 'السابق';

  @override
  String get activeWorkoutTitle => 'الحصة النشطة';

  @override
  String activeWorkoutDefaultName(String date) {
    return 'تمرين - $date';
  }

  @override
  String get activeWorkoutName => 'اسم الحصة';

  @override
  String get activeWorkoutDuration => 'الوقت المستمر';

  @override
  String get activeWorkoutFinish => 'إنهاء';

  @override
  String get activeWorkoutPauseTimer => 'إيقاف مؤقت التمرين';

  @override
  String get activeWorkoutResumeTimer => 'استئناف مؤقت التمرين';

  @override
  String get activeWorkoutEmpty => 'لا توجد تمارين بعد';

  @override
  String get activeWorkoutMinimize => 'تصغير الحصة';

  @override
  String get activeWorkoutDiscard => 'تجاهل التمرين';

  @override
  String get activeWorkoutDiscardMessage => 'سيتم حذف هذه الحصة نهائيًا.';

  @override
  String get activeWorkoutExists => 'لديك تمرين جارٍ. أنهِه أو تجاهله أولًا.';

  @override
  String get activeWorkoutLoadFailed => 'تعذرت قراءة الحصة.';

  @override
  String get activeWorkoutSaveFailed => 'تعذر حفظ الحصة. حاول مجددًا.';

  @override
  String get activeWorkoutDiscardFailed => 'تعذر تجاهل الحصة. حاول مجددًا.';

  @override
  String get activeWorkoutNameRequired => 'أدخل اسم الحصة.';

  @override
  String get activeWorkoutRetry => 'إعادة المحاولة';

  @override
  String get activeWorkoutCancel => 'إلغاء';

  @override
  String get activeWorkoutClose => 'إغلاق';

  @override
  String get workoutFinishTitle => 'ملخص الحصة';

  @override
  String get workoutFinishSave => 'إنهاء وحفظ';

  @override
  String get workoutFinishSaveFailed => 'تعذّر حفظ الحصة. حاول مرة أخرى.';

  @override
  String get workoutFinishSaveAsRoutine => 'حفظ كروتين جديد';

  @override
  String get workoutFinishRoutineExercisesExcluded =>
      'استُبعدت التمارين المحذوفة من الروتين';

  @override
  String get workoutFinishSaveShort => 'حفظ';

  @override
  String get workoutFinishCorrectValues =>
      'صحّح القيم المميزة قبل إنهاء الحصة.';

  @override
  String get workoutFinishNeedsSet =>
      'أكمل جولة رئيسية صالحة واحدة على الأقل لإنهاء الحصة، أو تجاهل الحصة.';

  @override
  String get workoutFinishBack => 'رجوع';

  @override
  String get workoutFinishDate => 'تاريخ البداية';

  @override
  String get workoutFinishDuration => 'مدة الحصة';

  @override
  String get workoutFinishVolume => 'الحجم التدريبي (كجم)';

  @override
  String get workoutFinishReps => 'التكرارات المكتملة';

  @override
  String get workoutFinishMainSets => 'الجولات الرئيسية';

  @override
  String get workoutFinishCardioDuration => 'مدة الكارديو';

  @override
  String get workoutFinishCardioDistance => 'مسافة الكارديو (كم)';

  @override
  String get workoutFinishRemoveIncomplete => 'حذف الجولات غير المكتملة';

  @override
  String workoutFinishIncompleteCounts(int mainSets, int drops) {
    final intl.NumberFormat mainSetsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String mainSetsString = mainSetsNumberFormat.format(mainSets);
    final intl.NumberFormat dropsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String dropsString = dropsNumberFormat.format(drops);

    return 'الجولات الرئيسية: $mainSetsString · الدروب سيت: $dropsString';
  }

  @override
  String get durationHours => 'الساعات';

  @override
  String get workoutFinishDay => 'اليوم';

  @override
  String get workoutFinishMonth => 'الشهر';

  @override
  String get workoutFinishYear => 'السنة';

  @override
  String workoutFinishOutOf(int total) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'من $totalString';
  }

  @override
  String get workoutFinishSourceRoutine => 'تحديث الروتين المصدر';

  @override
  String get workoutFinishUpdateRoutineValues => 'تحديث قيم الجولات';

  @override
  String get workoutFinishUpdateRoutineValuesDescription =>
      'ينقل قيم الأداء من الجولات وDrops الأصلية المكتملة.';

  @override
  String get workoutFinishUpdateRoutinePlan => 'تحديث خطة الروتين';

  @override
  String get workoutFinishUpdateRoutinePlanDescription =>
      'ينقل تغييرات التمارين والجولات وDrops وروابط Superset، ويضيف الجولات وDrops الجديدة المكتملة.';

  @override
  String get workoutFinishRoutineNoChanges =>
      'لا توجد تغييرات ينقلها هذا الخيار.';

  @override
  String get routineLockedByWorkout =>
      'أنه الحصة النشطة أو تجاهلها لتتمكن من تعديل هذا الروتين أو حذفه.';
}
