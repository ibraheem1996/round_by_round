// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'routine_editor_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RoutineDraft {

 String get name; List<PlannedExercise> get exercises;
/// Create a copy of RoutineDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoutineDraftCopyWith<RoutineDraft> get copyWith => _$RoutineDraftCopyWithImpl<RoutineDraft>(this as RoutineDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RoutineDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutineDraft&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.exercises, _this.exercises));
}


@override
int get hashCode {
  final _this = this as RoutineDraft;
  return Object.hash(runtimeType,_this.name,const DeepCollectionEquality().hash(_this.exercises));
}

@override
String toString() {
  final _this = this as RoutineDraft;
  return 'RoutineDraft(name: ${_this.name}, exercises: ${_this.exercises})';
}


}

/// @nodoc
abstract mixin class $RoutineDraftCopyWith<$Res>  {
  factory $RoutineDraftCopyWith(RoutineDraft value, $Res Function(RoutineDraft) _then) = _$RoutineDraftCopyWithImpl;
@useResult
$Res call({
 String name, List<PlannedExercise> exercises
});




}
/// @nodoc
class _$RoutineDraftCopyWithImpl<$Res>
    implements $RoutineDraftCopyWith<$Res> {
  _$RoutineDraftCopyWithImpl(this._self, this._then);

  final RoutineDraft _self;
  final $Res Function(RoutineDraft) _then;

/// Create a copy of RoutineDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? exercises = null,}) {
  return _then(RoutineDraft(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,exercises: null == exercises ? _self.exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<PlannedExercise>,
  ));
}

}


/// Adds pattern-matching-related methods to [RoutineDraft].
extension RoutineDraftPatterns on RoutineDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoutineDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoutineDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoutineDraft value)  $default,){
final _that = this;
switch (_that) {
case _RoutineDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoutineDraft value)?  $default,){
final _that = this;
switch (_that) {
case _RoutineDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  List<PlannedExercise> exercises)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoutineDraft() when $default != null:
return $default(_that.name,_that.exercises);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  List<PlannedExercise> exercises)  $default,) {final _that = this;
switch (_that) {
case _RoutineDraft():
return $default(_that.name,_that.exercises);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  List<PlannedExercise> exercises)?  $default,) {final _that = this;
switch (_that) {
case _RoutineDraft() when $default != null:
return $default(_that.name,_that.exercises);case _:
  return null;

}
}

}

/// @nodoc


class _RoutineDraft implements RoutineDraft {
  const _RoutineDraft({required this.name,  List<PlannedExercise> exercises = const []}): _exercises = exercises;
  

@override final  String name;
 final  List<PlannedExercise> _exercises;
@override@JsonKey() List<PlannedExercise> get exercises {
  if (_exercises is EqualUnmodifiableListView) return _exercises;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exercises);
}


/// Create a copy of RoutineDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoutineDraftCopyWith<_RoutineDraft> get copyWith => __$RoutineDraftCopyWithImpl<_RoutineDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoutineDraft&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.exercises, _exercises));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,const DeepCollectionEquality().hash(_exercises));
}

@override
String toString() {
    return 'RoutineDraft(name: $name, exercises: $exercises)';
}


}

/// @nodoc
abstract mixin class _$RoutineDraftCopyWith<$Res> implements $RoutineDraftCopyWith<$Res> {
  factory _$RoutineDraftCopyWith(_RoutineDraft value, $Res Function(_RoutineDraft) _then) = __$RoutineDraftCopyWithImpl;
@override @useResult
$Res call({
 String name, List<PlannedExercise> exercises
});




}
/// @nodoc
class __$RoutineDraftCopyWithImpl<$Res>
    implements _$RoutineDraftCopyWith<$Res> {
  __$RoutineDraftCopyWithImpl(this._self, this._then);

  final _RoutineDraft _self;
  final $Res Function(_RoutineDraft) _then;

/// Create a copy of RoutineDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? exercises = null,}) {
  return _then(_RoutineDraft(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,exercises: null == exercises ? _self._exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<PlannedExercise>,
  ));
}


}

/// @nodoc
mixin _$RoutineEditorState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutineEditorState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoutineEditorState()';
}


}

/// @nodoc
class $RoutineEditorStateCopyWith<$Res>  {
$RoutineEditorStateCopyWith(RoutineEditorState _, $Res Function(RoutineEditorState) __);
}


