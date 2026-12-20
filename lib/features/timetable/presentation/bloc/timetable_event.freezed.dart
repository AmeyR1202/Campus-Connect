// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'timetable_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TimetableEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimetableEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TimetableEvent()';
}


}

/// @nodoc
class $TimetableEventCopyWith<$Res>  {
$TimetableEventCopyWith(TimetableEvent _, $Res Function(TimetableEvent) __);
}


/// Adds pattern-matching-related methods to [TimetableEvent].
extension TimetableEventPatterns on TimetableEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( Started value)?  started,TResult Function( DaySelected value)?  daySelected,TResult Function( LectureAdded value)?  lectureAdded,TResult Function( LectureUpdated value)?  lectureUpdated,TResult Function( LectureDeleted value)?  lectureDeleted,TResult Function( SyncRequested value)?  syncRequested,required TResult orElse(),}){
final _that = this;
switch (_that) {
case Started() when started != null:
return started(_that);case DaySelected() when daySelected != null:
return daySelected(_that);case LectureAdded() when lectureAdded != null:
return lectureAdded(_that);case LectureUpdated() when lectureUpdated != null:
return lectureUpdated(_that);case LectureDeleted() when lectureDeleted != null:
return lectureDeleted(_that);case SyncRequested() when syncRequested != null:
return syncRequested(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( Started value)  started,required TResult Function( DaySelected value)  daySelected,required TResult Function( LectureAdded value)  lectureAdded,required TResult Function( LectureUpdated value)  lectureUpdated,required TResult Function( LectureDeleted value)  lectureDeleted,required TResult Function( SyncRequested value)  syncRequested,}){
final _that = this;
switch (_that) {
case Started():
return started(_that);case DaySelected():
return daySelected(_that);case LectureAdded():
return lectureAdded(_that);case LectureUpdated():
return lectureUpdated(_that);case LectureDeleted():
return lectureDeleted(_that);case SyncRequested():
return syncRequested(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( Started value)?  started,TResult? Function( DaySelected value)?  daySelected,TResult? Function( LectureAdded value)?  lectureAdded,TResult? Function( LectureUpdated value)?  lectureUpdated,TResult? Function( LectureDeleted value)?  lectureDeleted,TResult? Function( SyncRequested value)?  syncRequested,}){
final _that = this;
switch (_that) {
case Started() when started != null:
return started(_that);case DaySelected() when daySelected != null:
return daySelected(_that);case LectureAdded() when lectureAdded != null:
return lectureAdded(_that);case LectureUpdated() when lectureUpdated != null:
return lectureUpdated(_that);case LectureDeleted() when lectureDeleted != null:
return lectureDeleted(_that);case SyncRequested() when syncRequested != null:
return syncRequested(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String userId)?  started,TResult Function( DayOfWeek day)?  daySelected,TResult Function( LectureEntity lecture)?  lectureAdded,TResult Function( LectureEntity lecture)?  lectureUpdated,TResult Function( String userId,  String lectureId)?  lectureDeleted,TResult Function( String userId)?  syncRequested,required TResult orElse(),}) {final _that = this;
switch (_that) {
case Started() when started != null:
return started(_that.userId);case DaySelected() when daySelected != null:
return daySelected(_that.day);case LectureAdded() when lectureAdded != null:
return lectureAdded(_that.lecture);case LectureUpdated() when lectureUpdated != null:
return lectureUpdated(_that.lecture);case LectureDeleted() when lectureDeleted != null:
return lectureDeleted(_that.userId,_that.lectureId);case SyncRequested() when syncRequested != null:
return syncRequested(_that.userId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String userId)  started,required TResult Function( DayOfWeek day)  daySelected,required TResult Function( LectureEntity lecture)  lectureAdded,required TResult Function( LectureEntity lecture)  lectureUpdated,required TResult Function( String userId,  String lectureId)  lectureDeleted,required TResult Function( String userId)  syncRequested,}) {final _that = this;
switch (_that) {
case Started():
return started(_that.userId);case DaySelected():
return daySelected(_that.day);case LectureAdded():
return lectureAdded(_that.lecture);case LectureUpdated():
return lectureUpdated(_that.lecture);case LectureDeleted():
return lectureDeleted(_that.userId,_that.lectureId);case SyncRequested():
return syncRequested(_that.userId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String userId)?  started,TResult? Function( DayOfWeek day)?  daySelected,TResult? Function( LectureEntity lecture)?  lectureAdded,TResult? Function( LectureEntity lecture)?  lectureUpdated,TResult? Function( String userId,  String lectureId)?  lectureDeleted,TResult? Function( String userId)?  syncRequested,}) {final _that = this;
switch (_that) {
case Started() when started != null:
return started(_that.userId);case DaySelected() when daySelected != null:
return daySelected(_that.day);case LectureAdded() when lectureAdded != null:
return lectureAdded(_that.lecture);case LectureUpdated() when lectureUpdated != null:
return lectureUpdated(_that.lecture);case LectureDeleted() when lectureDeleted != null:
return lectureDeleted(_that.userId,_that.lectureId);case SyncRequested() when syncRequested != null:
return syncRequested(_that.userId);case _:
  return null;

}
}

}

/// @nodoc


class Started implements TimetableEvent {
  const Started(this.userId);
  

