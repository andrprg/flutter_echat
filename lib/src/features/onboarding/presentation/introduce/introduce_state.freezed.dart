// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'introduce_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$IntroduceState {

/// Индекс текущего слайда: от `0` до [IntroduceSteps.lastIndex].
 int get pageIndex;/// Идёт запись onboardingSeen в prefs?
/// `true` — идёт запись, `false` — не идёт.
 bool get isCompleting;/// Ошибка записи `onboardingSeen` в prefs.
///
/// `null` — ошибки нет. Появляется после неудачного завершения
/// онбординга; в UI уходит только [Failure.displayMessage].
 Failure? get error;/// Запись `onboardingSeen` прошла успешно.
///
/// Smart после этого уходит на `/login`.
 bool get completed;
/// Create a copy of IntroduceState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IntroduceStateCopyWith<IntroduceState> get copyWith => _$IntroduceStateCopyWithImpl<IntroduceState>(this as IntroduceState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IntroduceState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IntroduceState&&(identical(other.pageIndex, _this.pageIndex) || other.pageIndex == _this.pageIndex)&&(identical(other.isCompleting, _this.isCompleting) || other.isCompleting == _this.isCompleting)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.completed, _this.completed) || other.completed == _this.completed));
}


@override
int get hashCode {
  final _this = this as IntroduceState;
  return Object.hash(runtimeType,_this.pageIndex,_this.isCompleting,_this.error,_this.completed);
}

@override
String toString() {
  final _this = this as IntroduceState;
  return 'IntroduceState(pageIndex: ${_this.pageIndex}, isCompleting: ${_this.isCompleting}, error: ${_this.error}, completed: ${_this.completed})';
}


}

/// @nodoc
abstract mixin class $IntroduceStateCopyWith<$Res>  {
  factory $IntroduceStateCopyWith(IntroduceState value, $Res Function(IntroduceState) _then) = _$IntroduceStateCopyWithImpl;
@useResult
$Res call({
 int pageIndex, bool isCompleting, Failure? error, bool completed
});


$FailureCopyWith<$Res>? get error;

}
/// @nodoc
class _$IntroduceStateCopyWithImpl<$Res>
    implements $IntroduceStateCopyWith<$Res> {
  _$IntroduceStateCopyWithImpl(this._self, this._then);

  final IntroduceState _self;
  final $Res Function(IntroduceState) _then;

/// Create a copy of IntroduceState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pageIndex = null,Object? isCompleting = null,Object? error = freezed,Object? completed = null,}) {
  return _then(IntroduceState(
pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,isCompleting: null == isCompleting ? _self.isCompleting : isCompleting // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as Failure?,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of IntroduceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get error {
    if (_self.error == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.error!, (value) {
    return _then(_self.copyWith(error: value));
  });
}
}


/// Adds pattern-matching-related methods to [IntroduceState].
extension IntroduceStatePatterns on IntroduceState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IntroduceState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IntroduceState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IntroduceState value)  $default,){
final _that = this;
switch (_that) {
case _IntroduceState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IntroduceState value)?  $default,){
final _that = this;
switch (_that) {
case _IntroduceState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int pageIndex,  bool isCompleting,  Failure? error,  bool completed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IntroduceState() when $default != null:
return $default(_that.pageIndex,_that.isCompleting,_that.error,_that.completed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int pageIndex,  bool isCompleting,  Failure? error,  bool completed)  $default,) {final _that = this;
switch (_that) {
case _IntroduceState():
return $default(_that.pageIndex,_that.isCompleting,_that.error,_that.completed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int pageIndex,  bool isCompleting,  Failure? error,  bool completed)?  $default,) {final _that = this;
switch (_that) {
case _IntroduceState() when $default != null:
return $default(_that.pageIndex,_that.isCompleting,_that.error,_that.completed);case _:
  return null;

}
}

}

/// @nodoc


class _IntroduceState extends IntroduceState {
  const _IntroduceState({required this.pageIndex, required this.isCompleting, this.error, required this.completed}): super._();
  

/// Индекс текущего слайда: от `0` до [IntroduceSteps.lastIndex].
@override final  int pageIndex;
/// Идёт запись onboardingSeen в prefs?
/// `true` — идёт запись, `false` — не идёт.
@override final  bool isCompleting;
/// Ошибка записи `onboardingSeen` в prefs.
///
/// `null` — ошибки нет. Появляется после неудачного завершения
/// онбординга; в UI уходит только [Failure.displayMessage].
@override final  Failure? error;
/// Запись `onboardingSeen` прошла успешно.
///
/// Smart после этого уходит на `/login`.
@override final  bool completed;

/// Create a copy of IntroduceState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IntroduceStateCopyWith<_IntroduceState> get copyWith => __$IntroduceStateCopyWithImpl<_IntroduceState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IntroduceState&&(identical(other.pageIndex, pageIndex) || other.pageIndex == pageIndex)&&(identical(other.isCompleting, isCompleting) || other.isCompleting == isCompleting)&&(identical(other.error, error) || other.error == error)&&(identical(other.completed, completed) || other.completed == completed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,pageIndex,isCompleting,error,completed);
}

@override
String toString() {
    return 'IntroduceState(pageIndex: $pageIndex, isCompleting: $isCompleting, error: $error, completed: $completed)';
}


}

/// @nodoc
abstract mixin class _$IntroduceStateCopyWith<$Res> implements $IntroduceStateCopyWith<$Res> {
  factory _$IntroduceStateCopyWith(_IntroduceState value, $Res Function(_IntroduceState) _then) = __$IntroduceStateCopyWithImpl;
@override @useResult
$Res call({
 int pageIndex, bool isCompleting, Failure? error, bool completed
});


@override $FailureCopyWith<$Res>? get error;

}
/// @nodoc
class __$IntroduceStateCopyWithImpl<$Res>
    implements _$IntroduceStateCopyWith<$Res> {
  __$IntroduceStateCopyWithImpl(this._self, this._then);

  final _IntroduceState _self;
  final $Res Function(_IntroduceState) _then;

/// Create a copy of IntroduceState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pageIndex = null,Object? isCompleting = null,Object? error = freezed,Object? completed = null,}) {
  return _then(_IntroduceState(
pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,isCompleting: null == isCompleting ? _self.isCompleting : isCompleting // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as Failure?,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of IntroduceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get error {
    if (_self.error == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.error!, (value) {
    return _then(_self.copyWith(error: value));
  });
}
}

// dart format on
