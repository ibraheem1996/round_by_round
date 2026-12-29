// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'routine.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Routine {

 String get routineId; String get name; List<PlannedExercise> get exercises;
/// Create a copy of Routine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoutineCopyWith<Routine> get copyWith => _$RoutineCopyWithImpl<Routine>(this as Routine, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Routine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Routine&&(identical(other.routineId, _this.routineId) || other.routineId == _this.routineId)&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.exercises, _this.exercises));
}


@override
int get hashCode {
  final _this = this as Routine;
  return Object.hash(runtimeType,_this.routineId,_this.name,const DeepCollectionEquality().hash(_this.exercises));
}

@override
String toString() {
  final _this = this as Routine;
  return 'Routine(routineId: ${_this.routineId}, name: ${_this.name}, exercises: ${_this.exercises})';
}


}

/// @nodoc
abstract mixin class $RoutineCopyWith<$Res>  {
  factory $RoutineCopyWith(Routine value, $Res Function(Routine) _then) = _$RoutineCopyWithImpl;
@useResult
$Res call({
 String routineId, String name, List<PlannedExercise> exercises
});




}
/// @nodoc
class _$RoutineCopyWithImpl<$Res>
    implements $RoutineCopyWith<$Res> {
  _$RoutineCopyWithImpl(this._self, this._then);

  final Routine _self;
  final $Res Function(Routine) _then;

/// Create a copy of Routine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? routineId = null,Object? name = null,Object? exercises = null,}) {
  return _then(Routine(
routineId: null == routineId ? _self.routineId : routineId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,exercises: null == exercises ? _self.exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<PlannedExercise>,
  ));
}

}


/// Adds pattern-matching-related methods to [Routine].
extension RoutinePatterns on Routine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Routine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Routine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Routine value)  $default,){
final _that = this;
switch (_that) {
case _Routine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Routine value)?  $default,){
final _that = this;
switch (_that) {
case _Routine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String routineId,  String name,  List<PlannedExercise> exercises)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Routine() when $default != null:
return $default(_that.routineId,_that.name,_that.exercises);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String routineId,  String name,  List<PlannedExercise> exercises)  $default,) {final _that = this;
switch (_that) {
case _Routine():
return $default(_that.routineId,_that.name,_that.exercises);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String routineId,  String name,  List<PlannedExercise> exercises)?  $default,) {final _that = this;
switch (_that) {
case _Routine() when $default != null:
return $default(_that.routineId,_that.name,_that.exercises);case _:
  return null;

}
}

}

/// @nodoc


class _Routine implements Routine {
  const _Routine({required this.routineId, required this.name,  List<PlannedExercise> exercises = const []}): _exercises = exercises;
  

@override final  String routineId;
@override final  String name;
 final  List<PlannedExercise> _exercises;
@override@JsonKey() List<PlannedExercise> get exercises {
  if (_exercises is EqualUnmodifiableListView) return _exercises;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exercises);
}


/// Create a copy of Routine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoutineCopyWith<_Routine> get copyWith => __$RoutineCopyWithImpl<_Routine>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Routine&&(identical(other.routineId, routineId) || other.routineId == routineId)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.exercises, _exercises));
}


@override
int get hashCode {
    return Object.hash(runtimeType,routineId,name,const DeepCollectionEquality().hash(_exercises));
}

@override
String toString() {
    return 'Routine(routineId: $routineId, name: $name, exercises: $exercises)';
}


}

/// @nodoc
abstract mixin class _$RoutineCopyWith<$Res> implements $RoutineCopyWith<$Res> {
  factory _$RoutineCopyWith(_Routine value, $Res Function(_Routine) _then) = __$RoutineCopyWithImpl;
@override @useResult
$Res call({
 String routineId, String name, List<PlannedExercise> exercises
});




}
/// @nodoc
class __$RoutineCopyWithImpl<$Res>
    implements _$RoutineCopyWith<$Res> {
  __$RoutineCopyWithImpl(this._self, this._then);

  final _Routine _self;
  final $Res Function(_Routine) _then;

/// Create a copy of Routine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? routineId = null,Object? name = null,Object? exercises = null,}) {
  return _then(_Routine(
routineId: null == routineId ? _self.routineId : routineId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,exercises: null == exercises ? _self._exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<PlannedExercise>,
  ));
}


}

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
mixin _$PlannedExercise {

 String get exerciseId; int? get supersetId; List<PlannedSet> get sets;
/// Create a copy of PlannedExercise
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlannedExerciseCopyWith<PlannedExercise> get copyWith => _$PlannedExerciseCopyWithImpl<PlannedExercise>(this as PlannedExercise, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlannedExercise;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlannedExercise&&(identical(other.exerciseId, _this.exerciseId) || other.exerciseId == _this.exerciseId)&&(identical(other.supersetId, _this.supersetId) || other.supersetId == _this.supersetId)&&const DeepCollectionEquality().equals(other.sets, _this.sets));
}


