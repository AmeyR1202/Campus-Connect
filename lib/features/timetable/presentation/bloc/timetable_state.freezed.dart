// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'timetable_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TimetableState {

 List<LectureEntity> get lectures; DayOfWeek get selectedDay; bool get isLoading; bool get isSyncing; TimetableFailures? get failure; bool get isSubmitting;
/// Create a copy of TimetableState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimetableStateCopyWith<TimetableState> get copyWith => _$TimetableStateCopyWithImpl<TimetableState>(this as TimetableState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimetableState&&const DeepCollectionEquality().equals(other.lectures, lectures)&&(identical(other.selectedDay, selectedDay) || other.selectedDay == selectedDay)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isSyncing, isSyncing) || other.isSyncing == isSyncing)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(lectures),selectedDay,isLoading,isSyncing,failure,isSubmitting);

@override
String toString() {
  return 'TimetableState(lectures: $lectures, selectedDay: $selectedDay, isLoading: $isLoading, isSyncing: $isSyncing, failure: $failure, isSubmitting: $isSubmitting)';
}


}

/// @nodoc
abstract mixin class $TimetableStateCopyWith<$Res>  {
  factory $TimetableStateCopyWith(TimetableState value, $Res Function(TimetableState) _then) = _$TimetableStateCopyWithImpl;
@useResult
$Res call({
 List<LectureEntity> lectures, DayOfWeek selectedDay, bool isLoading, bool isSyncing, TimetableFailures? failure, bool isSubmitting
});




}
/// @nodoc
class _$TimetableStateCopyWithImpl<$Res>
    implements $TimetableStateCopyWith<$Res> {
  _$TimetableStateCopyWithImpl(this._self, this._then);

  final TimetableState _self;
  final $Res Function(TimetableState) _then;

/// Create a copy of TimetableState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lectures = null,Object? selectedDay = null,Object? isLoading = null,Object? isSyncing = null,Object? failure = freezed,Object? isSubmitting = null,}) {
  return _then(_self.copyWith(
lectures: null == lectures ? _self.lectures : lectures // ignore: cast_nullable_to_non_nullable
as List<LectureEntity>,selectedDay: null == selectedDay ? _self.selectedDay : selectedDay // ignore: cast_nullable_to_non_nullable
as DayOfWeek,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isSyncing: null == isSyncing ? _self.isSyncing : isSyncing // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as TimetableFailures?,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TimetableState].
extension TimetableStatePatterns on TimetableState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TimetableState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TimetableState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TimetableState value)  $default,){
final _that = this;
switch (_that) {
case _TimetableState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TimetableState value)?  $default,){
final _that = this;
switch (_that) {
case _TimetableState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<LectureEntity> lectures,  DayOfWeek selectedDay,  bool isLoading,  bool isSyncing,  TimetableFailures? failure,  bool isSubmitting)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TimetableState() when $default != null:
return $default(_that.lectures,_that.selectedDay,_that.isLoading,_that.isSyncing,_that.failure,_that.isSubmitting);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<LectureEntity> lectures,  DayOfWeek selectedDay,  bool isLoading,  bool isSyncing,  TimetableFailures? failure,  bool isSubmitting)  $default,) {final _that = this;
switch (_that) {
case _TimetableState():
return $default(_that.lectures,_that.selectedDay,_that.isLoading,_that.isSyncing,_that.failure,_that.isSubmitting);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<LectureEntity> lectures,  DayOfWeek selectedDay,  bool isLoading,  bool isSyncing,  TimetableFailures? failure,  bool isSubmitting)?  $default,) {final _that = this;
switch (_that) {
case _TimetableState() when $default != null:
return $default(_that.lectures,_that.selectedDay,_that.isLoading,_that.isSyncing,_that.failure,_that.isSubmitting);case _:
  return null;

}
}

}

/// @nodoc


class _TimetableState extends TimetableState {
  const _TimetableState({final  List<LectureEntity> lectures = const [], required this.selectedDay, this.isLoading = false, this.isSyncing = false, this.failure, this.isSubmitting = false}): _lectures = lectures,super._();
  

 final  List<LectureEntity> _lectures;
@override@JsonKey() List<LectureEntity> get lectures {
  if (_lectures is EqualUnmodifiableListView) return _lectures;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lectures);
}

@override final  DayOfWeek selectedDay;
@override@JsonKey() final  bool isLoading;
@override@JsonKey() final  bool isSyncing;
@override final  TimetableFailures? failure;
@override@JsonKey() final  bool isSubmitting;

/// Create a copy of TimetableState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TimetableStateCopyWith<_TimetableState> get copyWith => __$TimetableStateCopyWithImpl<_TimetableState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TimetableState&&const DeepCollectionEquality().equals(other._lectures, _lectures)&&(identical(other.selectedDay, selectedDay) || other.selectedDay == selectedDay)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isSyncing, isSyncing) || other.isSyncing == isSyncing)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_lectures),selectedDay,isLoading,isSyncing,failure,isSubmitting);

@override
String toString() {
  return 'TimetableState(lectures: $lectures, selectedDay: $selectedDay, isLoading: $isLoading, isSyncing: $isSyncing, failure: $failure, isSubmitting: $isSubmitting)';
}


}

/// @nodoc
abstract mixin class _$TimetableStateCopyWith<$Res> implements $TimetableStateCopyWith<$Res> {
  factory _$TimetableStateCopyWith(_TimetableState value, $Res Function(_TimetableState) _then) = __$TimetableStateCopyWithImpl;
@override @useResult
$Res call({
 List<LectureEntity> lectures, DayOfWeek selectedDay, bool isLoading, bool isSyncing, TimetableFailures? failure, bool isSubmitting
});




}
/// @nodoc
class __$TimetableStateCopyWithImpl<$Res>
    implements _$TimetableStateCopyWith<$Res> {
  __$TimetableStateCopyWithImpl(this._self, this._then);

  final _TimetableState _self;
  final $Res Function(_TimetableState) _then;

/// Create a copy of TimetableState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lectures = null,Object? selectedDay = null,Object? isLoading = null,Object? isSyncing = null,Object? failure = freezed,Object? isSubmitting = null,}) {
  return _then(_TimetableState(
lectures: null == lectures ? _self._lectures : lectures // ignore: cast_nullable_to_non_nullable
as List<LectureEntity>,selectedDay: null == selectedDay ? _self.selectedDay : selectedDay // ignore: cast_nullable_to_non_nullable
as DayOfWeek,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isSyncing: null == isSyncing ? _self.isSyncing : isSyncing // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as TimetableFailures?,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
