// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_drop.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WorkoutDrop {

 String get id; double get weightKg; int get reps; int get durationSeconds; double get distanceMeters; bool get isCompleted;
/// Create a copy of WorkoutDrop
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutDropCopyWith<WorkoutDrop> get copyWith => _$WorkoutDropCopyWithImpl<WorkoutDrop>(this as WorkoutDrop, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WorkoutDrop;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutDrop&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.weightKg, _this.weightKg) || other.weightKg == _this.weightKg)&&(identical(other.reps, _this.reps) || other.reps == _this.reps)&&(identical(other.durationSeconds, _this.durationSeconds) || other.durationSeconds == _this.durationSeconds)&&(identical(other.distanceMeters, _this.distanceMeters) || other.distanceMeters == _this.distanceMeters)&&(identical(other.isCompleted, _this.isCompleted) || other.isCompleted == _this.isCompleted));
}


@override
int get hashCode {
  final _this = this as WorkoutDrop;
  return Object.hash(runtimeType,_this.id,_this.weightKg,_this.reps,_this.durationSeconds,_this.distanceMeters,_this.isCompleted);
}

@override
String toString() {
  final _this = this as WorkoutDrop;
  return 'WorkoutDrop(id: ${_this.id}, weightKg: ${_this.weightKg}, reps: ${_this.reps}, durationSeconds: ${_this.durationSeconds}, distanceMeters: ${_this.distanceMeters}, isCompleted: ${_this.isCompleted})';
}


}

/// @nodoc
abstract mixin class $WorkoutDropCopyWith<$Res>  {
  factory $WorkoutDropCopyWith(WorkoutDrop value, $Res Function(WorkoutDrop) _then) = _$WorkoutDropCopyWithImpl;
@useResult
$Res call({
 String id, double weightKg, int reps, int durationSeconds, double distanceMeters, bool isCompleted
});




}
/// @nodoc
class _$WorkoutDropCopyWithImpl<$Res>
    implements $WorkoutDropCopyWith<$Res> {
  _$WorkoutDropCopyWithImpl(this._self, this._then);

  final WorkoutDrop _self;
  final $Res Function(WorkoutDrop) _then;

/// Create a copy of WorkoutDrop
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? weightKg = null,Object? reps = null,Object? durationSeconds = null,Object? distanceMeters = null,Object? isCompleted = null,}) {
  return _then(WorkoutDrop(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,weightKg: null == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutDrop].
extension WorkoutDropPatterns on WorkoutDrop {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutDrop value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutDrop() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutDrop value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutDrop():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutDrop value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutDrop() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  double weightKg,  int reps,  int durationSeconds,  double distanceMeters,  bool isCompleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutDrop() when $default != null:
return $default(_that.id,_that.weightKg,_that.reps,_that.durationSeconds,_that.distanceMeters,_that.isCompleted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  double weightKg,  int reps,  int durationSeconds,  double distanceMeters,  bool isCompleted)  $default,) {final _that = this;
switch (_that) {
case _WorkoutDrop():
return $default(_that.id,_that.weightKg,_that.reps,_that.durationSeconds,_that.distanceMeters,_that.isCompleted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  double weightKg,  int reps,  int durationSeconds,  double distanceMeters,  bool isCompleted)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutDrop() when $default != null:
return $default(_that.id,_that.weightKg,_that.reps,_that.durationSeconds,_that.distanceMeters,_that.isCompleted);case _:
  return null;

}
}

}

/// @nodoc


class _WorkoutDrop extends WorkoutDrop {
  const _WorkoutDrop({required this.id, this.weightKg = 0, this.reps = 0, this.durationSeconds = 0, this.distanceMeters = 0, this.isCompleted = false}): super._();
  

@override final  String id;
@override@JsonKey() final  double weightKg;
@override@JsonKey() final  int reps;
@override@JsonKey() final  int durationSeconds;
@override@JsonKey() final  double distanceMeters;
@override@JsonKey() final  bool isCompleted;

/// Create a copy of WorkoutDrop
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutDropCopyWith<_WorkoutDrop> get copyWith => __$WorkoutDropCopyWithImpl<_WorkoutDrop>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutDrop&&(identical(other.id, id) || other.id == id)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,weightKg,reps,durationSeconds,distanceMeters,isCompleted);
}

@override
String toString() {
    return 'WorkoutDrop(id: $id, weightKg: $weightKg, reps: $reps, durationSeconds: $durationSeconds, distanceMeters: $distanceMeters, isCompleted: $isCompleted)';
}


}

/// @nodoc
abstract mixin class _$WorkoutDropCopyWith<$Res> implements $WorkoutDropCopyWith<$Res> {
  factory _$WorkoutDropCopyWith(_WorkoutDrop value, $Res Function(_WorkoutDrop) _then) = __$WorkoutDropCopyWithImpl;
@override @useResult
$Res call({
 String id, double weightKg, int reps, int durationSeconds, double distanceMeters, bool isCompleted
});




}
/// @nodoc
class __$WorkoutDropCopyWithImpl<$Res>
    implements _$WorkoutDropCopyWith<$Res> {
  __$WorkoutDropCopyWithImpl(this._self, this._then);

  final _WorkoutDrop _self;
  final $Res Function(_WorkoutDrop) _then;

/// Create a copy of WorkoutDrop
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? weightKg = null,Object? reps = null,Object? durationSeconds = null,Object? distanceMeters = null,Object? isCompleted = null,}) {
  return _then(_WorkoutDrop(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,weightKg: null == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
