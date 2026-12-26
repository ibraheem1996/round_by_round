// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_session_exercise.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WorkoutSessionExercise {

 String get id; String get exerciseId; String get nameAr; String get nameEn; ExerciseTrackingType get trackingType; ExerciseGroup get exerciseGroup; String? get primaryMuscle; String? get imageRef; String? get note; String? get performanceNote; int? get supersetId; List<WorkoutSet> get sets; bool get autoFillEnabled;
/// Create a copy of WorkoutSessionExercise
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutSessionExerciseCopyWith<WorkoutSessionExercise> get copyWith => _$WorkoutSessionExerciseCopyWithImpl<WorkoutSessionExercise>(this as WorkoutSessionExercise, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WorkoutSessionExercise;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutSessionExercise&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.exerciseId, _this.exerciseId) || other.exerciseId == _this.exerciseId)&&(identical(other.nameAr, _this.nameAr) || other.nameAr == _this.nameAr)&&(identical(other.nameEn, _this.nameEn) || other.nameEn == _this.nameEn)&&(identical(other.trackingType, _this.trackingType) || other.trackingType == _this.trackingType)&&(identical(other.exerciseGroup, _this.exerciseGroup) || other.exerciseGroup == _this.exerciseGroup)&&(identical(other.primaryMuscle, _this.primaryMuscle) || other.primaryMuscle == _this.primaryMuscle)&&(identical(other.imageRef, _this.imageRef) || other.imageRef == _this.imageRef)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.performanceNote, _this.performanceNote) || other.performanceNote == _this.performanceNote)&&(identical(other.supersetId, _this.supersetId) || other.supersetId == _this.supersetId)&&const DeepCollectionEquality().equals(other.sets, _this.sets)&&(identical(other.autoFillEnabled, _this.autoFillEnabled) || other.autoFillEnabled == _this.autoFillEnabled));
}


@override
int get hashCode {
  final _this = this as WorkoutSessionExercise;
  return Object.hash(runtimeType,_this.id,_this.exerciseId,_this.nameAr,_this.nameEn,_this.trackingType,_this.exerciseGroup,_this.primaryMuscle,_this.imageRef,_this.note,_this.performanceNote,_this.supersetId,const DeepCollectionEquality().hash(_this.sets),_this.autoFillEnabled);
}

@override
String toString() {
  final _this = this as WorkoutSessionExercise;
  return 'WorkoutSessionExercise(id: ${_this.id}, exerciseId: ${_this.exerciseId}, nameAr: ${_this.nameAr}, nameEn: ${_this.nameEn}, trackingType: ${_this.trackingType}, exerciseGroup: ${_this.exerciseGroup}, primaryMuscle: ${_this.primaryMuscle}, imageRef: ${_this.imageRef}, note: ${_this.note}, performanceNote: ${_this.performanceNote}, supersetId: ${_this.supersetId}, sets: ${_this.sets}, autoFillEnabled: ${_this.autoFillEnabled})';
}


}

