// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WorkoutSession {

 String get id; String get name; WorkoutStatus get status; WorkoutSource get source; String? get sourceId; DateTime get startedAt; double get bodyWeightKg; DateTime? get finishedAt; DateTime get timerStartedAt; Duration? get pausedDuration; List<WorkoutSessionExercise> get exercises;
/// Create a copy of WorkoutSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutSessionCopyWith<WorkoutSession> get copyWith => _$WorkoutSessionCopyWithImpl<WorkoutSession>(this as WorkoutSession, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WorkoutSession;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutSession&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.sourceId, _this.sourceId) || other.sourceId == _this.sourceId)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.bodyWeightKg, _this.bodyWeightKg) || other.bodyWeightKg == _this.bodyWeightKg)&&(identical(other.finishedAt, _this.finishedAt) || other.finishedAt == _this.finishedAt)&&(identical(other.timerStartedAt, _this.timerStartedAt) || other.timerStartedAt == _this.timerStartedAt)&&(identical(other.pausedDuration, _this.pausedDuration) || other.pausedDuration == _this.pausedDuration)&&const DeepCollectionEquality().equals(other.exercises, _this.exercises));
}


@override
int get hashCode {
  final _this = this as WorkoutSession;
  return Object.hash(runtimeType,_this.id,_this.name,_this.status,_this.source,_this.sourceId,_this.startedAt,_this.bodyWeightKg,_this.finishedAt,_this.timerStartedAt,_this.pausedDuration,const DeepCollectionEquality().hash(_this.exercises));
}

@override
String toString() {
  final _this = this as WorkoutSession;
  return 'WorkoutSession(id: ${_this.id}, name: ${_this.name}, status: ${_this.status}, source: ${_this.source}, sourceId: ${_this.sourceId}, startedAt: ${_this.startedAt}, bodyWeightKg: ${_this.bodyWeightKg}, finishedAt: ${_this.finishedAt}, timerStartedAt: ${_this.timerStartedAt}, pausedDuration: ${_this.pausedDuration}, exercises: ${_this.exercises})';
}


}

/// @nodoc
abstract mixin class $WorkoutSessionCopyWith<$Res>  {
  factory $WorkoutSessionCopyWith(WorkoutSession value, $Res Function(WorkoutSession) _then) = _$WorkoutSessionCopyWithImpl;
@useResult
$Res call({
 String id, String name, WorkoutStatus status, WorkoutSource source, String? sourceId, DateTime startedAt, double bodyWeightKg, DateTime? finishedAt, DateTime timerStartedAt, Duration? pausedDuration, List<WorkoutSessionExercise> exercises
});




}
/// @nodoc
class _$WorkoutSessionCopyWithImpl<$Res>
    implements $WorkoutSessionCopyWith<$Res> {
  _$WorkoutSessionCopyWithImpl(this._self, this._then);

  final WorkoutSession _self;
  final $Res Function(WorkoutSession) _then;

/// Create a copy of WorkoutSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? source = null,Object? sourceId = freezed,Object? startedAt = null,Object? bodyWeightKg = null,Object? finishedAt = freezed,Object? timerStartedAt = null,Object? pausedDuration = freezed,Object? exercises = null,}) {
  return _then(WorkoutSession(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkoutStatus,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as WorkoutSource,sourceId: freezed == sourceId ? _self.sourceId : sourceId // ignore: cast_nullable_to_non_nullable
as String?,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,bodyWeightKg: null == bodyWeightKg ? _self.bodyWeightKg : bodyWeightKg // ignore: cast_nullable_to_non_nullable
as double,finishedAt: freezed == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,timerStartedAt: null == timerStartedAt ? _self.timerStartedAt : timerStartedAt // ignore: cast_nullable_to_non_nullable
as DateTime,pausedDuration: freezed == pausedDuration ? _self.pausedDuration : pausedDuration // ignore: cast_nullable_to_non_nullable
as Duration?,exercises: null == exercises ? _self.exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<WorkoutSessionExercise>,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutSession].
extension WorkoutSessionPatterns on WorkoutSession {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutSession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutSession() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutSession value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutSession():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutSession value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutSession() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  WorkoutStatus status,  WorkoutSource source,  String? sourceId,  DateTime startedAt,  double bodyWeightKg,  DateTime? finishedAt,  DateTime timerStartedAt,  Duration? pausedDuration,  List<WorkoutSessionExercise> exercises)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutSession() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.source,_that.sourceId,_that.startedAt,_that.bodyWeightKg,_that.finishedAt,_that.timerStartedAt,_that.pausedDuration,_that.exercises);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  WorkoutStatus status,  WorkoutSource source,  String? sourceId,  DateTime startedAt,  double bodyWeightKg,  DateTime? finishedAt,  DateTime timerStartedAt,  Duration? pausedDuration,  List<WorkoutSessionExercise> exercises)  $default,) {final _that = this;
switch (_that) {
case _WorkoutSession():
return $default(_that.id,_that.name,_that.status,_that.source,_that.sourceId,_that.startedAt,_that.bodyWeightKg,_that.finishedAt,_that.timerStartedAt,_that.pausedDuration,_that.exercises);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  WorkoutStatus status,  WorkoutSource source,  String? sourceId,  DateTime startedAt,  double bodyWeightKg,  DateTime? finishedAt,  DateTime timerStartedAt,  Duration? pausedDuration,  List<WorkoutSessionExercise> exercises)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutSession() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.source,_that.sourceId,_that.startedAt,_that.bodyWeightKg,_that.finishedAt,_that.timerStartedAt,_that.pausedDuration,_that.exercises);case _:
  return null;

}
}

}