@override
int get hashCode {
  final _this = this as PlannedExercise;
  return Object.hash(runtimeType,_this.exerciseId,_this.supersetId,const DeepCollectionEquality().hash(_this.sets));
}

@override
String toString() {
  final _this = this as PlannedExercise;
  return 'PlannedExercise(exerciseId: ${_this.exerciseId}, supersetId: ${_this.supersetId}, sets: ${_this.sets})';
}


}

/// @nodoc
abstract mixin class $PlannedExerciseCopyWith<$Res>  {
  factory $PlannedExerciseCopyWith(PlannedExercise value, $Res Function(PlannedExercise) _then) = _$PlannedExerciseCopyWithImpl;
@useResult
$Res call({
 String exerciseId, int? supersetId, List<PlannedSet> sets
});




}
/// @nodoc
class _$PlannedExerciseCopyWithImpl<$Res>
    implements $PlannedExerciseCopyWith<$Res> {
  _$PlannedExerciseCopyWithImpl(this._self, this._then);

  final PlannedExercise _self;
  final $Res Function(PlannedExercise) _then;

/// Create a copy of PlannedExercise
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? exerciseId = null,Object? supersetId = freezed,Object? sets = null,}) {
  return _then(PlannedExercise(
exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,supersetId: freezed == supersetId ? _self.supersetId : supersetId // ignore: cast_nullable_to_non_nullable
as int?,sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as List<PlannedSet>,
  ));
}

}


/// Adds pattern-matching-related methods to [PlannedExercise].
extension PlannedExercisePatterns on PlannedExercise {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlannedExercise value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlannedExercise() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlannedExercise value)  $default,){
final _that = this;
switch (_that) {
case _PlannedExercise():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlannedExercise value)?  $default,){
final _that = this;
switch (_that) {
case _PlannedExercise() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String exerciseId,  int? supersetId,  List<PlannedSet> sets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlannedExercise() when $default != null:
return $default(_that.exerciseId,_that.supersetId,_that.sets);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String exerciseId,  int? supersetId,  List<PlannedSet> sets)  $default,) {final _that = this;
switch (_that) {
case _PlannedExercise():
return $default(_that.exerciseId,_that.supersetId,_that.sets);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String exerciseId,  int? supersetId,  List<PlannedSet> sets)?  $default,) {final _that = this;
switch (_that) {
case _PlannedExercise() when $default != null:
return $default(_that.exerciseId,_that.supersetId,_that.sets);case _:
  return null;

}
}

}

/// @nodoc


class _PlannedExercise implements PlannedExercise {
  const _PlannedExercise({required this.exerciseId, this.supersetId,  List<PlannedSet> sets = const []}): _sets = sets;
  

@override final  String exerciseId;
@override final  int? supersetId;
 final  List<PlannedSet> _sets;
@override@JsonKey() List<PlannedSet> get sets {
  if (_sets is EqualUnmodifiableListView) return _sets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sets);
}


/// Create a copy of PlannedExercise
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlannedExerciseCopyWith<_PlannedExercise> get copyWith => __$PlannedExerciseCopyWithImpl<_PlannedExercise>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlannedExercise&&(identical(other.exerciseId, exerciseId) || other.exerciseId == exerciseId)&&(identical(other.supersetId, supersetId) || other.supersetId == supersetId)&&const DeepCollectionEquality().equals(other.sets, _sets));
}


@override
int get hashCode {
    return Object.hash(runtimeType,exerciseId,supersetId,const DeepCollectionEquality().hash(_sets));
}

@override
String toString() {
    return 'PlannedExercise(exerciseId: $exerciseId, supersetId: $supersetId, sets: $sets)';
}


}

