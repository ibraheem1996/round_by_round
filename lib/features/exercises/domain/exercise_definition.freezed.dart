// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'exercise_definition.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExerciseDefinition {

 String get exerciseId; ExerciseSource get source; String? get nameAr; String? get nameEn; String? get customName; String? get note; DateTime? get createdAt; List<String> get aliases; ExerciseActivity get activity; ExerciseTrackingType get trackingType; ExerciseGroup get group; String? get primaryMuscle; Equipment? get equipment; String? get imageRef; int get sortOrder;
/// Create a copy of ExerciseDefinition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExerciseDefinitionCopyWith<ExerciseDefinition> get copyWith => _$ExerciseDefinitionCopyWithImpl<ExerciseDefinition>(this as ExerciseDefinition, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExerciseDefinition;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExerciseDefinition&&(identical(other.exerciseId, _this.exerciseId) || other.exerciseId == _this.exerciseId)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.nameAr, _this.nameAr) || other.nameAr == _this.nameAr)&&(identical(other.nameEn, _this.nameEn) || other.nameEn == _this.nameEn)&&(identical(other.customName, _this.customName) || other.customName == _this.customName)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.aliases, _this.aliases)&&(identical(other.activity, _this.activity) || other.activity == _this.activity)&&(identical(other.trackingType, _this.trackingType) || other.trackingType == _this.trackingType)&&(identical(other.group, _this.group) || other.group == _this.group)&&(identical(other.primaryMuscle, _this.primaryMuscle) || other.primaryMuscle == _this.primaryMuscle)&&(identical(other.equipment, _this.equipment) || other.equipment == _this.equipment)&&(identical(other.imageRef, _this.imageRef) || other.imageRef == _this.imageRef)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder));
}


@override
int get hashCode {
  final _this = this as ExerciseDefinition;
  return Object.hash(runtimeType,_this.exerciseId,_this.source,_this.nameAr,_this.nameEn,_this.customName,_this.note,_this.createdAt,const DeepCollectionEquality().hash(_this.aliases),_this.activity,_this.trackingType,_this.group,_this.primaryMuscle,_this.equipment,_this.imageRef,_this.sortOrder);
}

@override
String toString() {
  final _this = this as ExerciseDefinition;
  return 'ExerciseDefinition(exerciseId: ${_this.exerciseId}, source: ${_this.source}, nameAr: ${_this.nameAr}, nameEn: ${_this.nameEn}, customName: ${_this.customName}, note: ${_this.note}, createdAt: ${_this.createdAt}, aliases: ${_this.aliases}, activity: ${_this.activity}, trackingType: ${_this.trackingType}, group: ${_this.group}, primaryMuscle: ${_this.primaryMuscle}, equipment: ${_this.equipment}, imageRef: ${_this.imageRef}, sortOrder: ${_this.sortOrder})';
}


}

