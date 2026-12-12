// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'local_storage_error.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LocalStorageError {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LocalStorageError);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LocalStorageError()';
}


}

/// @nodoc
class $LocalStorageErrorCopyWith<$Res>  {
$LocalStorageErrorCopyWith(LocalStorageError _, $Res Function(LocalStorageError) __);
}


/// Adds pattern-matching-related methods to [LocalStorageError].
extension LocalStorageErrorPatterns on LocalStorageError {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _InvalidType value)?  invalidType,TResult Function( _Decode value)?  decode,TResult Function( _Io value)?  io,TResult Function( _Convert value)?  convert,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InvalidType() when invalidType != null:
return invalidType(_that);case _Decode() when decode != null:
return decode(_that);case _Io() when io != null:
return io(_that);case _Convert() when convert != null:
return convert(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _InvalidType value)  invalidType,required TResult Function( _Decode value)  decode,required TResult Function( _Io value)  io,required TResult Function( _Convert value)  convert,}){
final _that = this;
switch (_that) {
case _InvalidType():
return invalidType(_that);case _Decode():
return decode(_that);case _Io():
return io(_that);case _Convert():
return convert(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _InvalidType value)?  invalidType,TResult? Function( _Decode value)?  decode,TResult? Function( _Io value)?  io,TResult? Function( _Convert value)?  convert,}){
final _that = this;
switch (_that) {
case _InvalidType() when invalidType != null:
return invalidType(_that);case _Decode() when decode != null:
return decode(_that);case _Io() when io != null:
return io(_that);case _Convert() when convert != null:
return convert(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String key,  Type expected,  Type actual)?  invalidType,TResult Function( String key,  Object error)?  decode,TResult Function( Object error)?  io,TResult Function( String key,  Object error)?  convert,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InvalidType() when invalidType != null:
return invalidType(_that.key,_that.expected,_that.actual);case _Decode() when decode != null:
return decode(_that.key,_that.error);case _Io() when io != null:
return io(_that.error);case _Convert() when convert != null:
return convert(_that.key,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String key,  Type expected,  Type actual)  invalidType,required TResult Function( String key,  Object error)  decode,required TResult Function( Object error)  io,required TResult Function( String key,  Object error)  convert,}) {final _that = this;
switch (_that) {
case _InvalidType():
return invalidType(_that.key,_that.expected,_that.actual);case _Decode():
return decode(_that.key,_that.error);case _Io():
return io(_that.error);case _Convert():
return convert(_that.key,_that.error);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String key,  Type expected,  Type actual)?  invalidType,TResult? Function( String key,  Object error)?  decode,TResult? Function( Object error)?  io,TResult? Function( String key,  Object error)?  convert,}) {final _that = this;
switch (_that) {
case _InvalidType() when invalidType != null:
return invalidType(_that.key,_that.expected,_that.actual);case _Decode() when decode != null:
return decode(_that.key,_that.error);case _Io() when io != null:
return io(_that.error);case _Convert() when convert != null:
return convert(_that.key,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _InvalidType extends LocalStorageError {
  const _InvalidType({required this.key, required this.expected, required this.actual}): super._();
  

 final  String key;
 final  Type expected;
 final  Type actual;

/// Create a copy of LocalStorageError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InvalidTypeCopyWith<_InvalidType> get copyWith => __$InvalidTypeCopyWithImpl<_InvalidType>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InvalidType&&(identical(other.key, key) || other.key == key)&&(identical(other.expected, expected) || other.expected == expected)&&(identical(other.actual, actual) || other.actual == actual));
}


@override
int get hashCode {
    return Object.hash(runtimeType,key,expected,actual);
}

@override
String toString() {
    return 'LocalStorageError.invalidType(key: $key, expected: $expected, actual: $actual)';
}


}

/// @nodoc
abstract mixin class _$InvalidTypeCopyWith<$Res> implements $LocalStorageErrorCopyWith<$Res> {
  factory _$InvalidTypeCopyWith(_InvalidType value, $Res Function(_InvalidType) _then) = __$InvalidTypeCopyWithImpl;
@useResult
$Res call({
 String key, Type expected, Type actual
});




}
/// @nodoc
class __$InvalidTypeCopyWithImpl<$Res>
    implements _$InvalidTypeCopyWith<$Res> {
  __$InvalidTypeCopyWithImpl(this._self, this._then);

  final _InvalidType _self;
  final $Res Function(_InvalidType) _then;

/// Create a copy of LocalStorageError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? key = null,Object? expected = null,Object? actual = null,}) {
  return _then(_InvalidType(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,expected: null == expected ? _self.expected : expected // ignore: cast_nullable_to_non_nullable
as Type,actual: null == actual ? _self.actual : actual // ignore: cast_nullable_to_non_nullable
as Type,
  ));
}


}

/// @nodoc


class _Decode extends LocalStorageError {
  const _Decode({required this.key, required this.error}): super._();
  

 final  String key;
 final  Object error;

/// Create a copy of LocalStorageError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DecodeCopyWith<_Decode> get copyWith => __$DecodeCopyWithImpl<_Decode>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Decode&&(identical(other.key, key) || other.key == key)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,key,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'LocalStorageError.decode(key: $key, error: $error)';
}


}