 final  String userId;

/// Create a copy of TimetableEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StartedCopyWith<Started> get copyWith => _$StartedCopyWithImpl<Started>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Started&&(identical(other.userId, userId) || other.userId == userId));
}


@override
int get hashCode => Object.hash(runtimeType,userId);

@override
String toString() {
  return 'TimetableEvent.started(userId: $userId)';
}


}

/// @nodoc
abstract mixin class $StartedCopyWith<$Res> implements $TimetableEventCopyWith<$Res> {
  factory $StartedCopyWith(Started value, $Res Function(Started) _then) = _$StartedCopyWithImpl;
@useResult
$Res call({
 String userId
});




}
/// @nodoc
class _$StartedCopyWithImpl<$Res>
    implements $StartedCopyWith<$Res> {
  _$StartedCopyWithImpl(this._self, this._then);

  final Started _self;
  final $Res Function(Started) _then;

/// Create a copy of TimetableEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? userId = null,}) {
  return _then(Started(
null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class DaySelected implements TimetableEvent {
  const DaySelected(this.day);
  

 final  DayOfWeek day;

/// Create a copy of TimetableEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DaySelectedCopyWith<DaySelected> get copyWith => _$DaySelectedCopyWithImpl<DaySelected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DaySelected&&(identical(other.day, day) || other.day == day));
}


@override
int get hashCode => Object.hash(runtimeType,day);

@override
String toString() {
  return 'TimetableEvent.daySelected(day: $day)';
}


}

/// @nodoc
abstract mixin class $DaySelectedCopyWith<$Res> implements $TimetableEventCopyWith<$Res> {
  factory $DaySelectedCopyWith(DaySelected value, $Res Function(DaySelected) _then) = _$DaySelectedCopyWithImpl;
@useResult
$Res call({
 DayOfWeek day
});




}
/// @nodoc
class _$DaySelectedCopyWithImpl<$Res>
    implements $DaySelectedCopyWith<$Res> {
  _$DaySelectedCopyWithImpl(this._self, this._then);

  final DaySelected _self;
  final $Res Function(DaySelected) _then;

/// Create a copy of TimetableEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? day = null,}) {
  return _then(DaySelected(
null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DayOfWeek,
  ));
}


}

/// @nodoc


class LectureAdded implements TimetableEvent {
  const LectureAdded(this.lecture);
  

 final  LectureEntity lecture;

/// Create a copy of TimetableEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LectureAddedCopyWith<LectureAdded> get copyWith => _$LectureAddedCopyWithImpl<LectureAdded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LectureAdded&&(identical(other.lecture, lecture) || other.lecture == lecture));
}


@override
int get hashCode => Object.hash(runtimeType,lecture);

@override
String toString() {
  return 'TimetableEvent.lectureAdded(lecture: $lecture)';
}


}

/// @nodoc
abstract mixin class $LectureAddedCopyWith<$Res> implements $TimetableEventCopyWith<$Res> {
  factory $LectureAddedCopyWith(LectureAdded value, $Res Function(LectureAdded) _then) = _$LectureAddedCopyWithImpl;
@useResult
$Res call({
 LectureEntity lecture
});




}
/// @nodoc
class _$LectureAddedCopyWithImpl<$Res>
    implements $LectureAddedCopyWith<$Res> {
  _$LectureAddedCopyWithImpl(this._self, this._then);

  final LectureAdded _self;
  final $Res Function(LectureAdded) _then;

/// Create a copy of TimetableEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? lecture = null,}) {
  return _then(LectureAdded(
null == lecture ? _self.lecture : lecture // ignore: cast_nullable_to_non_nullable
as LectureEntity,
  ));
}


}

