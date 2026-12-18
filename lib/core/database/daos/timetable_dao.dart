import 'package:campus_connect/core/database/app_database.dart';
import 'package:campus_connect/core/database/tables/local_timetable_table.dart';
import 'package:drift/drift.dart';

part 'timetable_dao.g.dart';

@DriftAccessor(tables: [LocalTimetableTable])
class TimetableDao extends DatabaseAccessor<AppDatabase>
    with _$TimetableDaoMixin {
  TimetableDao(super.attachedDatabase);

  /// Reactive stream: UI updates automatically on local writes or background sync
  Stream<List<LocalTimetableTableData>> watchAllLectures(String userId) {
    return (select(localTimetableTable)
          ..where(
            (tbl) => tbl.userId.equals(userId) & tbl.isDeleted.equals(false),
          )
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.startMinutes)]))
        .watch();
  }

  /// Checks if a time slot overlaps an existing active lecture on the same day
  Future<bool> hasOverlap({
    required String userId,
    required String day,
    required int startMinutes,
    required int endMinutes,
    String? excludeLectureId,
  }) async {
    final query = select(localTimetableTable)
      ..where((tbl) {
        final sameSlot =
            tbl.userId.equals(userId) &
            tbl.day.equals(day) &
            tbl.isDeleted.equals(false) &
            tbl.startMinutes.isSmallerThanValue(endMinutes) &
            tbl.endMinutes.isBiggerThanValue(startMinutes);
        if (excludeLectureId == null) return sameSlot;
        return sameSlot & tbl.lectureId.equals(excludeLectureId).not();
      });
    final matches = await query.get();
    return matches.isNotEmpty;
  }

  /// Insert or update a single lecture
  Future<void> upsertLecture(LocalTimetableTableCompanion lecture) async {
    await into(localTimetableTable).insertOnConflictUpdate(lecture);
  }

  /// Batch-cache lectures pulled from Firestore
  Future<void> cacheLectures(List<LocalTimetableTableCompanion> list) async {
    await batch((b) {
      b.insertAllOnConflictUpdate(localTimetableTable, list);
    });
  }

  /// Soft-delete locally so sync can propagate the deletion when online
  Future<void> markAsDeleted(String lectureId) async {
    await (update(
      localTimetableTable,
    )..where((tbl) => tbl.lectureId.equals(lectureId))).write(
      LocalTimetableTableCompanion(
        isDeleted: const Value(true),
        isSynced: const Value(false),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> markAsSynced(String lectureId) async {
    await (update(localTimetableTable)
          ..where((tbl) => tbl.lectureId.equals(lectureId)))
        .write(const LocalTimetableTableCompanion(isSynced: Value(true)));
  }

  Future<void> hardDeleteLecture(String lectureId) async {
    await (delete(
      localTimetableTable,
    )..where((tbl) => tbl.lectureId.equals(lectureId))).go();
  }

  /// Reconciles remote deletes: removes synced rows that no longer exist in Firestore
  Future<void> hardDeleteMissingLectures({
    required String userId,
    required Set<String> remoteIds,
  }) async {
    final query = delete(localTimetableTable)
      ..where((tbl) {
        final syncedActive =
            tbl.userId.equals(userId) &
            tbl.isSynced.equals(true) &
            tbl.isDeleted.equals(false);
        if (remoteIds.isEmpty) return syncedActive;
        return syncedActive & tbl.lectureId.isNotIn(remoteIds);
      });
    await query.go();
  }

  Future<List<LocalTimetableTableData>> getUnsyncedLectures(String userId) {
    return (select(localTimetableTable)..where(
          (tbl) =>
              tbl.userId.equals(userId) &
              (tbl.isSynced.equals(false) | tbl.isDeleted.equals(true)),
        ))
        .get();
  }
}