/// Adds pattern-matching-related methods to [RoutineEditorState].
extension RoutineEditorStatePatterns on RoutineEditorState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RoutineEditorLoading value)?  loading,TResult Function( RoutineEditorLoadFailed value)?  loadFailed,TResult Function( RoutineEditorUnavailable value)?  unavailable,TResult Function( RoutineEditing value)?  editing,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RoutineEditorLoading() when loading != null:
return loading(_that);case RoutineEditorLoadFailed() when loadFailed != null:
return loadFailed(_that);case RoutineEditorUnavailable() when unavailable != null:
return unavailable(_that);case RoutineEditing() when editing != null:
return editing(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RoutineEditorLoading value)  loading,required TResult Function( RoutineEditorLoadFailed value)  loadFailed,required TResult Function( RoutineEditorUnavailable value)  unavailable,required TResult Function( RoutineEditing value)  editing,}){
final _that = this;
switch (_that) {
case RoutineEditorLoading():
return loading(_that);case RoutineEditorLoadFailed():
return loadFailed(_that);case RoutineEditorUnavailable():
return unavailable(_that);case RoutineEditing():
return editing(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RoutineEditorLoading value)?  loading,TResult? Function( RoutineEditorLoadFailed value)?  loadFailed,TResult? Function( RoutineEditorUnavailable value)?  unavailable,TResult? Function( RoutineEditing value)?  editing,}){
final _that = this;
switch (_that) {
case RoutineEditorLoading() when loading != null:
return loading(_that);case RoutineEditorLoadFailed() when loadFailed != null:
return loadFailed(_that);case RoutineEditorUnavailable() when unavailable != null:
return unavailable(_that);case RoutineEditing() when editing != null:
return editing(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function()?  loadFailed,TResult Function()?  unavailable,TResult Function( RoutineDraft original,  RoutineDraft draft,  RoutineSaveStatus status)?  editing,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RoutineEditorLoading() when loading != null:
return loading();case RoutineEditorLoadFailed() when loadFailed != null:
return loadFailed();case RoutineEditorUnavailable() when unavailable != null:
return unavailable();case RoutineEditing() when editing != null:
return editing(_that.original,_that.draft,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function()  loadFailed,required TResult Function()  unavailable,required TResult Function( RoutineDraft original,  RoutineDraft draft,  RoutineSaveStatus status)  editing,}) {final _that = this;
switch (_that) {
case RoutineEditorLoading():
return loading();case RoutineEditorLoadFailed():
return loadFailed();case RoutineEditorUnavailable():
return unavailable();case RoutineEditing():
return editing(_that.original,_that.draft,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function()?  loadFailed,TResult? Function()?  unavailable,TResult? Function( RoutineDraft original,  RoutineDraft draft,  RoutineSaveStatus status)?  editing,}) {final _that = this;
switch (_that) {
case RoutineEditorLoading() when loading != null:
return loading();case RoutineEditorLoadFailed() when loadFailed != null:
return loadFailed();case RoutineEditorUnavailable() when unavailable != null:
return unavailable();case RoutineEditing() when editing != null:
return editing(_that.original,_that.draft,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class RoutineEditorLoading implements RoutineEditorState {
  const RoutineEditorLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutineEditorLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoutineEditorState.loading()';
}


}




/// @nodoc


class RoutineEditorLoadFailed implements RoutineEditorState {
  const RoutineEditorLoadFailed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutineEditorLoadFailed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoutineEditorState.loadFailed()';
}


}




/// @nodoc


class RoutineEditorUnavailable implements RoutineEditorState {
  const RoutineEditorUnavailable();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutineEditorUnavailable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoutineEditorState.unavailable()';
}


}




/// @nodoc


class RoutineEditing implements RoutineEditorState {
  const RoutineEditing({required this.original, required this.draft, this.status = RoutineSaveStatus.idle});
  

 final  RoutineDraft original;
 final  RoutineDraft draft;
@JsonKey() final  RoutineSaveStatus status;

/// Create a copy of RoutineEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoutineEditingCopyWith<RoutineEditing> get copyWith => _$RoutineEditingCopyWithImpl<RoutineEditing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutineEditing&&(identical(other.original, original) || other.original == original)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode {
    return Object.hash(runtimeType,original,draft,status);
}

@override
String toString() {
    return 'RoutineEditorState.editing(original: $original, draft: $draft, status: $status)';
}


}

/// @nodoc
abstract mixin class $RoutineEditingCopyWith<$Res> implements $RoutineEditorStateCopyWith<$Res> {
  factory $RoutineEditingCopyWith(RoutineEditing value, $Res Function(RoutineEditing) _then) = _$RoutineEditingCopyWithImpl;
@useResult
$Res call({
 RoutineDraft original, RoutineDraft draft, RoutineSaveStatus status
});


$RoutineDraftCopyWith<$Res> get original;$RoutineDraftCopyWith<$Res> get draft;

}
/// @nodoc
class _$RoutineEditingCopyWithImpl<$Res>
    implements $RoutineEditingCopyWith<$Res> {
  _$RoutineEditingCopyWithImpl(this._self, this._then);

  final RoutineEditing _self;
  final $Res Function(RoutineEditing) _then;

/// Create a copy of RoutineEditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? original = null,Object? draft = null,Object? status = null,}) {
  return _then(RoutineEditing(
original: null == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as RoutineDraft,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as RoutineDraft,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RoutineSaveStatus,
  ));
}

/// Create a copy of RoutineEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoutineDraftCopyWith<$Res> get original {
  
  return $RoutineDraftCopyWith<$Res>(_self.original, (value) {
    return _then(_self.copyWith(original: value));
  });
}/// Create a copy of RoutineEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoutineDraftCopyWith<$Res> get draft {
  
  return $RoutineDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}
}

// dart format on
