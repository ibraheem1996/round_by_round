// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_set.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WorkoutSet {

 String get id; double get weightKg; int get reps; int get durationSeconds; double get distanceMeters; bool get isCompleted; Set<PlannedSetField> get manuallyEditedFields; List<WorkoutDrop> get drops;
/// Create a copy of WorkoutSet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutSetCopyWith<WorkoutSet> get copyWith => _$WorkoutSetCopyWithImpl<WorkoutSet>(this as WorkoutSet, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WorkoutSet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutSet&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.weightKg, _this.weightKg) || other.weightKg == _this.weightKg)&&(identical(other.reps, _this.reps) || other.reps == _this.reps)&&(identical(other.durationSeconds, _this.durationSeconds) || other.durationSeconds == _this.durationSeconds)&&(identical(other.distanceMeters, _this.distanceMeters) || other.distanceMeters == _this.distanceMeters)&&(identical(other.isCompleted, _this.isCompleted) || other.isCompleted == _this.isCompleted)&&const DeepCollectionEquality().equals(other.manuallyEditedFields, _this.manuallyEditedFields)&&const DeepCollectionEquality().equals(other.drops, _this.drops));
}


@override
int get hashCode {
  final _this = this as WorkoutSet;
  return Object.hash(runtimeType,_this.id,_this.weightKg,_this.reps,_this.durationSeconds,_this.distanceMeters,_this.isCompleted,const DeepCollectionEquality().hash(_this.manuallyEditedFields),const DeepCollectionEquality().hash(_this.drops));
}

@override
String toString() {
  final _this = this as WorkoutSet;
  return 'WorkoutSet(id: ${_this.id}, weightKg: ${_this.weightKg}, reps: ${_this.reps}, durationSeconds: ${_this.durationSeconds}, distanceMeters: ${_this.distanceMeters}, isCompleted: ${_this.isCompleted}, manuallyEditedFields: ${_this.manuallyEditedFields}, drops: ${_this.drops})';
}


}

/// @nodoc
abstract mixin class $WorkoutSetCopyWith<$Res>  {
  factory $WorkoutSetCopyWith(WorkoutSet value, $Res Function(WorkoutSet) _then) = _$WorkoutSetCopyWithImpl;
@useResult
$Res call({
 String id, double weightKg, int reps, int durationSeconds, double distanceMeters, bool isCompleted, Set<PlannedSetField> manuallyEditedFields, List<WorkoutDrop> drops
});




}
/// @nodoc
class _$WorkoutSetCopyWithImpl<$Res>
    implements $WorkoutSetCopyWith<$Res> {
  _$WorkoutSetCopyWithImpl(this._self, this._then);

  final WorkoutSet _self;
  final $Res Function(WorkoutSet) _then;

/// Create a copy of WorkoutSet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? weightKg = null,Object? reps = null,Object? durationSeconds = null,Object? distanceMeters = null,Object? isCompleted = null,Object? manuallyEditedFields = null,Object? drops = null,}) {
  return _then(WorkoutSet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,weightKg: null == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,manuallyEditedFields: null == manuallyEditedFields ? _self.manuallyEditedFields : manuallyEditedFields // ignore: cast_nullable_to_non_nullable
as Set<PlannedSetField>,drops: null == drops ? _self.drops : drops // ignore: cast_nullable_to_non_nullable
as List<WorkoutDrop>,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutSet].
extension WorkoutSetPatterns on WorkoutSet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutSet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutSet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutSet value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutSet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutSet value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutSet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  double weightKg,  int reps,  int durationSeconds,  double distanceMeters,  bool isCompleted,  Set<PlannedSetField> manuallyEditedFields,  List<WorkoutDrop> drops)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutSet() when $default != null:
return $default(_that.id,_that.weightKg,_that.reps,_that.durationSeconds,_that.distanceMeters,_that.isCompleted,_that.manuallyEditedFields,_that.drops);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  double weightKg,  int reps,  int durationSeconds,  double distanceMeters,  bool isCompleted,  Set<PlannedSetField> manuallyEditedFields,  List<WorkoutDrop> drops)  $default,) {final _that = this;
switch (_that) {
case _WorkoutSet():
return $default(_that.id,_that.weightKg,_that.reps,_that.durationSeconds,_that.distanceMeters,_that.isCompleted,_that.manuallyEditedFields,_that.drops);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  double weightKg,  int reps,  int durationSeconds,  double distanceMeters,  bool isCompleted,  Set<PlannedSetField> manuallyEditedFields,  List<WorkoutDrop> drops)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutSet() when $default != null:
return $default(_that.id,_that.weightKg,_that.reps,_that.durationSeconds,_that.distanceMeters,_that.isCompleted,_that.manuallyEditedFields,_that.drops);case _:
  return null;

}
}

}