/// @nodoc
abstract mixin class $WorkoutSessionExerciseCopyWith<$Res>  {
  factory $WorkoutSessionExerciseCopyWith(WorkoutSessionExercise value, $Res Function(WorkoutSessionExercise) _then) = _$WorkoutSessionExerciseCopyWithImpl;
@useResult
$Res call({
 String id, String exerciseId, String nameAr, String nameEn, ExerciseTrackingType trackingType, ExerciseGroup exerciseGroup, String? primaryMuscle, String? imageRef, String? note, String? performanceNote, int? supersetId, List<WorkoutSet> sets, bool autoFillEnabled
});




}
/// @nodoc
class _$WorkoutSessionExerciseCopyWithImpl<$Res>
    implements $WorkoutSessionExerciseCopyWith<$Res> {
  _$WorkoutSessionExerciseCopyWithImpl(this._self, this._then);

  final WorkoutSessionExercise _self;
  final $Res Function(WorkoutSessionExercise) _then;

/// Create a copy of WorkoutSessionExercise
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? exerciseId = null,Object? nameAr = null,Object? nameEn = null,Object? trackingType = null,Object? exerciseGroup = null,Object? primaryMuscle = freezed,Object? imageRef = freezed,Object? note = freezed,Object? performanceNote = freezed,Object? supersetId = freezed,Object? sets = null,Object? autoFillEnabled = null,}) {
  return _then(WorkoutSessionExercise(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,trackingType: null == trackingType ? _self.trackingType : trackingType // ignore: cast_nullable_to_non_nullable
as ExerciseTrackingType,exerciseGroup: null == exerciseGroup ? _self.exerciseGroup : exerciseGroup // ignore: cast_nullable_to_non_nullable
as ExerciseGroup,primaryMuscle: freezed == primaryMuscle ? _self.primaryMuscle : primaryMuscle // ignore: cast_nullable_to_non_nullable
as String?,imageRef: freezed == imageRef ? _self.imageRef : imageRef // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,performanceNote: freezed == performanceNote ? _self.performanceNote : performanceNote // ignore: cast_nullable_to_non_nullable
as String?,supersetId: freezed == supersetId ? _self.supersetId : supersetId // ignore: cast_nullable_to_non_nullable
as int?,sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as List<WorkoutSet>,autoFillEnabled: null == autoFillEnabled ? _self.autoFillEnabled : autoFillEnabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutSessionExercise].
extension WorkoutSessionExercisePatterns on WorkoutSessionExercise {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutSessionExercise value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutSessionExercise() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutSessionExercise value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutSessionExercise():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutSessionExercise value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutSessionExercise() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String exerciseId,  String nameAr,  String nameEn,  ExerciseTrackingType trackingType,  ExerciseGroup exerciseGroup,  String? primaryMuscle,  String? imageRef,  String? note,  String? performanceNote,  int? supersetId,  List<WorkoutSet> sets,  bool autoFillEnabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutSessionExercise() when $default != null:
return $default(_that.id,_that.exerciseId,_that.nameAr,_that.nameEn,_that.trackingType,_that.exerciseGroup,_that.primaryMuscle,_that.imageRef,_that.note,_that.performanceNote,_that.supersetId,_that.sets,_that.autoFillEnabled);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String exerciseId,  String nameAr,  String nameEn,  ExerciseTrackingType trackingType,  ExerciseGroup exerciseGroup,  String? primaryMuscle,  String? imageRef,  String? note,  String? performanceNote,  int? supersetId,  List<WorkoutSet> sets,  bool autoFillEnabled)  $default,) {final _that = this;
switch (_that) {
case _WorkoutSessionExercise():
return $default(_that.id,_that.exerciseId,_that.nameAr,_that.nameEn,_that.trackingType,_that.exerciseGroup,_that.primaryMuscle,_that.imageRef,_that.note,_that.performanceNote,_that.supersetId,_that.sets,_that.autoFillEnabled);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String exerciseId,  String nameAr,  String nameEn,  ExerciseTrackingType trackingType,  ExerciseGroup exerciseGroup,  String? primaryMuscle,  String? imageRef,  String? note,  String? performanceNote,  int? supersetId,  List<WorkoutSet> sets,  bool autoFillEnabled)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutSessionExercise() when $default != null:
return $default(_that.id,_that.exerciseId,_that.nameAr,_that.nameEn,_that.trackingType,_that.exerciseGroup,_that.primaryMuscle,_that.imageRef,_that.note,_that.performanceNote,_that.supersetId,_that.sets,_that.autoFillEnabled);case _:
  return null;

}
}

}

/// @nodoc


class _WorkoutSessionExercise extends WorkoutSessionExercise {
  const _WorkoutSessionExercise({required this.id, required this.exerciseId, required this.nameAr, required this.nameEn, required this.trackingType, required this.exerciseGroup, this.primaryMuscle, this.imageRef, this.note, this.performanceNote, this.supersetId,  List<WorkoutSet> sets = const [], this.autoFillEnabled = true}): _sets = sets,super._();
  

@override final  String id;
@override final  String exerciseId;
@override final  String nameAr;
@override final  String nameEn;
@override final  ExerciseTrackingType trackingType;
@override final  ExerciseGroup exerciseGroup;
@override final  String? primaryMuscle;
@override final  String? imageRef;
@override final  String? note;
@override final  String? performanceNote;
@override final  int? supersetId;
 final  List<WorkoutSet> _sets;
@override@JsonKey() List<WorkoutSet> get sets {
  if (_sets is EqualUnmodifiableListView) return _sets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sets);
}

@override@JsonKey() final  bool autoFillEnabled;