/// @nodoc


class LectureUpdated implements TimetableEvent {
  const LectureUpdated(this.lecture);
  

 final  LectureEntity lecture;

/// Create a copy of TimetableEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LectureUpdatedCopyWith<LectureUpdated> get copyWith => _$LectureUpdatedCopyWithImpl<LectureUpdated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LectureUpdated&&(identical(other.lecture, lecture) || other.lecture == lecture));
}


@override
int get hashCode => Object.hash(runtimeType,lecture);

@override
String toString() {
  return 'TimetableEvent.lectureUpdated(lecture: $lecture)';
}


}

/// @nodoc
abstract mixin class $LectureUpdatedCopyWith<$Res> implements $TimetableEventCopyWith<$Res> {
  factory $LectureUpdatedCopyWith(LectureUpdated value, $Res Function(LectureUpdated) _then) = _$LectureUpdatedCopyWithImpl;
@useResult
$Res call({
 LectureEntity lecture
});




}
/// @nodoc
class _$LectureUpdatedCopyWithImpl<$Res>
    implements $LectureUpdatedCopyWith<$Res> {
  _$LectureUpdatedCopyWithImpl(this._self, this._then);

  final LectureUpdated _self;
  final $Res Function(LectureUpdated) _then;

/// Create a copy of TimetableEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? lecture = null,}) {
  return _then(LectureUpdated(
null == lecture ? _self.lecture : lecture // ignore: cast_nullable_to_non_nullable
as LectureEntity,
  ));
}


}

/// @nodoc


class LectureDeleted implements TimetableEvent {
  const LectureDeleted({required this.userId, required this.lectureId});
  

 final  String userId;
 final  String lectureId;

/// Create a copy of TimetableEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LectureDeletedCopyWith<LectureDeleted> get copyWith => _$LectureDeletedCopyWithImpl<LectureDeleted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LectureDeleted&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.lectureId, lectureId) || other.lectureId == lectureId));
}


@override
int get hashCode => Object.hash(runtimeType,userId,lectureId);

@override
String toString() {
  return 'TimetableEvent.lectureDeleted(userId: $userId, lectureId: $lectureId)';
}


}

/// @nodoc
abstract mixin class $LectureDeletedCopyWith<$Res> implements $TimetableEventCopyWith<$Res> {
  factory $LectureDeletedCopyWith(LectureDeleted value, $Res Function(LectureDeleted) _then) = _$LectureDeletedCopyWithImpl;
@useResult
$Res call({
 String userId, String lectureId
});




}
/// @nodoc
class _$LectureDeletedCopyWithImpl<$Res>
    implements $LectureDeletedCopyWith<$Res> {
  _$LectureDeletedCopyWithImpl(this._self, this._then);

  final LectureDeleted _self;
  final $Res Function(LectureDeleted) _then;

/// Create a copy of TimetableEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? lectureId = null,}) {
  return _then(LectureDeleted(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,lectureId: null == lectureId ? _self.lectureId : lectureId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SyncRequested implements TimetableEvent {
  const SyncRequested(this.userId);
  

 final  String userId;

/// Create a copy of TimetableEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncRequestedCopyWith<SyncRequested> get copyWith => _$SyncRequestedCopyWithImpl<SyncRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncRequested&&(identical(other.userId, userId) || other.userId == userId));
}


@override
int get hashCode => Object.hash(runtimeType,userId);

@override
String toString() {
  return 'TimetableEvent.syncRequested(userId: $userId)';
}


}

/// @nodoc
abstract mixin class $SyncRequestedCopyWith<$Res> implements $TimetableEventCopyWith<$Res> {
  factory $SyncRequestedCopyWith(SyncRequested value, $Res Function(SyncRequested) _then) = _$SyncRequestedCopyWithImpl;
@useResult
$Res call({
 String userId
});




}
/// @nodoc
class _$SyncRequestedCopyWithImpl<$Res>
    implements $SyncRequestedCopyWith<$Res> {
  _$SyncRequestedCopyWithImpl(this._self, this._then);

  final SyncRequested _self;
  final $Res Function(SyncRequested) _then;

/// Create a copy of TimetableEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? userId = null,}) {
  return _then(SyncRequested(
null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
