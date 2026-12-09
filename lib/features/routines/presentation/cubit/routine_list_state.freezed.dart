// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'routine_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RoutineListState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutineListState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoutineListState()';
}


}

/// @nodoc
class $RoutineListStateCopyWith<$Res>  {
$RoutineListStateCopyWith(RoutineListState _, $Res Function(RoutineListState) __);
}


/// Adds pattern-matching-related methods to [RoutineListState].
extension RoutineListStatePatterns on RoutineListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RoutineListLoading value)?  loading,TResult Function( RoutineListLoadFailed value)?  loadFailed,TResult Function( RoutineListReady value)?  ready,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RoutineListLoading() when loading != null:
return loading(_that);case RoutineListLoadFailed() when loadFailed != null:
return loadFailed(_that);case RoutineListReady() when ready != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RoutineListLoading value)  loading,required TResult Function( RoutineListLoadFailed value)  loadFailed,required TResult Function( RoutineListReady value)  ready,}){
final _that = this;
switch (_that) {
case RoutineListLoading():
return loading(_that);case RoutineListLoadFailed():
return loadFailed(_that);case RoutineListReady():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RoutineListLoading value)?  loading,TResult? Function( RoutineListLoadFailed value)?  loadFailed,TResult? Function( RoutineListReady value)?  ready,}){
final _that = this;
switch (_that) {
case RoutineListLoading() when loading != null:
return loading(_that);case RoutineListLoadFailed() when loadFailed != null:
return loadFailed(_that);case RoutineListReady() when ready != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function()?  loadFailed,TResult Function( List<Routine> routines,  String? deletingId,  bool deleteFailed)?  ready,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RoutineListLoading() when loading != null:
return loading();case RoutineListLoadFailed() when loadFailed != null:
return loadFailed();case RoutineListReady() when ready != null:
return ready(_that.routines,_that.deletingId,_that.deleteFailed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function()  loadFailed,required TResult Function( List<Routine> routines,  String? deletingId,  bool deleteFailed)  ready,}) {final _that = this;
switch (_that) {
case RoutineListLoading():
return loading();case RoutineListLoadFailed():
return loadFailed();case RoutineListReady():
return ready(_that.routines,_that.deletingId,_that.deleteFailed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function()?  loadFailed,TResult? Function( List<Routine> routines,  String? deletingId,  bool deleteFailed)?  ready,}) {final _that = this;
switch (_that) {
case RoutineListLoading() when loading != null:
return loading();case RoutineListLoadFailed() when loadFailed != null:
return loadFailed();case RoutineListReady() when ready != null:
return ready(_that.routines,_that.deletingId,_that.deleteFailed);case _:
  return null;

}
}

}

/// @nodoc


class RoutineListLoading implements RoutineListState {
  const RoutineListLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutineListLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoutineListState.loading()';
}


}




/// @nodoc


class RoutineListLoadFailed implements RoutineListState {
  const RoutineListLoadFailed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutineListLoadFailed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoutineListState.loadFailed()';
}


}




/// @nodoc


class RoutineListReady implements RoutineListState {
  const RoutineListReady({required  List<Routine> routines, this.deletingId, this.deleteFailed = false}): _routines = routines;
  

 final  List<Routine> _routines;
 List<Routine> get routines {
  if (_routines is EqualUnmodifiableListView) return _routines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_routines);
}

 final  String? deletingId;
@JsonKey() final  bool deleteFailed;

/// Create a copy of RoutineListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoutineListReadyCopyWith<RoutineListReady> get copyWith => _$RoutineListReadyCopyWithImpl<RoutineListReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutineListReady&&const DeepCollectionEquality().equals(other.routines, _routines)&&(identical(other.deletingId, deletingId) || other.deletingId == deletingId)&&(identical(other.deleteFailed, deleteFailed) || other.deleteFailed == deleteFailed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_routines),deletingId,deleteFailed);
}

@override
String toString() {
    return 'RoutineListState.ready(routines: $routines, deletingId: $deletingId, deleteFailed: $deleteFailed)';
}


}

/// @nodoc
abstract mixin class $RoutineListReadyCopyWith<$Res> implements $RoutineListStateCopyWith<$Res> {
  factory $RoutineListReadyCopyWith(RoutineListReady value, $Res Function(RoutineListReady) _then) = _$RoutineListReadyCopyWithImpl;
@useResult
$Res call({
 List<Routine> routines, String? deletingId, bool deleteFailed
});




}
/// @nodoc
class _$RoutineListReadyCopyWithImpl<$Res>
    implements $RoutineListReadyCopyWith<$Res> {
  _$RoutineListReadyCopyWithImpl(this._self, this._then);

  final RoutineListReady _self;
  final $Res Function(RoutineListReady) _then;

/// Create a copy of RoutineListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? routines = null,Object? deletingId = freezed,Object? deleteFailed = null,}) {
  return _then(RoutineListReady(
routines: null == routines ? _self._routines : routines // ignore: cast_nullable_to_non_nullable
as List<Routine>,deletingId: freezed == deletingId ? _self.deletingId : deletingId // ignore: cast_nullable_to_non_nullable
as String?,deleteFailed: null == deleteFailed ? _self.deleteFailed : deleteFailed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
