import 'package:campus_connect/core/entities/lecture_entity.dart';
import 'package:campus_connect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:campus_connect/features/timetable/domain/repositories/timetable_repository.dart';
import 'package:fpdart/fpdart.dart';

class WatchLecturesUsecase {
  final TimetableRepository _repository;

  const WatchLecturesUsecase(this._repository);

  Stream<Either<TimetableFailures, List<LectureEntity>>> call({
    required String userId,
  }) {
    return _repository.watchLectures(userId: userId);
  }
}