/// @nodoc


class _WorkoutSet extends WorkoutSet {
  const _WorkoutSet({required this.id, this.weightKg = 0, this.reps = 0, this.durationSeconds = 0, this.distanceMeters = 0, this.isCompleted = false,  Set<PlannedSetField> manuallyEditedFields = const {},  List<WorkoutDrop> drops = const []}): _manuallyEditedFields = manuallyEditedFields,_drops = drops,super._();
  

@override final  String id;
@override@JsonKey() final  double weightKg;
@override@JsonKey() final  int reps;
@override@JsonKey() final  int durationSeconds;
@override@JsonKey() final  double distanceMeters;
@override@JsonKey() final  bool isCompleted;
 final  Set<PlannedSetField> _manuallyEditedFields;
@override@JsonKey() Set<PlannedSetField> get manuallyEditedFields {
  if (_manuallyEditedFields is EqualUnmodifiableSetView) return _manuallyEditedFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_manuallyEditedFields);
}

 final  List<WorkoutDrop> _drops;
@override@JsonKey() List<WorkoutDrop> get drops {
  if (_drops is EqualUnmodifiableListView) return _drops;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_drops);
}


/// Create a copy of WorkoutSet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutSetCopyWith<_WorkoutSet> get copyWith => __$WorkoutSetCopyWithImpl<_WorkoutSet>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutSet&&(identical(other.id, id) || other.id == id)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted)&&const DeepCollectionEquality().equals(other.manuallyEditedFields, _manuallyEditedFields)&&const DeepCollectionEquality().equals(other.drops, _drops));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,weightKg,reps,durationSeconds,distanceMeters,isCompleted,const DeepCollectionEquality().hash(_manuallyEditedFields),const DeepCollectionEquality().hash(_drops));
}

@override
String toString() {
    return 'WorkoutSet(id: $id, weightKg: $weightKg, reps: $reps, durationSeconds: $durationSeconds, distanceMeters: $distanceMeters, isCompleted: $isCompleted, manuallyEditedFields: $manuallyEditedFields, drops: $drops)';
}


}

/// @nodoc
abstract mixin class _$WorkoutSetCopyWith<$Res> implements $WorkoutSetCopyWith<$Res> {
  factory _$WorkoutSetCopyWith(_WorkoutSet value, $Res Function(_WorkoutSet) _then) = __$WorkoutSetCopyWithImpl;
@override @useResult
$Res call({
 String id, double weightKg, int reps, int durationSeconds, double distanceMeters, bool isCompleted, Set<PlannedSetField> manuallyEditedFields, List<WorkoutDrop> drops
});




}
/// @nodoc
class __$WorkoutSetCopyWithImpl<$Res>
    implements _$WorkoutSetCopyWith<$Res> {
  __$WorkoutSetCopyWithImpl(this._self, this._then);

  final _WorkoutSet _self;
  final $Res Function(_WorkoutSet) _then;

/// Create a copy of WorkoutSet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? weightKg = null,Object? reps = null,Object? durationSeconds = null,Object? distanceMeters = null,Object? isCompleted = null,Object? manuallyEditedFields = null,Object? drops = null,}) {
  return _then(_WorkoutSet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,weightKg: null == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,manuallyEditedFields: null == manuallyEditedFields ? _self._manuallyEditedFields : manuallyEditedFields // ignore: cast_nullable_to_non_nullable
as Set<PlannedSetField>,drops: null == drops ? _self._drops : drops // ignore: cast_nullable_to_non_nullable
as List<WorkoutDrop>,
  ));
}


}

// dart format on