/// @nodoc
abstract mixin class $ExerciseDefinitionCopyWith<$Res>  {
  factory $ExerciseDefinitionCopyWith(ExerciseDefinition value, $Res Function(ExerciseDefinition) _then) = _$ExerciseDefinitionCopyWithImpl;
@useResult
$Res call({
 String exerciseId, ExerciseSource source, String? nameAr, String? nameEn, String? customName, String? note, DateTime? createdAt, List<String> aliases, ExerciseActivity activity, ExerciseTrackingType trackingType, ExerciseGroup group, String? primaryMuscle, Equipment? equipment, String? imageRef, int sortOrder
});




}
/// @nodoc
class _$ExerciseDefinitionCopyWithImpl<$Res>
    implements $ExerciseDefinitionCopyWith<$Res> {
  _$ExerciseDefinitionCopyWithImpl(this._self, this._then);

  final ExerciseDefinition _self;
  final $Res Function(ExerciseDefinition) _then;

/// Create a copy of ExerciseDefinition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? exerciseId = null,Object? source = null,Object? nameAr = freezed,Object? nameEn = freezed,Object? customName = freezed,Object? note = freezed,Object? createdAt = freezed,Object? aliases = null,Object? activity = null,Object? trackingType = null,Object? group = null,Object? primaryMuscle = freezed,Object? equipment = freezed,Object? imageRef = freezed,Object? sortOrder = null,}) {
  return _then(ExerciseDefinition(
exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as ExerciseSource,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,nameEn: freezed == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String?,customName: freezed == customName ? _self.customName : customName // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,aliases: null == aliases ? _self.aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<String>,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as ExerciseActivity,trackingType: null == trackingType ? _self.trackingType : trackingType // ignore: cast_nullable_to_non_nullable
as ExerciseTrackingType,group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as ExerciseGroup,primaryMuscle: freezed == primaryMuscle ? _self.primaryMuscle : primaryMuscle // ignore: cast_nullable_to_non_nullable
as String?,equipment: freezed == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as Equipment?,imageRef: freezed == imageRef ? _self.imageRef : imageRef // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ExerciseDefinition].
extension ExerciseDefinitionPatterns on ExerciseDefinition {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExerciseDefinition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExerciseDefinition() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExerciseDefinition value)  $default,){
final _that = this;
switch (_that) {
case _ExerciseDefinition():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExerciseDefinition value)?  $default,){
final _that = this;
switch (_that) {
case _ExerciseDefinition() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String exerciseId,  ExerciseSource source,  String? nameAr,  String? nameEn,  String? customName,  String? note,  DateTime? createdAt,  List<String> aliases,  ExerciseActivity activity,  ExerciseTrackingType trackingType,  ExerciseGroup group,  String? primaryMuscle,  Equipment? equipment,  String? imageRef,  int sortOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExerciseDefinition() when $default != null:
return $default(_that.exerciseId,_that.source,_that.nameAr,_that.nameEn,_that.customName,_that.note,_that.createdAt,_that.aliases,_that.activity,_that.trackingType,_that.group,_that.primaryMuscle,_that.equipment,_that.imageRef,_that.sortOrder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String exerciseId,  ExerciseSource source,  String? nameAr,  String? nameEn,  String? customName,  String? note,  DateTime? createdAt,  List<String> aliases,  ExerciseActivity activity,  ExerciseTrackingType trackingType,  ExerciseGroup group,  String? primaryMuscle,  Equipment? equipment,  String? imageRef,  int sortOrder)  $default,) {final _that = this;
switch (_that) {
case _ExerciseDefinition():
return $default(_that.exerciseId,_that.source,_that.nameAr,_that.nameEn,_that.customName,_that.note,_that.createdAt,_that.aliases,_that.activity,_that.trackingType,_that.group,_that.primaryMuscle,_that.equipment,_that.imageRef,_that.sortOrder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String exerciseId,  ExerciseSource source,  String? nameAr,  String? nameEn,  String? customName,  String? note,  DateTime? createdAt,  List<String> aliases,  ExerciseActivity activity,  ExerciseTrackingType trackingType,  ExerciseGroup group,  String? primaryMuscle,  Equipment? equipment,  String? imageRef,  int sortOrder)?  $default,) {final _that = this;
switch (_that) {
case _ExerciseDefinition() when $default != null:
return $default(_that.exerciseId,_that.source,_that.nameAr,_that.nameEn,_that.customName,_that.note,_that.createdAt,_that.aliases,_that.activity,_that.trackingType,_that.group,_that.primaryMuscle,_that.equipment,_that.imageRef,_that.sortOrder);case _:
  return null;

}
}

}

/// @nodoc


class _ExerciseDefinition extends ExerciseDefinition {
  const _ExerciseDefinition({required this.exerciseId, required this.source, this.nameAr, this.nameEn, this.customName, this.note, this.createdAt, required  List<String> aliases, required this.activity, required this.trackingType, required this.group, this.primaryMuscle, this.equipment, this.imageRef, required this.sortOrder}): _aliases = aliases,super._();
  

@override final  String exerciseId;
@override final  ExerciseSource source;
@override final  String? nameAr;
@override final  String? nameEn;
@override final  String? customName;
@override final  String? note;
@override final  DateTime? createdAt;
 final  List<String> _aliases;
@override List<String> get aliases {
  if (_aliases is EqualUnmodifiableListView) return _aliases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_aliases);
}

@override final  ExerciseActivity activity;
@override final  ExerciseTrackingType trackingType;
@override final  ExerciseGroup group;
@override final  String? primaryMuscle;
@override final  Equipment? equipment;
@override final  String? imageRef;
@override final  int sortOrder;

/// Create a copy of ExerciseDefinition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExerciseDefinitionCopyWith<_ExerciseDefinition> get copyWith => __$ExerciseDefinitionCopyWithImpl<_ExerciseDefinition>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExerciseDefinition&&(identical(other.exerciseId, exerciseId) || other.exerciseId == exerciseId)&&(identical(other.source, source) || other.source == source)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.nameEn, nameEn) || other.nameEn == nameEn)&&(identical(other.customName, customName) || other.customName == customName)&&(identical(other.note, note) || other.note == note)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other.aliases, _aliases)&&(identical(other.activity, activity) || other.activity == activity)&&(identical(other.trackingType, trackingType) || other.trackingType == trackingType)&&(identical(other.group, group) || other.group == group)&&(identical(other.primaryMuscle, primaryMuscle) || other.primaryMuscle == primaryMuscle)&&(identical(other.equipment, equipment) || other.equipment == equipment)&&(identical(other.imageRef, imageRef) || other.imageRef == imageRef)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}


@override
int get hashCode {
    return Object.hash(runtimeType,exerciseId,source,nameAr,nameEn,customName,note,createdAt,const DeepCollectionEquality().hash(_aliases),activity,trackingType,group,primaryMuscle,equipment,imageRef,sortOrder);
}

@override
String toString() {
    return 'ExerciseDefinition(exerciseId: $exerciseId, source: $source, nameAr: $nameAr, nameEn: $nameEn, customName: $customName, note: $note, createdAt: $createdAt, aliases: $aliases, activity: $activity, trackingType: $trackingType, group: $group, primaryMuscle: $primaryMuscle, equipment: $equipment, imageRef: $imageRef, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$ExerciseDefinitionCopyWith<$Res> implements $ExerciseDefinitionCopyWith<$Res> {
  factory _$ExerciseDefinitionCopyWith(_ExerciseDefinition value, $Res Function(_ExerciseDefinition) _then) = __$ExerciseDefinitionCopyWithImpl;
@override @useResult
$Res call({
 String exerciseId, ExerciseSource source, String? nameAr, String? nameEn, String? customName, String? note, DateTime? createdAt, List<String> aliases, ExerciseActivity activity, ExerciseTrackingType trackingType, ExerciseGroup group, String? primaryMuscle, Equipment? equipment, String? imageRef, int sortOrder
});




}
/// @nodoc
class __$ExerciseDefinitionCopyWithImpl<$Res>
    implements _$ExerciseDefinitionCopyWith<$Res> {
  __$ExerciseDefinitionCopyWithImpl(this._self, this._then);

  final _ExerciseDefinition _self;
  final $Res Function(_ExerciseDefinition) _then;

/// Create a copy of ExerciseDefinition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? exerciseId = null,Object? source = null,Object? nameAr = freezed,Object? nameEn = freezed,Object? customName = freezed,Object? note = freezed,Object? createdAt = freezed,Object? aliases = null,Object? activity = null,Object? trackingType = null,Object? group = null,Object? primaryMuscle = freezed,Object? equipment = freezed,Object? imageRef = freezed,Object? sortOrder = null,}) {
  return _then(_ExerciseDefinition(
exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as ExerciseSource,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,nameEn: freezed == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String?,customName: freezed == customName ? _self.customName : customName // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,aliases: null == aliases ? _self._aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<String>,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as ExerciseActivity,trackingType: null == trackingType ? _self.trackingType : trackingType // ignore: cast_nullable_to_non_nullable
as ExerciseTrackingType,group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as ExerciseGroup,primaryMuscle: freezed == primaryMuscle ? _self.primaryMuscle : primaryMuscle // ignore: cast_nullable_to_non_nullable
as String?,equipment: freezed == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as Equipment?,imageRef: freezed == imageRef ? _self.imageRef : imageRef // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
