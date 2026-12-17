import 'package:campus_connect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:campus_connect/features/timetable/domain/repositories/timetable_repository.dart';
import 'package:fpdart/fpdart.dart';

class SyncTimetableUsecase {
  final TimetableRepository _repository;

  const SyncTimetableUsecase(this._repository);

  Future<Either<TimetableFailures, Unit>> call({required String userId}) {
    return _repository.syncTimetable(userId: userId);
  }
}
