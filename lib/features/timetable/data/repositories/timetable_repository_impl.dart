import 'package:campus_connect/core/entities/lecture_entity.dart';
import 'package:campus_connect/core/error/repository_guard.dart';
import 'package:campus_connect/features/timetable/data/datasources/timetable_local_datasource.dart';
import 'package:campus_connect/features/timetable/data/datasources/timetable_remote_datasource.dart';
import 'package:campus_connect/features/timetable/data/models/lecture_model.dart';
import 'package:campus_connect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:campus_connect/features/timetable/domain/repositories/timetable_repository.dart';
import 'package:fpdart/fpdart.dart';

class TimetableRepositoryImpl implements TimetableRepository {
  final TimetableLocalDatasource _localDatasource;
  final TimetableRemoteDatasource _remoteDatasource;

  TimetableRepositoryImpl(this._localDatasource, this._remoteDatasource);

  Future<Either<TimetableFailures, T>> _guard<T>(Future<T> Function() action) {
    return RepositoryGuard.guardRepository<TimetableFailures, T>(
      action,
      onFirebaseException: (e) => TimetableServerFailure(
        e.message ?? 'Failed to sync timetable with server.',
      ),
      onUnexpectedError: (e) => TimetableCacheFailure(e.toString()),
    );
  }

  Future<Either<TimetableFailures, Unit>> _saveLecture(
    LectureEntity lecture, {
    required bool isUpdate,
  }) {
    return _guard(() async {
      // 1. Call _localDatasource.hasOverlap(...)
      final isOverlap = await _localDatasource.hasOverlap(
        userId: lecture.userId,
        day: lecture.day,
        startMinutes: lecture.startMinutes,
        endMinutes: lecture.endMinutes,
        excludeLectureId: isUpdate ? lecture.lectureId : null,
      );
      //    (pass excludeLectureId: isUpdate ? lecture.lectureId : null)
      //    If true -> throw const LectureOverlapFailure();

      if (isOverlap) throw const LectureOverlapFailure();

      // 2. Convert LectureEntity -> LectureModel using LectureModel.fromEntity(lecture)

      final model = LectureModel.fromEntity(lecture);

      // 3. Save locally first: await _localDatasource.upsertLecture(model, isSynced: false)
      await _localDatasource.upsertLecture(model, isSynced: false);

      // 4. Inside try { ... } catch (_) {}:
      //    await _remoteDatasource.upsertLecture(model);
      //    await _localDatasource.markAsSynced(model.lectureId);
      try {
        await _remoteDatasource.upsertLecture(model);
        await _localDatasource.markAsSynced(model.lectureId);
      } catch (_) {
        // Offline or transient remote error: keep isSynced: false for later sync
      }
      return unit;
    });
  }

  @override
  Future<Either<TimetableFailures, Unit>> addLecture({
    required LectureEntity lecture,
  }) {
    return _saveLecture(lecture, isUpdate: false);
  }

  @override
  Future<Either<TimetableFailures, Unit>> deleteLecture({
    required String userId,
    required String lectureId,
  }) async {
    return _guard(() async {
      await _localDatasource.markAsDeleted(lectureId);
      try {
        await _remoteDatasource.deleteLecture(
          userId: userId,
          lectureId: lectureId,
        );
        await _localDatasource.hardDeleteLecture(lectureId);
      } catch (_) {}
      return unit;
    });
  }

  @override
  Future<Either<TimetableFailures, Unit>> syncTimetable({
    required String userId,
  }) {
    return _guard(() async {
      // 1. Fetch pending local rows (`getPendingSyncRows(userId)`).
      //    Each item is a Dart record: `({LectureModel lecture, bool isDeleted})`.
      final pendingLectures = await _localDatasource.getPendingSyncRows(userId);

      // 2. Loop through pending rows (`for (final row in pending)`):
      //    - If `row.isDeleted`: delete from `_remoteDatasource.deleteLecture(...)`,
      //      then remove locally via `_localDatasource.hardDeleteLecture(row.lecture.lectureId)`.
      //    - Else: push to `_remoteDatasource.upsertLecture(row.lecture)`,
      //      then mark synced via `_localDatasource.markAsSynced(row.lecture.lectureId)`.

      /// Pulling before pushing resurrects deleted items & overwrites offline edits.
      /// If you deleted a lecture offline (isDeleted = true) or edited it offline (isSynced = false)
      /// and called fetchLectures + cacheRemoteLectures first, Firestore still has the old version —
      /// so the local cache would resurrect the deleted lecture or overwrite your offline edit with stale server data.
      for (final row in pendingLectures) {
        if (row.isDeleted) {
          await _remoteDatasource.deleteLecture(
            userId: userId,
            lectureId: row.lecture.lectureId,
          );
          await _localDatasource.hardDeleteLecture(row.lecture.lectureId);
        } else {
          await _remoteDatasource.upsertLecture(row.lecture);
          await _localDatasource.markAsSynced(row.lecture.lectureId);
        }
      }
      // 3. Pull the latest remote lectures (`_remoteDatasource.fetchLectures(userId)`).

      final newRemoteLectures = await _remoteDatasource.fetchLectures(userId);

      // 4. Cache them locally (`_localDatasource.cacheRemoteLectures(remoteLectures)`).

      await _localDatasource.cacheRemoteLectures(newRemoteLectures);

      // 5. Build a `Set<String>` of remote lectureIds (using `.map((e) => e.lectureId).toSet()`
      //    or a `for` loop) and prune deleted remote items via
      //    `_localDatasource.hardDeleteMissingLectures(userId: userId, remoteIds: remoteIds)`.
      final remoteIds = newRemoteLectures.map((e) => e.lectureId).toSet();

      await _localDatasource.hardDeleteMissingLectures(
        userId: userId,
        remoteIds: remoteIds,
      );

      // 6. Return `unit`.
      return unit;
    });
  }

  @override
  Future<Either<TimetableFailures, Unit>> updateLecture({
    required LectureEntity lecture,
  }) {
    return _saveLecture(lecture, isUpdate: true);
  }

  @override
  Stream<Either<TimetableFailures, List<LectureEntity>>> watchLectures({
    required String userId,
  }) async* {
    try {
      await for (final lectures in _localDatasource.watchLectures(userId)) {
        yield Right(lectures);
      }
    } catch (e) {
      yield Left(TimetableCacheFailure(e.toString()));
    }
  }
}
