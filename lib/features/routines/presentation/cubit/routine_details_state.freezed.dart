// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'routine_details_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RoutineDetailsState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutineDetailsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoutineDetailsState()';
}


}

/// @nodoc
class $RoutineDetailsStateCopyWith<$Res>  {
$RoutineDetailsStateCopyWith(RoutineDetailsState _, $Res Function(RoutineDetailsState) __);
}


/// Adds pattern-matching-related methods to [RoutineDetailsState].
extension RoutineDetailsStatePatterns on RoutineDetailsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RoutineDetailsLoading value)?  loading,TResult Function( RoutineDetailsLoadFailed value)?  loadFailed,TResult Function( RoutineDetailsUnavailable value)?  unavailable,TResult Function( RoutineDetailsReady value)?  ready,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RoutineDetailsLoading() when loading != null:
return loading(_that);case RoutineDetailsLoadFailed() when loadFailed != null:
return loadFailed(_that);case RoutineDetailsUnavailable() when unavailable != null:
return unavailable(_that);case RoutineDetailsReady() when ready != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RoutineDetailsLoading value)  loading,required TResult Function( RoutineDetailsLoadFailed value)  loadFailed,required TResult Function( RoutineDetailsUnavailable value)  unavailable,required TResult Function( RoutineDetailsReady value)  ready,}){
final _that = this;
switch (_that) {
case RoutineDetailsLoading():
return loading(_that);case RoutineDetailsLoadFailed():
return loadFailed(_that);case RoutineDetailsUnavailable():
return unavailable(_that);case RoutineDetailsReady():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RoutineDetailsLoading value)?  loading,TResult? Function( RoutineDetailsLoadFailed value)?  loadFailed,TResult? Function( RoutineDetailsUnavailable value)?  unavailable,TResult? Function( RoutineDetailsReady value)?  ready,}){
final _that = this;
switch (_that) {
case RoutineDetailsLoading() when loading != null:
return loading(_that);case RoutineDetailsLoadFailed() when loadFailed != null:
return loadFailed(_that);case RoutineDetailsUnavailable() when unavailable != null:
return unavailable(_that);case RoutineDetailsReady() when ready != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function()?  loadFailed,TResult Function()?  unavailable,TResult Function( Routine routine)?  ready,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RoutineDetailsLoading() when loading != null:
return loading();case RoutineDetailsLoadFailed() when loadFailed != null:
return loadFailed();case RoutineDetailsUnavailable() when unavailable != null:
return unavailable();case RoutineDetailsReady() when ready != null:
return ready(_that.routine);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function()  loadFailed,required TResult Function()  unavailable,required TResult Function( Routine routine)  ready,}) {final _that = this;
switch (_that) {
case RoutineDetailsLoading():
return loading();case RoutineDetailsLoadFailed():
return loadFailed();case RoutineDetailsUnavailable():
return unavailable();case RoutineDetailsReady():
return ready(_that.routine);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function()?  loadFailed,TResult? Function()?  unavailable,TResult? Function( Routine routine)?  ready,}) {final _that = this;
switch (_that) {
case RoutineDetailsLoading() when loading != null:
return loading();case RoutineDetailsLoadFailed() when loadFailed != null:
return loadFailed();case RoutineDetailsUnavailable() when unavailable != null:
return unavailable();case RoutineDetailsReady() when ready != null:
return ready(_that.routine);case _:
  return null;

}
}

}

/// @nodoc


class RoutineDetailsLoading implements RoutineDetailsState {
  const RoutineDetailsLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutineDetailsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoutineDetailsState.loading()';
}


}




/// @nodoc


class RoutineDetailsLoadFailed implements RoutineDetailsState {
  const RoutineDetailsLoadFailed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutineDetailsLoadFailed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoutineDetailsState.loadFailed()';
}


}




/// @nodoc


class RoutineDetailsUnavailable implements RoutineDetailsState {
  const RoutineDetailsUnavailable();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutineDetailsUnavailable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoutineDetailsState.unavailable()';
}


}




/// @nodoc


class RoutineDetailsReady implements RoutineDetailsState {
  const RoutineDetailsReady(this.routine);
  

 final  Routine routine;

/// Create a copy of RoutineDetailsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoutineDetailsReadyCopyWith<RoutineDetailsReady> get copyWith => _$RoutineDetailsReadyCopyWithImpl<RoutineDetailsReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutineDetailsReady&&(identical(other.routine, routine) || other.routine == routine));
}


@override
int get hashCode {
    return Object.hash(runtimeType,routine);
}

@override
String toString() {
    return 'RoutineDetailsState.ready(routine: $routine)';
}


}

/// @nodoc
abstract mixin class $RoutineDetailsReadyCopyWith<$Res> implements $RoutineDetailsStateCopyWith<$Res> {
  factory $RoutineDetailsReadyCopyWith(RoutineDetailsReady value, $Res Function(RoutineDetailsReady) _then) = _$RoutineDetailsReadyCopyWithImpl;
@useResult
$Res call({
 Routine routine
});


$RoutineCopyWith<$Res> get routine;

}
/// @nodoc
class _$RoutineDetailsReadyCopyWithImpl<$Res>
    implements $RoutineDetailsReadyCopyWith<$Res> {
  _$RoutineDetailsReadyCopyWithImpl(this._self, this._then);

  final RoutineDetailsReady _self;
  final $Res Function(RoutineDetailsReady) _then;

/// Create a copy of RoutineDetailsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? routine = null,}) {
  return _then(RoutineDetailsReady(
null == routine ? _self.routine : routine // ignore: cast_nullable_to_non_nullable
as Routine,
  ));
}

/// Create a copy of RoutineDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoutineCopyWith<$Res> get routine {
  
  return $RoutineCopyWith<$Res>(_self.routine, (value) {
    return _then(_self.copyWith(routine: value));
  });
}
}

// dart format on