/// @nodoc


class _WorkoutSession extends WorkoutSession {
  const _WorkoutSession({required this.id, required this.name, required this.status, required this.source, this.sourceId, required this.startedAt, required this.bodyWeightKg, this.finishedAt, required this.timerStartedAt, this.pausedDuration,  List<WorkoutSessionExercise> exercises = const []}): _exercises = exercises,super._();
  

@override final  String id;
@override final  String name;
@override final  WorkoutStatus status;
@override final  WorkoutSource source;
@override final  String? sourceId;
@override final  DateTime startedAt;
@override final  double bodyWeightKg;
@override final  DateTime? finishedAt;
@override final  DateTime timerStartedAt;
@override final  Duration? pausedDuration;
 final  List<WorkoutSessionExercise> _exercises;
@override@JsonKey() List<WorkoutSessionExercise> get exercises {
  if (_exercises is EqualUnmodifiableListView) return _exercises;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exercises);
}


/// Create a copy of WorkoutSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutSessionCopyWith<_WorkoutSession> get copyWith => __$WorkoutSessionCopyWithImpl<_WorkoutSession>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutSession&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.source, source) || other.source == source)&&(identical(other.sourceId, sourceId) || other.sourceId == sourceId)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.bodyWeightKg, bodyWeightKg) || other.bodyWeightKg == bodyWeightKg)&&(identical(other.finishedAt, finishedAt) || other.finishedAt == finishedAt)&&(identical(other.timerStartedAt, timerStartedAt) || other.timerStartedAt == timerStartedAt)&&(identical(other.pausedDuration, pausedDuration) || other.pausedDuration == pausedDuration)&&const DeepCollectionEquality().equals(other.exercises, _exercises));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,status,source,sourceId,startedAt,bodyWeightKg,finishedAt,timerStartedAt,pausedDuration,const DeepCollectionEquality().hash(_exercises));
}

@override
String toString() {
    return 'WorkoutSession(id: $id, name: $name, status: $status, source: $source, sourceId: $sourceId, startedAt: $startedAt, bodyWeightKg: $bodyWeightKg, finishedAt: $finishedAt, timerStartedAt: $timerStartedAt, pausedDuration: $pausedDuration, exercises: $exercises)';
}


}

/// @nodoc
abstract mixin class _$WorkoutSessionCopyWith<$Res> implements $WorkoutSessionCopyWith<$Res> {
  factory _$WorkoutSessionCopyWith(_WorkoutSession value, $Res Function(_WorkoutSession) _then) = __$WorkoutSessionCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, WorkoutStatus status, WorkoutSource source, String? sourceId, DateTime startedAt, double bodyWeightKg, DateTime? finishedAt, DateTime timerStartedAt, Duration? pausedDuration, List<WorkoutSessionExercise> exercises
});




}
/// @nodoc
class __$WorkoutSessionCopyWithImpl<$Res>
    implements _$WorkoutSessionCopyWith<$Res> {
  __$WorkoutSessionCopyWithImpl(this._self, this._then);

  final _WorkoutSession _self;
  final $Res Function(_WorkoutSession) _then;

/// Create a copy of WorkoutSession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? source = null,Object? sourceId = freezed,Object? startedAt = null,Object? bodyWeightKg = null,Object? finishedAt = freezed,Object? timerStartedAt = null,Object? pausedDuration = freezed,Object? exercises = null,}) {
  return _then(_WorkoutSession(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkoutStatus,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as WorkoutSource,sourceId: freezed == sourceId ? _self.sourceId : sourceId // ignore: cast_nullable_to_non_nullable
as String?,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,bodyWeightKg: null == bodyWeightKg ? _self.bodyWeightKg : bodyWeightKg // ignore: cast_nullable_to_non_nullable
as double,finishedAt: freezed == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,timerStartedAt: null == timerStartedAt ? _self.timerStartedAt : timerStartedAt // ignore: cast_nullable_to_non_nullable
as DateTime,pausedDuration: freezed == pausedDuration ? _self.pausedDuration : pausedDuration // ignore: cast_nullable_to_non_nullable
as Duration?,exercises: null == exercises ? _self._exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<WorkoutSessionExercise>,
  ));
}


}

// dart format on
