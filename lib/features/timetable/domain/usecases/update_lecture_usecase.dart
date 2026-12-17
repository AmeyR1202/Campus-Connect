import 'package:campus_connect/core/entities/lecture_entity.dart';
import 'package:campus_connect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:campus_connect/features/timetable/domain/repositories/timetable_repository.dart';
import 'package:campus_connect/features/timetable/domain/validators/lecture_validator.dart';
import 'package:fpdart/fpdart.dart';

class UpdateLectureUsecase {
  final TimetableRepository _repository;

  const UpdateLectureUsecase(this._repository);

  Future<Either<TimetableFailures, Unit>> call(LectureEntity lecture) async {
    final failure = LectureValidator.validate(lecture);
    if (failure != null) {
      return left(failure);
    }
    return _repository.updateLecture(lecture: lecture);
  }
}
