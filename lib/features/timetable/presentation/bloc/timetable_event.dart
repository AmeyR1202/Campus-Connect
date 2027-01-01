import 'package:campus_connect/core/entities/lecture_entity.dart';
import 'package:campus_connect/core/enums/day_of_week.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'timetable_event.freezed.dart';

@freezed
class TimetableEvent with _$TimetableEvent {
  // start watching Drift + trigger initial sync
  const factory TimetableEvent.started(String userId) = Started;

  const factory TimetableEvent.daySelected(DayOfWeek day) = DaySelected;

  const factory TimetableEvent.lectureAdded(LectureEntity lecture) =
      LectureAdded;

  const factory TimetableEvent.lectureUpdated(LectureEntity lecture) =
      LectureUpdated;

  const factory TimetableEvent.lectureDeleted({
    required String userId,
    required String lectureId,
  }) = LectureDeleted;

  const factory TimetableEvent.syncRequested(String userId) = SyncRequested;
}