/// @nodoc
abstract mixin class _$PlannedExerciseCopyWith<$Res> implements $PlannedExerciseCopyWith<$Res> {
  factory _$PlannedExerciseCopyWith(_PlannedExercise value, $Res Function(_PlannedExercise) _then) = __$PlannedExerciseCopyWithImpl;
@override @useResult
$Res call({
 String exerciseId, int? supersetId, List<PlannedSet> sets
});




}
/// @nodoc
class __$PlannedExerciseCopyWithImpl<$Res>
    implements _$PlannedExerciseCopyWith<$Res> {
  __$PlannedExerciseCopyWithImpl(this._self, this._then);

  final _PlannedExercise _self;
  final $Res Function(_PlannedExercise) _then;

/// Create a copy of PlannedExercise
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? exerciseId = null,Object? supersetId = freezed,Object? sets = null,}) {
  return _then(_PlannedExercise(
exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,supersetId: freezed == supersetId ? _self.supersetId : supersetId // ignore: cast_nullable_to_non_nullable
as int?,sets: null == sets ? _self._sets : sets // ignore: cast_nullable_to_non_nullable
as List<PlannedSet>,
  ));
}


}

/// @nodoc
mixin _$PlannedSet {

 String get setId; double? get weightKg; int? get reps; int? get durationSeconds; double? get distanceMeters; List<PlannedDrop> get drops;
/// Create a copy of PlannedSet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlannedSetCopyWith<PlannedSet> get copyWith => _$PlannedSetCopyWithImpl<PlannedSet>(this as PlannedSet, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlannedSet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlannedSet&&(identical(other.setId, _this.setId) || other.setId == _this.setId)&&(identical(other.weightKg, _this.weightKg) || other.weightKg == _this.weightKg)&&(identical(other.reps, _this.reps) || other.reps == _this.reps)&&(identical(other.durationSeconds, _this.durationSeconds) || other.durationSeconds == _this.durationSeconds)&&(identical(other.distanceMeters, _this.distanceMeters) || other.distanceMeters == _this.distanceMeters)&&const DeepCollectionEquality().equals(other.drops, _this.drops));
}


@override
int get hashCode {
  final _this = this as PlannedSet;
  return Object.hash(runtimeType,_this.setId,_this.weightKg,_this.reps,_this.durationSeconds,_this.distanceMeters,const DeepCollectionEquality().hash(_this.drops));
}

@override
String toString() {
  final _this = this as PlannedSet;
  return 'PlannedSet(setId: ${_this.setId}, weightKg: ${_this.weightKg}, reps: ${_this.reps}, durationSeconds: ${_this.durationSeconds}, distanceMeters: ${_this.distanceMeters}, drops: ${_this.drops})';
}


}

/// @nodoc
abstract mixin class $PlannedSetCopyWith<$Res>  {
  factory $PlannedSetCopyWith(PlannedSet value, $Res Function(PlannedSet) _then) = _$PlannedSetCopyWithImpl;
@useResult
$Res call({
 String setId, double? weightKg, int? reps, int? durationSeconds, double? distanceMeters, List<PlannedDrop> drops
});




}
/// @nodoc
class _$PlannedSetCopyWithImpl<$Res>
    implements $PlannedSetCopyWith<$Res> {
  _$PlannedSetCopyWithImpl(this._self, this._then);

  final PlannedSet _self;
  final $Res Function(PlannedSet) _then;

/// Create a copy of PlannedSet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? setId = null,Object? weightKg = freezed,Object? reps = freezed,Object? durationSeconds = freezed,Object? distanceMeters = freezed,Object? drops = null,}) {
  return _then(PlannedSet(
setId: null == setId ? _self.setId : setId // ignore: cast_nullable_to_non_nullable
as String,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double?,reps: freezed == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int?,durationSeconds: freezed == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int?,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double?,drops: null == drops ? _self.drops : drops // ignore: cast_nullable_to_non_nullable
as List<PlannedDrop>,
  ));
}

}


/// Adds pattern-matching-related methods to [PlannedSet].
extension PlannedSetPatterns on PlannedSet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlannedSet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlannedSet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlannedSet value)  $default,){
final _that = this;
switch (_that) {
case _PlannedSet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlannedSet value)?  $default,){
final _that = this;
switch (_that) {
case _PlannedSet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String setId,  double? weightKg,  int? reps,  int? durationSeconds,  double? distanceMeters,  List<PlannedDrop> drops)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlannedSet() when $default != null:
return $default(_that.setId,_that.weightKg,_that.reps,_that.durationSeconds,_that.distanceMeters,_that.drops);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String setId,  double? weightKg,  int? reps,  int? durationSeconds,  double? distanceMeters,  List<PlannedDrop> drops)  $default,) {final _that = this;
switch (_that) {
case _PlannedSet():
return $default(_that.setId,_that.weightKg,_that.reps,_that.durationSeconds,_that.distanceMeters,_that.drops);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String setId,  double? weightKg,  int? reps,  int? durationSeconds,  double? distanceMeters,  List<PlannedDrop> drops)?  $default,) {final _that = this;
switch (_that) {
case _PlannedSet() when $default != null:
return $default(_that.setId,_that.weightKg,_that.reps,_that.durationSeconds,_that.distanceMeters,_that.drops);case _:
  return null;

}
}

}

