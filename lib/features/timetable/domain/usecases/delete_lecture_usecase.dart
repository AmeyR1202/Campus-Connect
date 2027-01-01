import 'package:campus_connect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:campus_connect/features/timetable/domain/repositories/timetable_repository.dart';
import 'package:fpdart/fpdart.dart';

class DeleteLectureUsecase {
  final TimetableRepository _repository;

  const DeleteLectureUsecase(this._repository);

  Future<Either<TimetableFailures, Unit>> call({
    required String userId,
    required String lectureId,
  }) {
    return _repository.deleteLecture(
      userId: userId,
      lectureId: lectureId,
    );
  }
}
