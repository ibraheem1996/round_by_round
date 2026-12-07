// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'custom_exercise_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CustomExerciseState {

 ExerciseDefinition? get exercise; bool get loading; CustomExerciseAction get action;
/// Create a copy of CustomExerciseState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomExerciseStateCopyWith<CustomExerciseState> get copyWith => _$CustomExerciseStateCopyWithImpl<CustomExerciseState>(this as CustomExerciseState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CustomExerciseState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomExerciseState&&(identical(other.exercise, _this.exercise) || other.exercise == _this.exercise)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.action, _this.action) || other.action == _this.action));
}


@override
int get hashCode {
  final _this = this as CustomExerciseState;
  return Object.hash(runtimeType,_this.exercise,_this.loading,_this.action);
}

@override
String toString() {
  final _this = this as CustomExerciseState;
  return 'CustomExerciseState(exercise: ${_this.exercise}, loading: ${_this.loading}, action: ${_this.action})';
}


}

/// @nodoc
abstract mixin class $CustomExerciseStateCopyWith<$Res>  {
  factory $CustomExerciseStateCopyWith(CustomExerciseState value, $Res Function(CustomExerciseState) _then) = _$CustomExerciseStateCopyWithImpl;
@useResult
$Res call({
 ExerciseDefinition? exercise, bool loading, CustomExerciseAction action
});


$ExerciseDefinitionCopyWith<$Res>? get exercise;

}
/// @nodoc
class _$CustomExerciseStateCopyWithImpl<$Res>
    implements $CustomExerciseStateCopyWith<$Res> {
  _$CustomExerciseStateCopyWithImpl(this._self, this._then);

  final CustomExerciseState _self;
  final $Res Function(CustomExerciseState) _then;

/// Create a copy of CustomExerciseState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? exercise = freezed,Object? loading = null,Object? action = null,}) {
  return _then(CustomExerciseState(
exercise: freezed == exercise ? _self.exercise : exercise // ignore: cast_nullable_to_non_nullable
as ExerciseDefinition?,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as CustomExerciseAction,
  ));
}
/// Create a copy of CustomExerciseState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExerciseDefinitionCopyWith<$Res>? get exercise {
    if (_self.exercise == null) {
    return null;
  }

  return $ExerciseDefinitionCopyWith<$Res>(_self.exercise!, (value) {
    return _then(_self.copyWith(exercise: value));
  });
}
}


/// Adds pattern-matching-related methods to [CustomExerciseState].
extension CustomExerciseStatePatterns on CustomExerciseState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomExerciseState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomExerciseState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomExerciseState value)  $default,){
final _that = this;
switch (_that) {
case _CustomExerciseState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomExerciseState value)?  $default,){
final _that = this;
switch (_that) {
case _CustomExerciseState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ExerciseDefinition? exercise,  bool loading,  CustomExerciseAction action)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomExerciseState() when $default != null:
return $default(_that.exercise,_that.loading,_that.action);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ExerciseDefinition? exercise,  bool loading,  CustomExerciseAction action)  $default,) {final _that = this;
switch (_that) {
case _CustomExerciseState():
return $default(_that.exercise,_that.loading,_that.action);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ExerciseDefinition? exercise,  bool loading,  CustomExerciseAction action)?  $default,) {final _that = this;
switch (_that) {
case _CustomExerciseState() when $default != null:
return $default(_that.exercise,_that.loading,_that.action);case _:
  return null;

}
}

}

/// @nodoc


class _CustomExerciseState implements CustomExerciseState {
  const _CustomExerciseState({this.exercise, this.loading = false, this.action = CustomExerciseAction.idle});
  

@override final  ExerciseDefinition? exercise;
@override@JsonKey() final  bool loading;
@override@JsonKey() final  CustomExerciseAction action;

/// Create a copy of CustomExerciseState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomExerciseStateCopyWith<_CustomExerciseState> get copyWith => __$CustomExerciseStateCopyWithImpl<_CustomExerciseState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomExerciseState&&(identical(other.exercise, exercise) || other.exercise == exercise)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.action, action) || other.action == action));
}


@override
int get hashCode {
    return Object.hash(runtimeType,exercise,loading,action);
}

@override
String toString() {
    return 'CustomExerciseState(exercise: $exercise, loading: $loading, action: $action)';
}


}

/// @nodoc
abstract mixin class _$CustomExerciseStateCopyWith<$Res> implements $CustomExerciseStateCopyWith<$Res> {
  factory _$CustomExerciseStateCopyWith(_CustomExerciseState value, $Res Function(_CustomExerciseState) _then) = __$CustomExerciseStateCopyWithImpl;
@override @useResult
$Res call({
 ExerciseDefinition? exercise, bool loading, CustomExerciseAction action
});


@override $ExerciseDefinitionCopyWith<$Res>? get exercise;

}
/// @nodoc
class __$CustomExerciseStateCopyWithImpl<$Res>
    implements _$CustomExerciseStateCopyWith<$Res> {
  __$CustomExerciseStateCopyWithImpl(this._self, this._then);

  final _CustomExerciseState _self;
  final $Res Function(_CustomExerciseState) _then;

/// Create a copy of CustomExerciseState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? exercise = freezed,Object? loading = null,Object? action = null,}) {
  return _then(_CustomExerciseState(
exercise: freezed == exercise ? _self.exercise : exercise // ignore: cast_nullable_to_non_nullable
as ExerciseDefinition?,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as CustomExerciseAction,
  ));
}

/// Create a copy of CustomExerciseState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExerciseDefinitionCopyWith<$Res>? get exercise {
    if (_self.exercise == null) {
    return null;
  }

  return $ExerciseDefinitionCopyWith<$Res>(_self.exercise!, (value) {
    return _then(_self.copyWith(exercise: value));
  });
}
}

// dart format on
