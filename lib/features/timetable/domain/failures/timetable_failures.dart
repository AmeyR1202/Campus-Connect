import 'package:campus_connect/core/error/failures.dart';

/// 1. EmptySubjectNameFailure
/// 2. InvalidLectureTimeFailure
/// 3. TimetableCacheFailure
/// 4. TimetableServerFailure
/// 5. LectureOverlapFailure
/// 6. SubjectNameTooShortFailure
sealed class TimetableFailures extends Failures {
  const TimetableFailures([super.message]);
}

class EmptySubjectNameFailure extends TimetableFailures {
  const EmptySubjectNameFailure([
    super.message = 'Subject name can\'t be empty',
  ]);
}

class InvalidLectureTimeFailure extends TimetableFailures {
  const InvalidLectureTimeFailure([
    super.message = 'End time should be greater than the start time',
  ]);
}

class LectureOverlapFailure extends TimetableFailures {
  const LectureOverlapFailure([
    super.message = 'Lecture overlaps with an existing one.',
  ]);
}

class TimetableServerFailure extends TimetableFailures {
  const TimetableServerFailure([
    super.message = 'Failed to sync timetable with server.',
  ]);
}

class TimetableCacheFailure extends TimetableFailures {
  const TimetableCacheFailure([
    super.message = 'Failed to read timetable from local storage.',
  ]);
}

class SubjectNameTooShortFailure extends TimetableFailures {
  const SubjectNameTooShortFailure([
    super.message = 'Subject name has to be more than 1 character',
  ]);
}