/// Create a copy of WorkoutSessionExercise
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutSessionExerciseCopyWith<_WorkoutSessionExercise> get copyWith => __$WorkoutSessionExerciseCopyWithImpl<_WorkoutSessionExercise>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutSessionExercise&&(identical(other.id, id) || other.id == id)&&(identical(other.exerciseId, exerciseId) || other.exerciseId == exerciseId)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.nameEn, nameEn) || other.nameEn == nameEn)&&(identical(other.trackingType, trackingType) || other.trackingType == trackingType)&&(identical(other.exerciseGroup, exerciseGroup) || other.exerciseGroup == exerciseGroup)&&(identical(other.primaryMuscle, primaryMuscle) || other.primaryMuscle == primaryMuscle)&&(identical(other.imageRef, imageRef) || other.imageRef == imageRef)&&(identical(other.note, note) || other.note == note)&&(identical(other.performanceNote, performanceNote) || other.performanceNote == performanceNote)&&(identical(other.supersetId, supersetId) || other.supersetId == supersetId)&&const DeepCollectionEquality().equals(other.sets, _sets)&&(identical(other.autoFillEnabled, autoFillEnabled) || other.autoFillEnabled == autoFillEnabled));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,exerciseId,nameAr,nameEn,trackingType,exerciseGroup,primaryMuscle,imageRef,note,performanceNote,supersetId,const DeepCollectionEquality().hash(_sets),autoFillEnabled);
}

@override
String toString() {
    return 'WorkoutSessionExercise(id: $id, exerciseId: $exerciseId, nameAr: $nameAr, nameEn: $nameEn, trackingType: $trackingType, exerciseGroup: $exerciseGroup, primaryMuscle: $primaryMuscle, imageRef: $imageRef, note: $note, performanceNote: $performanceNote, supersetId: $supersetId, sets: $sets, autoFillEnabled: $autoFillEnabled)';
}


}

/// @nodoc
abstract mixin class _$WorkoutSessionExerciseCopyWith<$Res> implements $WorkoutSessionExerciseCopyWith<$Res> {
  factory _$WorkoutSessionExerciseCopyWith(_WorkoutSessionExercise value, $Res Function(_WorkoutSessionExercise) _then) = __$WorkoutSessionExerciseCopyWithImpl;
@override @useResult
$Res call({
 String id, String exerciseId, String nameAr, String nameEn, ExerciseTrackingType trackingType, ExerciseGroup exerciseGroup, String? primaryMuscle, String? imageRef, String? note, String? performanceNote, int? supersetId, List<WorkoutSet> sets, bool autoFillEnabled
});




}
/// @nodoc
class __$WorkoutSessionExerciseCopyWithImpl<$Res>
    implements _$WorkoutSessionExerciseCopyWith<$Res> {
  __$WorkoutSessionExerciseCopyWithImpl(this._self, this._then);

  final _WorkoutSessionExercise _self;
  final $Res Function(_WorkoutSessionExercise) _then;

/// Create a copy of WorkoutSessionExercise
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? exerciseId = null,Object? nameAr = null,Object? nameEn = null,Object? trackingType = null,Object? exerciseGroup = null,Object? primaryMuscle = freezed,Object? imageRef = freezed,Object? note = freezed,Object? performanceNote = freezed,Object? supersetId = freezed,Object? sets = null,Object? autoFillEnabled = null,}) {
  return _then(_WorkoutSessionExercise(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,trackingType: null == trackingType ? _self.trackingType : trackingType // ignore: cast_nullable_to_non_nullable
as ExerciseTrackingType,exerciseGroup: null == exerciseGroup ? _self.exerciseGroup : exerciseGroup // ignore: cast_nullable_to_non_nullable
as ExerciseGroup,primaryMuscle: freezed == primaryMuscle ? _self.primaryMuscle : primaryMuscle // ignore: cast_nullable_to_non_nullable
as String?,imageRef: freezed == imageRef ? _self.imageRef : imageRef // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,performanceNote: freezed == performanceNote ? _self.performanceNote : performanceNote // ignore: cast_nullable_to_non_nullable
as String?,supersetId: freezed == supersetId ? _self.supersetId : supersetId // ignore: cast_nullable_to_non_nullable
as int?,sets: null == sets ? _self._sets : sets // ignore: cast_nullable_to_non_nullable
as List<WorkoutSet>,autoFillEnabled: null == autoFillEnabled ? _self.autoFillEnabled : autoFillEnabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
