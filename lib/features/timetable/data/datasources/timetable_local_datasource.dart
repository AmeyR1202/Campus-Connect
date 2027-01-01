import 'package:campus_connect/core/database/daos/timetable_dao.dart';
import 'package:campus_connect/core/enums/day_of_week.dart';
import 'package:campus_connect/features/timetable/data/models/lecture_model.dart';

abstract interface class TimetableLocalDatasource {
  Stream<List<LectureModel>> watchLectures(String userId);

  Future<bool> hasOverlap({
    required String userId,
    required DayOfWeek day,
    required int startMinutes,
    required int endMinutes,
    String? excludeLectureId,
  });

  Future<void> upsertLecture(LectureModel lecture, {bool isSynced = false});

  Future<void> cacheRemoteLectures(List<LectureModel> lectures);

  Future<void> markAsDeleted(String lectureId);

  Future<void> markAsSynced(String lectureId);

  Future<void> hardDeleteLecture(String lectureId);

  Future<void> hardDeleteMissingLectures({
    required String userId,
    required Set<String> remoteIds,
  });

  Future<List<({LectureModel lecture, bool isDeleted})>> getPendingSyncRows(
    String userId,
  );
}

class TimetableLocalDatasourceImpl implements TimetableLocalDatasource {
  final TimetableDao _dao;

  TimetableLocalDatasourceImpl(this._dao);

  @override
  Future<List<({LectureModel lecture, bool isDeleted})>> getPendingSyncRows(
    String userId,
  ) async {
    final rows = await _dao.getUnsyncedLectures(userId);
    return rows
        .map(
          (row) =>
              (lecture: LectureModel.fromDrift(row), isDeleted: row.isDeleted),
        )
        .toList();
  }

  @override
  Future<void> hardDeleteMissingLectures({
    required String userId,
    required Set<String> remoteIds,
  }) async {
    await _dao.hardDeleteMissingLectures(userId: userId, remoteIds: remoteIds);
  }

  @override
  Future<void> hardDeleteLecture(String lectureId) async {
    await _dao.hardDeleteLecture(lectureId);
  }

  @override
  Future<void> markAsSynced(String lectureId) async {
    await _dao.markAsSynced(lectureId);
  }

  @override
  Future<void> markAsDeleted(String lectureId) async {
    await _dao.markAsDeleted(lectureId);
  }

  @override
  Future<void> cacheRemoteLectures(List<LectureModel> lectures) async {
    await _dao.cacheLectures(
      lectures
          .map((e) => e.toDriftCompanion(isSynced: true, isDeleted: false))
          .toList(),
    );
  }

  @override
  Future<void> upsertLecture(
    LectureModel lecture, {
    bool isSynced = false,
  }) async {
    await _dao.upsertLecture(lecture.toDriftCompanion(isSynced: isSynced));
  }

  @override
  Future<bool> hasOverlap({
    required String userId,
    required DayOfWeek day,
    required int startMinutes,
    required int endMinutes,
    String? excludeLectureId,
  }) async {
    return await _dao.hasOverlap(
      userId: userId,
      day: day.name,
      startMinutes: startMinutes,
      endMinutes: endMinutes,
      excludeLectureId: excludeLectureId,
    );
  }

  @override
  Stream<List<LectureModel>> watchLectures(String userId) {
    return _dao
        .watchAllLectures(userId)
        .map((rows) => rows.map(LectureModel.fromDrift).toList());
  }
}