/// @nodoc


class _PlannedSet extends PlannedSet {
  const _PlannedSet({required this.setId, this.weightKg, this.reps, this.durationSeconds, this.distanceMeters,  List<PlannedDrop> drops = const []}): _drops = drops,super._();
  

@override final  String setId;
@override final  double? weightKg;
@override final  int? reps;
@override final  int? durationSeconds;
@override final  double? distanceMeters;
 final  List<PlannedDrop> _drops;
@override@JsonKey() List<PlannedDrop> get drops {
  if (_drops is EqualUnmodifiableListView) return _drops;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_drops);
}


/// Create a copy of PlannedSet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlannedSetCopyWith<_PlannedSet> get copyWith => __$PlannedSetCopyWithImpl<_PlannedSet>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlannedSet&&(identical(other.setId, setId) || other.setId == setId)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&const DeepCollectionEquality().equals(other.drops, _drops));
}


@override
int get hashCode {
    return Object.hash(runtimeType,setId,weightKg,reps,durationSeconds,distanceMeters,const DeepCollectionEquality().hash(_drops));
}

@override
String toString() {
    return 'PlannedSet(setId: $setId, weightKg: $weightKg, reps: $reps, durationSeconds: $durationSeconds, distanceMeters: $distanceMeters, drops: $drops)';
}


}

/// @nodoc
abstract mixin class _$PlannedSetCopyWith<$Res> implements $PlannedSetCopyWith<$Res> {
  factory _$PlannedSetCopyWith(_PlannedSet value, $Res Function(_PlannedSet) _then) = __$PlannedSetCopyWithImpl;
@override @useResult
$Res call({
 String setId, double? weightKg, int? reps, int? durationSeconds, double? distanceMeters, List<PlannedDrop> drops
});




}
/// @nodoc
class __$PlannedSetCopyWithImpl<$Res>
    implements _$PlannedSetCopyWith<$Res> {
  __$PlannedSetCopyWithImpl(this._self, this._then);

  final _PlannedSet _self;
  final $Res Function(_PlannedSet) _then;

/// Create a copy of PlannedSet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? setId = null,Object? weightKg = freezed,Object? reps = freezed,Object? durationSeconds = freezed,Object? distanceMeters = freezed,Object? drops = null,}) {
  return _then(_PlannedSet(
setId: null == setId ? _self.setId : setId // ignore: cast_nullable_to_non_nullable
as String,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double?,reps: freezed == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int?,durationSeconds: freezed == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int?,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double?,drops: null == drops ? _self._drops : drops // ignore: cast_nullable_to_non_nullable
as List<PlannedDrop>,
  ));
}


}

/// @nodoc
mixin _$PlannedDrop {

 String get dropId; double? get weightKg; int? get reps; int? get durationSeconds; double? get distanceMeters;
/// Create a copy of PlannedDrop
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlannedDropCopyWith<PlannedDrop> get copyWith => _$PlannedDropCopyWithImpl<PlannedDrop>(this as PlannedDrop, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlannedDrop;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlannedDrop&&(identical(other.dropId, _this.dropId) || other.dropId == _this.dropId)&&(identical(other.weightKg, _this.weightKg) || other.weightKg == _this.weightKg)&&(identical(other.reps, _this.reps) || other.reps == _this.reps)&&(identical(other.durationSeconds, _this.durationSeconds) || other.durationSeconds == _this.durationSeconds)&&(identical(other.distanceMeters, _this.distanceMeters) || other.distanceMeters == _this.distanceMeters));
}


@override
int get hashCode {
  final _this = this as PlannedDrop;
  return Object.hash(runtimeType,_this.dropId,_this.weightKg,_this.reps,_this.durationSeconds,_this.distanceMeters);
}

@override
String toString() {
  final _this = this as PlannedDrop;
  return 'PlannedDrop(dropId: ${_this.dropId}, weightKg: ${_this.weightKg}, reps: ${_this.reps}, durationSeconds: ${_this.durationSeconds}, distanceMeters: ${_this.distanceMeters})';
}


}

