// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'set_new_password_form_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SetNewPasswordFormState {

 PasswordInput get password; ConfirmPasswordInput get confirmPassword;
/// Create a copy of SetNewPasswordFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetNewPasswordFormStateCopyWith<SetNewPasswordFormState> get copyWith => _$SetNewPasswordFormStateCopyWithImpl<SetNewPasswordFormState>(this as SetNewPasswordFormState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetNewPasswordFormState&&(identical(other.password, password) || other.password == password)&&(identical(other.confirmPassword, confirmPassword) || other.confirmPassword == confirmPassword));
}


@override
int get hashCode => Object.hash(runtimeType,password,confirmPassword);

@override
String toString() {
  return 'SetNewPasswordFormState(password: $password, confirmPassword: $confirmPassword)';
}


}

/// @nodoc
abstract mixin class $SetNewPasswordFormStateCopyWith<$Res>  {
  factory $SetNewPasswordFormStateCopyWith(SetNewPasswordFormState value, $Res Function(SetNewPasswordFormState) _then) = _$SetNewPasswordFormStateCopyWithImpl;
@useResult
$Res call({
 PasswordInput password, ConfirmPasswordInput confirmPassword
});




}
/// @nodoc
class _$SetNewPasswordFormStateCopyWithImpl<$Res>
    implements $SetNewPasswordFormStateCopyWith<$Res> {
  _$SetNewPasswordFormStateCopyWithImpl(this._self, this._then);

  final SetNewPasswordFormState _self;
  final $Res Function(SetNewPasswordFormState) _then;

/// Create a copy of SetNewPasswordFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? password = null,Object? confirmPassword = null,}) {
  return _then(_self.copyWith(
password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as PasswordInput,confirmPassword: null == confirmPassword ? _self.confirmPassword : confirmPassword // ignore: cast_nullable_to_non_nullable
as ConfirmPasswordInput,
  ));
}

}


/// Adds pattern-matching-related methods to [SetNewPasswordFormState].
extension SetNewPasswordFormStatePatterns on SetNewPasswordFormState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SetNewPasswordFormState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SetNewPasswordFormState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SetNewPasswordFormState value)  $default,){
final _that = this;
switch (_that) {
case _SetNewPasswordFormState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SetNewPasswordFormState value)?  $default,){
final _that = this;
switch (_that) {
case _SetNewPasswordFormState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PasswordInput password,  ConfirmPasswordInput confirmPassword)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SetNewPasswordFormState() when $default != null:
return $default(_that.password,_that.confirmPassword);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PasswordInput password,  ConfirmPasswordInput confirmPassword)  $default,) {final _that = this;
switch (_that) {
case _SetNewPasswordFormState():
return $default(_that.password,_that.confirmPassword);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PasswordInput password,  ConfirmPasswordInput confirmPassword)?  $default,) {final _that = this;
switch (_that) {
case _SetNewPasswordFormState() when $default != null:
return $default(_that.password,_that.confirmPassword);case _:
  return null;

}
}

}

/// @nodoc


class _SetNewPasswordFormState extends SetNewPasswordFormState {
  const _SetNewPasswordFormState({this.password = const PasswordInput.pure(), this.confirmPassword = const ConfirmPasswordInput.pure()}): super._();
  

@override@JsonKey() final  PasswordInput password;
@override@JsonKey() final  ConfirmPasswordInput confirmPassword;

/// Create a copy of SetNewPasswordFormState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SetNewPasswordFormStateCopyWith<_SetNewPasswordFormState> get copyWith => __$SetNewPasswordFormStateCopyWithImpl<_SetNewPasswordFormState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SetNewPasswordFormState&&(identical(other.password, password) || other.password == password)&&(identical(other.confirmPassword, confirmPassword) || other.confirmPassword == confirmPassword));
}


@override
int get hashCode => Object.hash(runtimeType,password,confirmPassword);

@override
String toString() {
  return 'SetNewPasswordFormState(password: $password, confirmPassword: $confirmPassword)';
}


}

/// @nodoc
abstract mixin class _$SetNewPasswordFormStateCopyWith<$Res> implements $SetNewPasswordFormStateCopyWith<$Res> {
  factory _$SetNewPasswordFormStateCopyWith(_SetNewPasswordFormState value, $Res Function(_SetNewPasswordFormState) _then) = __$SetNewPasswordFormStateCopyWithImpl;
@override @useResult
$Res call({
 PasswordInput password, ConfirmPasswordInput confirmPassword
});




}
/// @nodoc
class __$SetNewPasswordFormStateCopyWithImpl<$Res>
    implements _$SetNewPasswordFormStateCopyWith<$Res> {
  __$SetNewPasswordFormStateCopyWithImpl(this._self, this._then);

  final _SetNewPasswordFormState _self;
  final $Res Function(_SetNewPasswordFormState) _then;

/// Create a copy of SetNewPasswordFormState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? password = null,Object? confirmPassword = null,}) {
  return _then(_SetNewPasswordFormState(
password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as PasswordInput,confirmPassword: null == confirmPassword ? _self.confirmPassword : confirmPassword // ignore: cast_nullable_to_non_nullable
as ConfirmPasswordInput,
  ));
}


}

// dart format on
