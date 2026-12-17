import 'package:campus_connect/core/entities/lecture_entity.dart';
import 'package:campus_connect/features/timetable/domain/failures/timetable_failures.dart';

/// Shared domain validation for creating and updating [LectureEntity] records.
abstract final class LectureValidator {
  static TimetableFailures? validate(LectureEntity lecture) {
    final trimmedName = lecture.subjectName.trim();
    if (trimmedName.isEmpty) {
      return const EmptySubjectNameFailure();
    }
    if (trimmedName.length < 2) {
      return const SubjectNameTooShortFailure();
    }
    if (lecture.startMinutes < 0 ||
        lecture.endMinutes > 1440 ||
        lecture.endMinutes <= lecture.startMinutes) {
      return const InvalidLectureTimeFailure();
    }
    return null;
  }
}