/// @nodoc
abstract mixin class $PlannedDropCopyWith<$Res>  {
  factory $PlannedDropCopyWith(PlannedDrop value, $Res Function(PlannedDrop) _then) = _$PlannedDropCopyWithImpl;
@useResult
$Res call({
 String dropId, double? weightKg, int? reps, int? durationSeconds, double? distanceMeters
});




}
/// @nodoc
class _$PlannedDropCopyWithImpl<$Res>
    implements $PlannedDropCopyWith<$Res> {
  _$PlannedDropCopyWithImpl(this._self, this._then);

  final PlannedDrop _self;
  final $Res Function(PlannedDrop) _then;

/// Create a copy of PlannedDrop
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dropId = null,Object? weightKg = freezed,Object? reps = freezed,Object? durationSeconds = freezed,Object? distanceMeters = freezed,}) {
  return _then(PlannedDrop(
dropId: null == dropId ? _self.dropId : dropId // ignore: cast_nullable_to_non_nullable
as String,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double?,reps: freezed == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int?,durationSeconds: freezed == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int?,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlannedDrop].
extension PlannedDropPatterns on PlannedDrop {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlannedDrop value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlannedDrop() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlannedDrop value)  $default,){
final _that = this;
switch (_that) {
case _PlannedDrop():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlannedDrop value)?  $default,){
final _that = this;
switch (_that) {
case _PlannedDrop() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String dropId,  double? weightKg,  int? reps,  int? durationSeconds,  double? distanceMeters)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlannedDrop() when $default != null:
return $default(_that.dropId,_that.weightKg,_that.reps,_that.durationSeconds,_that.distanceMeters);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String dropId,  double? weightKg,  int? reps,  int? durationSeconds,  double? distanceMeters)  $default,) {final _that = this;
switch (_that) {
case _PlannedDrop():
return $default(_that.dropId,_that.weightKg,_that.reps,_that.durationSeconds,_that.distanceMeters);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String dropId,  double? weightKg,  int? reps,  int? durationSeconds,  double? distanceMeters)?  $default,) {final _that = this;
switch (_that) {
case _PlannedDrop() when $default != null:
return $default(_that.dropId,_that.weightKg,_that.reps,_that.durationSeconds,_that.distanceMeters);case _:
  return null;

}
}

}

/// @nodoc


class _PlannedDrop extends PlannedDrop {
  const _PlannedDrop({required this.dropId, this.weightKg, this.reps, this.durationSeconds, this.distanceMeters}): super._();
  

@override final  String dropId;
@override final  double? weightKg;
@override final  int? reps;
@override final  int? durationSeconds;
@override final  double? distanceMeters;

/// Create a copy of PlannedDrop
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlannedDropCopyWith<_PlannedDrop> get copyWith => __$PlannedDropCopyWithImpl<_PlannedDrop>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlannedDrop&&(identical(other.dropId, dropId) || other.dropId == dropId)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters));
}


@override
int get hashCode {
    return Object.hash(runtimeType,dropId,weightKg,reps,durationSeconds,distanceMeters);
}

@override
String toString() {
    return 'PlannedDrop(dropId: $dropId, weightKg: $weightKg, reps: $reps, durationSeconds: $durationSeconds, distanceMeters: $distanceMeters)';
}


}

/// @nodoc
abstract mixin class _$PlannedDropCopyWith<$Res> implements $PlannedDropCopyWith<$Res> {
  factory _$PlannedDropCopyWith(_PlannedDrop value, $Res Function(_PlannedDrop) _then) = __$PlannedDropCopyWithImpl;
@override @useResult
$Res call({
 String dropId, double? weightKg, int? reps, int? durationSeconds, double? distanceMeters
});




}
/// @nodoc
class __$PlannedDropCopyWithImpl<$Res>
    implements _$PlannedDropCopyWith<$Res> {
  __$PlannedDropCopyWithImpl(this._self, this._then);

  final _PlannedDrop _self;
  final $Res Function(_PlannedDrop) _then;

/// Create a copy of PlannedDrop
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dropId = null,Object? weightKg = freezed,Object? reps = freezed,Object? durationSeconds = freezed,Object? distanceMeters = freezed,}) {
  return _then(_PlannedDrop(
dropId: null == dropId ? _self.dropId : dropId // ignore: cast_nullable_to_non_nullable
as String,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double?,reps: freezed == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int?,durationSeconds: freezed == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int?,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
