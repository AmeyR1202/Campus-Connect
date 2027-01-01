import 'package:campus_connect/core/entities/lecture_entity.dart';
import 'package:campus_connect/core/enums/day_of_week.dart';
import 'package:campus_connect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'timetable_state.freezed.dart';

@freezed
abstract class TimetableState with _$TimetableState {
  const TimetableState._();

  factory TimetableState.initial() => TimetableState(
    selectedDay: DayOfWeek.fromDateTime(DateTime.now()),
    isLoading: true,
  );
  List<LectureEntity> get lecturesForSelectedDay =>
      lectures.where((lecture) => lecture.day == selectedDay).toList();
  const factory TimetableState({
    @Default([]) List<LectureEntity> lectures,
    required DayOfWeek selectedDay,
    @Default(false) bool isLoading,
    @Default(false) bool isSyncing,
    TimetableFailures? failure,
    @Default(false) bool isSubmitting,
  }) = _TimetableState;
}
