import 'package:campus_connect/core/entities/lecture_entity.dart';
import 'package:campus_connect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class TimetableRepository {
  Stream<Either<TimetableFailures, List<LectureEntity>>> watchLectures({
    required String userId,
  });

  Future<Either<TimetableFailures, Unit>> addLecture({
    required LectureEntity lecture,
  });

  Future<Either<TimetableFailures, Unit>> updateLecture({
    required LectureEntity lecture,
  });

  Future<Either<TimetableFailures, Unit>> deleteLecture({
    required String userId,
    required String lectureId,
  });

  Future<Either<TimetableFailures, Unit>> syncTimetable({
    required String userId,
  });
}
