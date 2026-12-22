// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'active_workout_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ActiveWorkoutState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ActiveWorkoutState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ActiveWorkoutState()';
}


}

/// @nodoc
class $ActiveWorkoutStateCopyWith<$Res>  {
$ActiveWorkoutStateCopyWith(ActiveWorkoutState _, $Res Function(ActiveWorkoutState) __);
}


/// Adds pattern-matching-related methods to [ActiveWorkoutState].
extension ActiveWorkoutStatePatterns on ActiveWorkoutState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( WorkoutLoading value)?  loading,TResult Function( WorkoutLoadFailed value)?  loadFailed,TResult Function( WorkoutReady value)?  ready,required TResult orElse(),}){
final _that = this;
switch (_that) {
case WorkoutLoading() when loading != null:
return loading(_that);case WorkoutLoadFailed() when loadFailed != null:
return loadFailed(_that);case WorkoutReady() when ready != null:
return ready(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( WorkoutLoading value)  loading,required TResult Function( WorkoutLoadFailed value)  loadFailed,required TResult Function( WorkoutReady value)  ready,}){
final _that = this;
switch (_that) {
case WorkoutLoading():
return loading(_that);case WorkoutLoadFailed():
return loadFailed(_that);case WorkoutReady():
return ready(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( WorkoutLoading value)?  loading,TResult? Function( WorkoutLoadFailed value)?  loadFailed,TResult? Function( WorkoutReady value)?  ready,}){
final _that = this;
switch (_that) {
case WorkoutLoading() when loading != null:
return loading(_that);case WorkoutLoadFailed() when loadFailed != null:
return loadFailed(_that);case WorkoutReady() when ready != null:
return ready(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function()?  loadFailed,TResult Function( WorkoutSession? session,  WorkoutWrite? writing,  Set<String> collapsedOccurrenceIds)?  ready,required TResult orElse(),}) {final _that = this;
switch (_that) {
case WorkoutLoading() when loading != null:
return loading();case WorkoutLoadFailed() when loadFailed != null:
return loadFailed();case WorkoutReady() when ready != null:
return ready(_that.session,_that.writing,_that.collapsedOccurrenceIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function()  loadFailed,required TResult Function( WorkoutSession? session,  WorkoutWrite? writing,  Set<String> collapsedOccurrenceIds)  ready,}) {final _that = this;
switch (_that) {
case WorkoutLoading():
return loading();case WorkoutLoadFailed():
return loadFailed();case WorkoutReady():
return ready(_that.session,_that.writing,_that.collapsedOccurrenceIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function()?  loadFailed,TResult? Function( WorkoutSession? session,  WorkoutWrite? writing,  Set<String> collapsedOccurrenceIds)?  ready,}) {final _that = this;
switch (_that) {
case WorkoutLoading() when loading != null:
return loading();case WorkoutLoadFailed() when loadFailed != null:
return loadFailed();case WorkoutReady() when ready != null:
return ready(_that.session,_that.writing,_that.collapsedOccurrenceIds);case _:
  return null;

}
}

}

/// @nodoc


class WorkoutLoading implements ActiveWorkoutState {
  const WorkoutLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ActiveWorkoutState.loading()';
}


}




/// @nodoc


class WorkoutLoadFailed implements ActiveWorkoutState {
  const WorkoutLoadFailed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutLoadFailed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ActiveWorkoutState.loadFailed()';
}


}




/// @nodoc


class WorkoutReady implements ActiveWorkoutState {
  const WorkoutReady({this.session, this.writing,  Set<String> collapsedOccurrenceIds = const <String>{}}): _collapsedOccurrenceIds = collapsedOccurrenceIds;
  

 final  WorkoutSession? session;
 final  WorkoutWrite? writing;
 final  Set<String> _collapsedOccurrenceIds;
@JsonKey() Set<String> get collapsedOccurrenceIds {
  if (_collapsedOccurrenceIds is EqualUnmodifiableSetView) return _collapsedOccurrenceIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_collapsedOccurrenceIds);
}


/// Create a copy of ActiveWorkoutState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutReadyCopyWith<WorkoutReady> get copyWith => _$WorkoutReadyCopyWithImpl<WorkoutReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutReady&&(identical(other.session, session) || other.session == session)&&(identical(other.writing, writing) || other.writing == writing)&&const DeepCollectionEquality().equals(other.collapsedOccurrenceIds, _collapsedOccurrenceIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,session,writing,const DeepCollectionEquality().hash(_collapsedOccurrenceIds));
}

@override
String toString() {
    return 'ActiveWorkoutState.ready(session: $session, writing: $writing, collapsedOccurrenceIds: $collapsedOccurrenceIds)';
}


}

/// @nodoc
abstract mixin class $WorkoutReadyCopyWith<$Res> implements $ActiveWorkoutStateCopyWith<$Res> {
  factory $WorkoutReadyCopyWith(WorkoutReady value, $Res Function(WorkoutReady) _then) = _$WorkoutReadyCopyWithImpl;
@useResult
$Res call({
 WorkoutSession? session, WorkoutWrite? writing, Set<String> collapsedOccurrenceIds
});


$WorkoutSessionCopyWith<$Res>? get session;

}
/// @nodoc
class _$WorkoutReadyCopyWithImpl<$Res>
    implements $WorkoutReadyCopyWith<$Res> {
  _$WorkoutReadyCopyWithImpl(this._self, this._then);

  final WorkoutReady _self;
  final $Res Function(WorkoutReady) _then;

/// Create a copy of ActiveWorkoutState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? session = freezed,Object? writing = freezed,Object? collapsedOccurrenceIds = null,}) {
  return _then(WorkoutReady(
session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as WorkoutSession?,writing: freezed == writing ? _self.writing : writing // ignore: cast_nullable_to_non_nullable
as WorkoutWrite?,collapsedOccurrenceIds: null == collapsedOccurrenceIds ? _self._collapsedOccurrenceIds : collapsedOccurrenceIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

/// Create a copy of ActiveWorkoutState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkoutSessionCopyWith<$Res>? get session {
    if (_self.session == null) {
    return null;
  }

  return $WorkoutSessionCopyWith<$Res>(_self.session!, (value) {
    return _then(_self.copyWith(session: value));
  });
}
}

// dart format on