/// @nodoc
abstract mixin class _$DecodeCopyWith<$Res> implements $LocalStorageErrorCopyWith<$Res> {
  factory _$DecodeCopyWith(_Decode value, $Res Function(_Decode) _then) = __$DecodeCopyWithImpl;
@useResult
$Res call({
 String key, Object error
});




}
/// @nodoc
class __$DecodeCopyWithImpl<$Res>
    implements _$DecodeCopyWith<$Res> {
  __$DecodeCopyWithImpl(this._self, this._then);

  final _Decode _self;
  final $Res Function(_Decode) _then;

/// Create a copy of LocalStorageError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? key = null,Object? error = null,}) {
  return _then(_Decode(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,error: null == error ? _self.error : error ,
  ));
}


}

/// @nodoc


class _Io extends LocalStorageError {
  const _Io({required this.error}): super._();
  

 final  Object error;

/// Create a copy of LocalStorageError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IoCopyWith<_Io> get copyWith => __$IoCopyWithImpl<_Io>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Io&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'LocalStorageError.io(error: $error)';
}


}

/// @nodoc
abstract mixin class _$IoCopyWith<$Res> implements $LocalStorageErrorCopyWith<$Res> {
  factory _$IoCopyWith(_Io value, $Res Function(_Io) _then) = __$IoCopyWithImpl;
@useResult
$Res call({
 Object error
});




}
/// @nodoc
class __$IoCopyWithImpl<$Res>
    implements _$IoCopyWith<$Res> {
  __$IoCopyWithImpl(this._self, this._then);

  final _Io _self;
  final $Res Function(_Io) _then;

/// Create a copy of LocalStorageError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(_Io(
error: null == error ? _self.error : error ,
  ));
}


}

/// @nodoc


class _Convert extends LocalStorageError {
  const _Convert({required this.key, required this.error}): super._();
  

 final  String key;
 final  Object error;

/// Create a copy of LocalStorageError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConvertCopyWith<_Convert> get copyWith => __$ConvertCopyWithImpl<_Convert>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Convert&&(identical(other.key, key) || other.key == key)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,key,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'LocalStorageError.convert(key: $key, error: $error)';
}


}

/// @nodoc
abstract mixin class _$ConvertCopyWith<$Res> implements $LocalStorageErrorCopyWith<$Res> {
  factory _$ConvertCopyWith(_Convert value, $Res Function(_Convert) _then) = __$ConvertCopyWithImpl;
@useResult
$Res call({
 String key, Object error
});




}
/// @nodoc
class __$ConvertCopyWithImpl<$Res>
    implements _$ConvertCopyWith<$Res> {
  __$ConvertCopyWithImpl(this._self, this._then);

  final _Convert _self;
  final $Res Function(_Convert) _then;

/// Create a copy of LocalStorageError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? key = null,Object? error = null,}) {
  return _then(_Convert(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,error: null == error ? _self.error : error ,
  ));
}


}

// dart format on
