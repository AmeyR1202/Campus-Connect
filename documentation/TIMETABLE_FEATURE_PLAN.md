# Campus Connect — Unified Offline-First Timetable & Attendance Plan

A joint architecture and implementation plan for **Timetable** and **Attendance** in `campus_connect`, built **offline-first from day 1** using the exact **Drift (SQLite) + Firestore + Workmanager Sync** architecture from `campus_connectt`—while eliminating the cross-feature coupling, data mismatches, and sync edge-case bugs from the older codebase and following [ARCHITECTURE_AND_LEARNINGS.md](ARCHITECTURE_AND_LEARNINGS.md).

---

## 0. Shared Offline-First Architecture & Lessons From `campus_connectt`

### 0.1 Why Plan Timetable & Attendance Together (Offline-First From Day 1)

In `campus_connectt`, Timetable and Attendance were built separately and retrofitted with Drift later. That caused **7 concrete bugs and redundancies** we fix upfront here:

| # | Problem in `campus_connectt` | Root Cause | Unified Fix in `campus_connect` |
| :--- | :--- | :--- | :--- |
| **1** | **Broken "Today's Lecture" Attendance Lookup** | `TimetablePage._markAttendance` built `lectureId` with `DateTime.toString()` while `LectureListWidget` built it with `DateFormat.jm()`, so `getAttendanceForLecture` missed existing marks. | One pure-Dart helper: `AttendanceIdHelper.recordId(date, lecture.lectureId)` → `"yyyy-MM-dd_<lectureId>"` used everywhere (Drift PK, Firestore Doc ID, UI lookup). |
| **2** | **Duplicate Subject Entries on Dashboard** | `TimetablePage` logged `subjectId = "$subjectName ($type)"` (e.g. `"DBMS (Lecture)"`), whereas `HomePage` passed plain `subjectName` (`"DBMS"`). | One canonical `lecture.subjectKey` getter (`"DBMS (Lecture)"`) on shared `LectureEntity` stored in both Drift and Firestore. |
| **3** | **Global Attendance List Overwritten** | Opening `SubjectHistoryPage` fired `FetchAttendanceEvent(subjectId)` which replaced `AttendanceState.attendance` with only one subject's logs. | Stream **all** attendance records from Drift (`watchAllAttendance(userId)`) into `AttendanceState.records`; filter history & today's cards via computed getters. |
| **4** | **`UpdateLectureEvent` == `AddAttendanceEvent`** | `AttendanceBloc` had two separate events and use cases that both called `upsertAttendance`. | Merge into a single idempotent `AttendanceMarked` event + `UpsertAttendanceUsecase`. |
| **5** | **No `userId` Scoping in Drift Tables** | Drift tables had no `userId` column, risking cross-user data leaks if User A logged out and User B logged in on the same device. | Every Drift table includes `userId`, all DAO queries filter by `userId`, and logout clears local tables (or keeps per-user rows isolated). |
| **6** | **Remote Deletions Never Propagated on Pull** | `syncData()` pull loop only inserted/updated remote docs into Drift—docs deleted on another device stayed as ghosts in SQLite. | In pull phase, any local row where `isSynced == true && isDeleted == false` that is missing from Firestore is hard-deleted locally. |
| **7** | **`EditBaseStatsSheet` Reset to `0` on Open** | Sheet initialized `_presentCount = 0` instead of reading existing `baseStats`. | Pre-fill steppers from `AttendanceState.baseStatsFor(subjectKey)`. |

---

### 0.2 Packages Needed

**Already in `pubspec.yaml`**:
- `flutter_bloc`, `bloc_concurrency`, `freezed`, `freezed_annotation`, `equatable`, `fpdart`, `cloud_firestore`, `firebase_auth`, `get_it`, `auto_route`

**To add to `pubspec.yaml` for Offline-First**:
- `drift` + `sqlite3_flutter_libs` + `path_provider` + `path` (local SQLite DB on background isolate)
- `drift_dev` in `dev_dependencies` (DAO + table codegen)
- `workmanager` (periodic 15-minute background sync when connected)
- `connectivity_plus` (optional: trigger immediate foreground sync when connectivity restores)

---

### 0.3 Shared Core Layer (`lib/core/`)

```text
lib/core/
├── constants/
│   └── attendance_constants.dart      # defaultTargetPercentage = 75.0
├── database/
│   ├── app_database.dart              # Drift AppDatabase (NativeDatabase.createInBackground)
│   ├── tables/
│   │   ├── local_timetable_table.dart
│   │   ├── local_attendance_table.dart
│   │   └── local_base_stats_table.dart
│   └── daos/
│       ├── timetable_dao.dart
│       ├── attendance_dao.dart
│       └── base_stats_dao.dart
├── entities/
│   ├── user_entity.dart               # (Existing)
│   └── lecture_entity.dart            # Shared LectureEntity + DayOfWeek + LectureType
├── services/
│   └── background_sync_service.dart   # Workmanager periodic sync (Timetable + Attendance)
└── utils/
    └── attendance_id_helper.dart      # dateKey("yyyy-MM-dd") & recordId("yyyy-MM-dd_<lectureId>")
```

### 0.4 Offline-First Data Flow (SSOT = Local Drift DB)

Every read and write follows the exact **Offline-First Single Source of Truth** pattern:

1. **Reads (Instant 0ms UI via Reactive Drift `.watch()` Streams)**:
   - UI & BLoCs **only** read from local Drift (`watchAllLectures`, `watchAllAttendance`, `watchAllBaseStats`).
   - Using Drift's `.watch()` streams instead of one-shot `.get()` means whenever local writes or background sync updates SQLite, the UI updates automatically with zero manual re-fetch events!
2. **Writes (Local-First + Optimistic Remote Push)**:
   - Write/update/soft-delete to Drift immediately with `isSynced = false` (and `isDeleted = true` for deletes).
   - Attempt remote Firestore write right away:
     - **If online & succeeds**: mark `isSynced = true` (or hard-delete locally on delete).
     - **If offline or fails**: fail silently on remote push; local data is already saved and `isSynced = false` queues it for `syncData()`.
3. **Sync Engine (`syncData(userId)` — Foreground & `BackgroundSyncService`)**:
   - **Push Phase**: Query all rows for `userId` where `isSynced == false || isDeleted == true`:
     - If `isDeleted == true`: delete doc in Firestore → hard-delete row in Drift.
     - Else: upsert doc in Firestore (`set`) → mark `isSynced = true` in Drift.
   - **Pull Phase**: Fetch all docs for `userId` from Firestore:
     - Insert docs missing locally (`isSynced = true`).
     - Update local rows **only if `local.isSynced == true`** (protects unsynced offline edits!).
     - Hard-delete local rows where `isSynced == true && isDeleted == false` if their ID no longer exists in Firestore.
4. **How `TimetableBloc` and `AttendanceBloc` Coordinate Without Coupling**:
   - Features **never** import each other (`ARCHITECTURE_AND_LEARNINGS.md` rule #3).
   - Both BLoCs are provided at root/shell, react to `AuthBloc` (`Authenticated` → start Drift `.watch()` + trigger `SyncRequested`, `Unauthenticated` → clear state & optionally wipe local synced cache).
   - A root `BlocListener<TimetableBloc, TimetableState>` forwards `state.subjectKeys` to `AttendanceBloc` via `TimetableSubjectsSynced(state.subjectKeys)`.

### 0.5 `AppDatabase` (`lib/core/database/app_database.dart`)

Start with `LocalTimetableTable` + `TimetableDao` in Part 1, then add `LocalAttendanceTable`, `LocalBaseStatsTable`, `AttendanceDao`, and `BaseStatsDao` in Part 2:

```dart
import 'dart:io';

import 'package:campus_connect/core/database/daos/timetable_dao.dart';
import 'package:campus_connect/core/database/tables/local_timetable_table.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    LocalTimetableTable,
    // Part 2 adds: LocalAttendanceTable, LocalBaseStatsTable
  ],
  daos: [
    TimetableDao,
    // Part 2 adds: AttendanceDao, BaseStatsDao
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          // Add explicit table/column migrations per version bump in production
        },
      );

  /// Clears a signed-out user's synced cache so another account never sees it.
  Future<void> clearSyncedUserData(String userId) async {
    await (delete(localTimetableTable)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(true)))
        .go();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'campus_connect.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
```
*(Accepting optional `QueryExecutor? executor` lets unit tests pass `NativeDatabase.memory()` cleanly.)*

---

# Part 1: Timetable Feature Plan

## 1.1 Folder Structure (`lib/features/timetable/`)

```text
lib/features/timetable/
├── domain/
│   ├── failures/
│   │   └── timetable_failures.dart
│   ├── repositories/
│   │   └── timetable_repository.dart
│   └── usecases/
│       ├── watch_lectures_usecase.dart
│       ├── add_lecture_usecase.dart
│       ├── update_lecture_usecase.dart
│       ├── delete_lecture_usecase.dart
│       └── sync_timetable_usecase.dart
├── data/
│   ├── datasources/
│   │   ├── local_timetable_datasource.dart
│   │   ├── local_timetable_datasource_impl.dart
│   │   └── firestore_timetable_datasource.dart
│   ├── models/
│   │   └── lecture_model.dart           # Extends LectureEntity (Firestore + Drift mapping)
│   └── repositories/
│       └── timetable_repository_impl.dart
└── presentation/
    ├── bloc/
    │   ├── timetable_bloc.dart
    │   ├── timetable_event.dart
    │   └── timetable_state.dart
    ├── pages/
    │   └── timetable_page.dart          # Weekly Mon–Sun management + day schedule
    └── widgets/
        ├── day_selector_bar.dart
        ├── lecture_card.dart
        └── add_edit_lecture_sheet.dart
```

## 1.2 Database Schemas (Drift + Firestore + Security Rules)

### A. Local Drift Table (`lib/core/database/tables/local_timetable_table.dart`)

Fixes `campus_connectt`'s `DateTime` bug by storing `startMinutes` and `endMinutes` (`int`), enabling clean SQL sorting and overlap/clash detection noted in your old code comments:

```dart
class LocalTimetableTable extends Table {
  TextColumn get lectureId => text()();
  TextColumn get userId => text()();
  TextColumn get subjectName => text()();
  TextColumn get subjectKey => text()();
  TextColumn get day => text()();          // 'mon'..'sun'
  TextColumn get type => text()();         // 'lecture' | 'lab' | 'tutorial'
  IntColumn get startMinutes => integer()(); // 0..1439
  IntColumn get endMinutes => integer()();   // 1..1440
  TextColumn get room => text().withDefault(const Constant(''))();

  // Offline-first sync metadata
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {lectureId};
}
```

### B. `TimetableDao` (`lib/core/database/daos/timetable_dao.dart`)

```dart
import 'package:campus_connect/core/database/app_database.dart';
import 'package:campus_connect/core/database/tables/local_timetable_table.dart';
import 'package:drift/drift.dart';

part 'timetable_dao.g.dart';

@DriftAccessor(tables: [LocalTimetableTable])
class TimetableDao extends DatabaseAccessor<AppDatabase>
    with _$TimetableDaoMixin {
  TimetableDao(super.db);

  /// Reactive stream: UI updates automatically on local writes or background sync
  Stream<List<LocalTimetableTableData>> watchAllLectures(String userId) {
    return (select(localTimetableTable)
          ..where((tbl) => tbl.userId.equals(userId) & tbl.isDeleted.equals(false))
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
        final sameSlot = tbl.userId.equals(userId) &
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
    await (update(localTimetableTable)
          ..where((tbl) => tbl.lectureId.equals(lectureId)))
        .write(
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
    await (delete(localTimetableTable)
          ..where((tbl) => tbl.lectureId.equals(lectureId)))
        .go();
  }

  /// Reconciles remote deletes: removes synced rows that no longer exist in Firestore
  Future<void> hardDeleteMissingLectures({
    required String userId,
    required Set<String> remoteIds,
  }) async {
    final query = delete(localTimetableTable)
      ..where((tbl) {
        final syncedActive = tbl.userId.equals(userId) &
            tbl.isSynced.equals(true) &
            tbl.isDeleted.equals(false);
        if (remoteIds.isEmpty) return syncedActive;
        return syncedActive & tbl.lectureId.isNotIn(remoteIds);
      });
    await query.go();
  }

  Future<List<LocalTimetableTableData>> getUnsyncedLectures(String userId) {
    return (select(localTimetableTable)
          ..where(
            (tbl) =>
                tbl.userId.equals(userId) &
                (tbl.isSynced.equals(false) | tbl.isDeleted.equals(true)),
          ))
        .get();
  }
}
```

### C. Cloud Firestore Collection: `users/{userId}/lectures/{lectureId}`

| Field | Type | Required | Notes |
| :--- | :--- | :--- | :--- |
| `lectureId` | `string` | Yes | UUID / Firestore `.doc().id` generated client-side so offline creates have a stable ID immediately. |
| `userId` | `string` | Yes | Owner UID (`request.auth.uid`); immutable. |
| `subjectName` | `string` | Yes | Trimmed (`1..80` chars), e.g., `"DBMS"`. |
| `subjectKey` | `string` | Yes | Canonical key from `LectureEntity.subjectKey`, e.g., `"DBMS (Lecture)"`. |
| `day` | `string` | Yes | `'mon' \| 'tue' \| 'wed' \| 'thu' \| 'fri' \| 'sat' \| 'sun'`. |
| `type` | `string` | Yes | `'lecture' \| 'lab' \| 'tutorial'`. |
| `startMinutes` | `int` | Yes | `0..1439` (e.g., `9:30 AM` = `570`). |
| `endMinutes` | `int` | Yes | `1..1440` (`endMinutes > startMinutes`). |
| `room` | `string` | Yes | Optional classroom/lab (`0..40` chars, default `""`). |
| `createdAt` | `timestamp` | Yes | `FieldValue.serverTimestamp()` on create; immutable. |
| `updatedAt` | `timestamp` | Yes | `FieldValue.serverTimestamp()`. |

*(Note: Generate `lectureId` client-side via `FirebaseFirestore.instance.collection('_').doc().id` before inserting into Drift so offline creations have an instant globally-unique Firestore doc ID without needing ID remapping during sync!)*

### D. Firestore Security Rules (`firestore.rules` inside `match /users/{userId}`)

```javascript
function isValidLecture(data, userId, lectureId) {
  let allowed = [
    'lectureId', 'userId', 'subjectName', 'subjectKey',
    'day', 'type', 'startMinutes', 'endMinutes', 'room',
    'createdAt', 'updatedAt'
  ];
  return data.keys().hasAll(allowed) &&
         data.keys().hasOnly(allowed) &&
         data.lectureId is string && data.lectureId == lectureId &&
         data.userId is string && data.userId == userId && data.userId == request.auth.uid &&
         data.subjectName is string && data.subjectName.size() >= 1 && data.subjectName.size() <= 80 &&
         data.subjectKey is string && data.subjectKey.size() >= 1 && data.subjectKey.size() <= 100 &&
         data.day in ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'] &&
         data.type in ['lecture', 'lab', 'tutorial'] &&
         data.startMinutes is int && data.startMinutes >= 0 && data.startMinutes < 1440 &&
         data.endMinutes is int && data.endMinutes > data.startMinutes && data.endMinutes <= 1440 &&
         data.room is string && data.room.size() <= 40 &&
         data.createdAt is timestamp &&
         data.updatedAt is timestamp;
}

match /lectures/{lectureId} {
  allow read: if isOwner(userId);
  allow create: if isOwner(userId) && isValidLecture(request.resource.data, userId, lectureId);
  allow update: if isOwner(userId) &&
                   !request.resource.data.diff(resource.data).affectedKeys()
                     .hasAny(['lectureId', 'userId', 'createdAt']) &&
                   isValidLecture(request.resource.data, userId, lectureId);
  allow delete: if isOwner(userId);
}
```

## 1.3 Domain Layer (Shared Entity, Failures, Repository, Use Cases)

### Shared Entity (`lib/core/entities/lecture_entity.dart`)

```dart
enum DayOfWeek {
  mon('Mon', 'Monday', DateTime.monday),
  tue('Tue', 'Tuesday', DateTime.tuesday),
  wed('Wed', 'Wednesday', DateTime.wednesday),
  thu('Thu', 'Thursday', DateTime.thursday),
  fri('Fri', 'Friday', DateTime.friday),
  sat('Sat', 'Saturday', DateTime.saturday),
  sun('Sun', 'Sunday', DateTime.sunday);

  final String shortLabel;
  final String fullLabel;
  final int weekday;
  const DayOfWeek(this.shortLabel, this.fullLabel, this.weekday);

  static DayOfWeek fromDateTime(DateTime date) =>
      DayOfWeek.values.firstWhere((d) => d.weekday == date.weekday);

  static DayOfWeek fromName(String value) => DayOfWeek.values.firstWhere(
        (d) => d.name == value.toLowerCase(),
        orElse: () => DayOfWeek.mon,
      );
}

enum LectureType {
  lecture('Lecture'),
  lab('Lab'),
  tutorial('Tutorial');

  final String label;
  const LectureType(this.label);

  static LectureType fromName(String value) => LectureType.values.firstWhere(
        (t) => t.name == value.toLowerCase(),
        orElse: () => LectureType.lecture,
      );
}

class LectureEntity extends Equatable {
  final String lectureId;
  final String userId;
  final String subjectName;
  final DayOfWeek day;
  final LectureType type;
  final int startMinutes;
  final int endMinutes;
  final String room;
  final DateTime? updatedAt;

  const LectureEntity({
    required this.lectureId,
    required this.userId,
    required this.subjectName,
    required this.day,
    required this.type,
    required this.startMinutes,
    required this.endMinutes,
    this.room = '',
    this.updatedAt,
  });

  /// Canonical key shared across Timetable, Attendance, and BaseStats
  String get subjectKey => '${subjectName.trim()} (${type.label})';

  int get durationMinutes => endMinutes - startMinutes;
  // + copyWith & props
}
```

### Failures (`lib/features/timetable/domain/failures/timetable_failures.dart`)
- `sealed class TimetableFailures extends Failures`
- `EmptySubjectNameFailure`
- `InvalidLectureTimeFailure`
- `TimetableCacheFailure` (local SQLite failure)
- `TimetableServerFailure`

### Repository Contract & 5 Use Cases

| Old (`campus_connectt`) | New (`campus_connect`) | Change |
| :--- | :--- | :--- |
| `GetAllLecturesUsecase` + `GetLecturesForDayUsecase` | `WatchLecturesUsecase` | Reactive Drift stream `Stream<Either<TimetableFailures, List<LectureEntity>>>` |
| `AddLectureUsecase` | `AddLectureUsecase` | Validates input → saves to Drift (`isSynced: false`) → optimistic Firestore push |
| `UpdateLectureUsecase` | `UpdateLectureUsecase` | Validates input → updates Drift (`isSynced: false`) → optimistic Firestore push |
| `DeleteLectureUsecase` | `DeleteLectureUsecase` | Soft-deletes in Drift → attempts Firestore delete → hard-deletes locally if online |
| `SyncTimetableUsecase` | `SyncTimetableUsecase` | Push unsynced/deleted → Pull remote → Clean up remotely deleted rows |

## 1.4 Data Layer (`LectureModel`, Datasources, Repository)

- **`LectureModel extends LectureEntity`** (Polymorphic Inheritance):
  - `fromFirestore(Map<String, dynamic> json, String docId)`
  - `fromDrift(LocalTimetableTableData row)`
  - `toFirestoreForUpsert()` (sets `createdAt: serverTimestamp()` on initial push or uses `SetOptions(merge: true)` / explicit `create` vs `update`)
  - `toDriftCompanion({required bool isSynced, bool isDeleted = false})`
- **`LocalTimetableDatasource`**: wraps `TimetableDao` (`watchAllLectures`, `upsertLecture`, `cacheLectures`, `markAsDeleted`, `markAsSynced`, `hardDeleteLecture`, `hardDeleteMissingLectures`, `getUnsyncedLectures`).
- **`FirestoreTimetableDatasource`**: `getAllLectures(userId)`, `upsertLecture(model)`, `deleteLecture(userId, lectureId)`.
- **`TimetableRepositoryImpl`**: Coordinates Local + Remote using `_guard` and implements the full Push + Pull + Remote-Delete Reconciliation in `syncData`.

## 1.5 Presentation Layer: Events, State & UI

### Event Comparison (`campus_connectt` → `campus_connect`)

| Old `TimetableEvent` | New `TimetableEvent` | Reason |
| :--- | :--- | :--- |
| `GetAllLecturesEvent` + `GetLecturesForDayEvent` | `TimetableWatchRequested(userId)` | Subscribes to Drift `.watch()` stream via `emit.forEach` (`restartable()`) |
| *(tab state trapped in `ManageTimetablePage`)* | `TimetableDaySelected(day)` | Selected day lives in BLoC state |
| `AddLectureEvent` | `AddLectureSubmitted(lecture)` | `droppable()` prevents double-tap duplicates |
| `UpdateLectureEvent` | `UpdateLectureSubmitted(lecture)` | `droppable()` |
| `DeleteLectureEvent` | `DeleteLectureSubmitted(userId, lectureId)` | `droppable()` |
| `SyncDataEvent` | `TimetableSyncRequested(userId)` | Runs `SyncTimetableUsecase` silently; Drift `.watch()` refreshes UI automatically |
| *(missing)* | `TimetableCleared()` | Resets state on logout |

### `TimetableState` (`lib/features/timetable/presentation/bloc/timetable_state.dart`)

```dart
enum TimetableStatus { initial, loading, loaded, failure }

@freezed
abstract class TimetableState with _$TimetableState {
  const TimetableState._();

  const factory TimetableState({
    @Default(TimetableStatus.initial) TimetableStatus status,
    @Default([]) List<LectureEntity> lectures,
    required DayOfWeek selectedDay,
    @Default(false) bool isMutating,
    @Default(false) bool isSyncing,
    TimetableFailures? failure,
  }) = _TimetableState;

  factory TimetableState.initial() =>
      TimetableState(selectedDay: DayOfWeek.fromDateTime(DateTime.now()));

  List<LectureEntity> get selectedDayLectures =>
      lectures.where((l) => l.day == selectedDay).toList()
        ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));

  List<LectureEntity> get todayLectures {
    final today = DayOfWeek.fromDateTime(DateTime.now());
    return lectures.where((l) => l.day == today).toList()
      ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
  }

  /// Passed to AttendanceBloc whenever lectures change
  List<String> get subjectKeys =>
      lectures.map((l) => l.subjectKey).toSet().toList()..sort();
}
```

---

# Part 2: Attendance Feature Plan

## 2.1 Folder Structure (`lib/features/attendance/`)

```text
lib/features/attendance/
├── domain/
│   ├── entities/
│   │   ├── attendance_entity.dart
│   │   ├── subject_base_stats_entity.dart
│   │   └── subject_stats_entity.dart
│   ├── failures/
│   │   └── attendance_failures.dart
│   ├── repositories/
│   │   └── attendance_repository.dart
│   └── usecases/
│       ├── watch_attendance_records_usecase.dart
│       ├── watch_base_stats_usecase.dart
│       ├── upsert_attendance_usecase.dart
│       ├── set_base_stats_usecase.dart
│       ├── calculate_subject_stats_usecase.dart
│       └── sync_attendance_usecase.dart
├── data/
│   ├── datasources/
│   │   ├── local_attendance_datasource.dart
│   │   ├── local_attendance_datasource_impl.dart
│   │   └── firestore_attendance_datasource.dart
│   ├── models/
│   │   ├── attendance_model.dart
│   │   └── subject_base_stats_model.dart
│   └── repositories/
│       └── attendance_repository_impl.dart
└── presentation/
    ├── bloc/
    │   ├── attendance_bloc.dart
    │   ├── attendance_event.dart
    │   └── attendance_state.dart
    ├── pages/
    │   ├── attendance_page.dart         # Overall stats + Today's check-in + Subject cards
    │   ├── subject_details_page.dart    # Filtered Safe / Danger subjects
    │   └── subject_history_page.dart    # Per-subject log editing
    └── widgets/
        ├── today_lecture_attendance_card.dart
        └── edit_base_stats_sheet.dart
```

## 2.2 Database Schemas (Drift + Firestore + Security Rules)

### Shared ID & Constants Helpers (`lib/core/`)

```dart
// lib/core/constants/attendance_constants.dart
abstract final class AttendanceConstants {
  static const double defaultTargetPercentage = 75.0;
}

// lib/core/utils/attendance_id_helper.dart
abstract final class AttendanceIdHelper {
  static String dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Canonical PK & Firestore Doc ID: "2026-12-16_xK9pLm2q"
  static String recordId({required DateTime date, required String lectureId}) =>
      '${dateKey(date)}_$lectureId';

  /// Safe Firestore/Drift key for base_stats (avoids '/' in subject names)
  static String baseStatsId({required String userId, required String subjectKey}) =>
      '${userId}_${Uri.encodeComponent(subjectKey)}';
}
```

### A. Local Drift Tables

**1. `LocalAttendanceTable` (`lib/core/database/tables/local_attendance_table.dart`)**:
```dart
class LocalAttendanceTable extends Table {
  TextColumn get recordId => text()();    // "yyyy-MM-dd_<lectureId>"
  TextColumn get userId => text()();
  TextColumn get lectureId => text()();
  TextColumn get subjectKey => text()();  // Canonical "DBMS (Lecture)"
  TextColumn get dateKey => text()();     // "yyyy-MM-dd"
  TextColumn get status => text()();      // 'present' | 'absent' | 'cancelled'
  DateTimeColumn get markedAt => dateTime()();

  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {recordId};
}
```

**2. `LocalBaseStatsTable` (`lib/core/database/tables/local_base_stats_table.dart`)**:
```dart
class LocalBaseStatsTable extends Table {
  TextColumn get baseStatsId => text()();
  TextColumn get userId => text()();
  TextColumn get subjectKey => text()();
  IntColumn get attended => integer().withDefault(const Constant(0))();
  IntColumn get missed => integer().withDefault(const Constant(0))();
  IntColumn get cancelled => integer().withDefault(const Constant(0))();

  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {baseStatsId};
}
```

### B. `AttendanceDao` & `BaseStatsDao`
- `watchAllAttendance(String userId)` → `Stream<List<LocalAttendanceTableData>>` (filters `userId == uid & isDeleted == false`).
- `upsertAttendance(companion)`, `cacheAttendance(list)`, `markAsSynced(recordId)`, `getUnsyncedRecords(userId)`, `hardDeleteMissingRecords(userId, remoteIds)`.
- `watchAllBaseStats(String userId)` → `Stream<List<LocalBaseStatsTableData>>`.
- `upsertBaseStats(companion)`, `cacheBaseStats(list)`, `markAsSynced(baseStatsId)`, `getUnsyncedRecords(userId)`.

### C. Cloud Firestore Collections

1. **`users/{userId}/attendance/{recordId}`**:
   - `recordId` (`string`, matches doc ID `"yyyy-MM-dd_<lectureId>"`), `userId` (`string`), `lectureId` (`string`), `subjectKey` (`string`), `dateKey` (`string`), `status` (`'present' | 'absent' | 'cancelled'`), `markedAt` (`timestamp`).
2. **`users/{userId}/base_stats/{baseStatsId}`**:
   - `baseStatsId` (`string`, matches doc ID), `userId` (`string`), `subjectKey` (`string`), `attended` (`int >= 0`), `missed` (`int >= 0`), `cancelled` (`int >= 0`), `updatedAt` (`timestamp`).

### D. Firestore Security Rules (`firestore.rules` inside `match /users/{userId}`)

```javascript
function isValidAttendanceRecord(data, userId, recordId) {
  let allowed = ['recordId', 'userId', 'lectureId', 'subjectKey', 'dateKey', 'status', 'markedAt'];
  return data.keys().hasAll(allowed) &&
         data.keys().hasOnly(allowed) &&
         data.recordId is string && data.recordId == recordId &&
         data.userId is string && data.userId == userId && data.userId == request.auth.uid &&
         data.lectureId is string && data.lectureId.size() >= 1 &&
         data.subjectKey is string && data.subjectKey.size() >= 1 && data.subjectKey.size() <= 100 &&
         data.dateKey is string && data.dateKey.matches('^[0-9]{4}-[0-9]{2}-[0-9]{2}$') &&
         data.status in ['present', 'absent', 'cancelled'] &&
         data.markedAt is timestamp;
}

function isValidBaseStats(data, userId, docId) {
  let allowed = ['baseStatsId', 'userId', 'subjectKey', 'attended', 'missed', 'cancelled', 'updatedAt'];
  return data.keys().hasAll(allowed) &&
         data.keys().hasOnly(allowed) &&
         data.baseStatsId is string && data.baseStatsId == docId &&
         data.userId is string && data.userId == userId && data.userId == request.auth.uid &&
         data.subjectKey is string && data.subjectKey.size() >= 1 && data.subjectKey.size() <= 100 &&
         data.attended is int && data.attended >= 0 &&
         data.missed is int && data.missed >= 0 &&
         data.cancelled is int && data.cancelled >= 0 &&
         data.updatedAt is timestamp;
}

match /attendance/{recordId} {
  allow read: if isOwner(userId);
  allow create, update: if isOwner(userId) && isValidAttendanceRecord(request.resource.data, userId, recordId);
  allow delete: if isOwner(userId);
}

match /base_stats/{docId} {
  allow read: if isOwner(userId);
  allow create, update: if isOwner(userId) && isValidBaseStats(request.resource.data, userId, docId);
  allow delete: if isOwner(userId);
}
```

## 2.3 Domain Layer (Entities, Failures, Repository, Use Cases)

### Entities (`lib/features/attendance/domain/entities/`)
- **`AttendanceEntity`**: `recordId`, `userId`, `lectureId`, `subjectKey`, `dateKey`, `status` (`AttendanceStatus { present, absent, cancelled }`), `markedAt`.
- **`SubjectBaseStatsEntity`**: `baseStatsId`, `userId`, `subjectKey`, `attended`, `missed`, `cancelled`, `updatedAt`.
- **`SubjectStatsEntity`**: `subjectKey`, `attended`, `missed`, `cancelled`, `total` (`attended + missed`), `percentage`, `canBunk`, `mustAttend`, `bool get isSafe => percentage >= AttendanceConstants.defaultTargetPercentage`.

### Failures (`lib/features/attendance/domain/failures/attendance_failures.dart`)
- `sealed class AttendanceFailures extends Failures`
- `InvalidBaseStatsFailure`
- `AttendanceCacheFailure`
- `AttendanceServerFailure`

### Repository Contract & 6 Use Cases (Down from 8)

| Old (`campus_connectt`) | New (`campus_connect`) | Purpose |
| :--- | :--- | :--- |
| `GetAttendanceUsecase` + `GetAllAttendanceUsecase` | `WatchAttendanceRecordsUsecase` | Reactive Drift stream of all attendance logs for `userId` |
| `GetAllBaseStatsUsecase` | `WatchBaseStatsUsecase` | Reactive Drift stream of all base stats for `userId` |
| `AddAttendanceUsecase` + `UpdateAttendanceUsecase` | `UpsertAttendanceUsecase` | Local Drift save (`isSynced: false`) + optimistic Firestore push |
| `SetBaseStatsUsecase` | `SetBaseStatsUsecase` | Validates `>= 0` counts → Drift save + optimistic Firestore push |
| `GetDashboardStatsUsecase` | `CalculateSubjectStatsUsecase` | Pure Dart `call({records, baseStats, subjectKeys})` |
| `SyncAttendanceDataUsecase` | `SyncAttendanceUsecase` | Push + Pull + Remote-Delete Reconciliation for both tables |

## 2.4 Data Layer (Models, Datasources, Repository)

- **`AttendanceModel extends AttendanceEntity`**: `fromFirestore(json, docId)`, `fromDrift(LocalAttendanceTableData)`, `toFirestore()`, `toDriftCompanion({required bool isSynced, bool isDeleted = false})`.
- **`SubjectBaseStatsModel extends SubjectBaseStatsEntity`**: `fromFirestore(json, docId)`, `fromDrift(LocalBaseStatsTableData)`, `toFirestore()`, `toDriftCompanion({required bool isSynced, bool isDeleted = false})`.
- **`LocalAttendanceDatasource`**: wraps `AttendanceDao` + `BaseStatsDao`.
- **`FirestoreAttendanceDatasource`**: Firestore reads/writes for `attendance` and `base_stats`.
- **`AttendanceRepositoryImpl`**: offline-first writes + reactive Drift `.watch()` streams + `syncData(userId)`.

## 2.5 Presentation Layer: Events, State & UI

### Event Comparison (`campus_connectt` → `campus_connect`)

| Old `AttendanceEvent` | New `AttendanceEvent` | Reason |
| :--- | :--- | :--- |
| `FetchAttendanceEvent` + `FetchAllSubjectsStatsEvent` | `AttendanceWatchRequested(userId)` | Subscribes to both Drift `.watch()` streams (`records` & `baseStats`) via `restartable()` |
| `AddAttendanceEvent` + `UpdateLectureEvent` | `AttendanceMarked({userId, lecture, date, status})` | Single idempotent event using `AttendanceIdHelper.recordId`; `droppable()` |
| `SetBaseStatsEvent` | `BaseStatsUpdated({userId, subjectKey, attended, missed, cancelled})` | Validates & saves to Drift + optimistic remote push (`droppable()`) |
| `FetchAllSubjectsStatsEvent(timetableSubjects)` | `TimetableSubjectsSynced(subjectKeys)` | Triggered automatically by root `BlocListener<TimetableBloc, TimetableState>` |
| `SyncAttendanceDataEvent` | `AttendanceSyncRequested(userId)` | Runs `SyncAttendanceUsecase` silently; Drift `.watch()` refreshes UI |
| *(missing)* | `AttendanceCleared()` | Resets state on logout |

### `AttendanceState` (`lib/features/attendance/presentation/bloc/attendance_state.dart`)

```dart
enum AttendanceLoadStatus { initial, loading, loaded, failure }

@freezed
abstract class AttendanceState with _$AttendanceState {
  const AttendanceState._();

  const factory AttendanceState({
    @Default(AttendanceLoadStatus.initial) AttendanceLoadStatus status,
    @Default([]) List<AttendanceEntity> records,
    @Default([]) List<SubjectBaseStatsEntity> baseStats,
    @Default([]) List<String> timetableSubjectKeys,
    @Default([]) List<SubjectStatsEntity> subjectStats,
    @Default(false) bool isMutating,
    @Default(false) bool isSyncing,
    AttendanceFailures? failure,
  }) = _AttendanceState;

  AttendanceEntity? recordForLecture({
    required String lectureId,
    required DateTime date,
  }) {
    final targetId = AttendanceIdHelper.recordId(date: date, lectureId: lectureId);
    for (final r in records) {
      if (r.recordId == targetId) return r;
    }
    return null;
  }

  List<AttendanceEntity> historyForSubject(String subjectKey) => records
      .where((r) => r.subjectKey == subjectKey)
      .toList()
    ..sort((a, b) => b.dateKey.compareTo(a.dateKey));

  SubjectBaseStatsEntity? baseStatsFor(String subjectKey) {
    for (final b in baseStats) {
      if (b.subjectKey == subjectKey) return b;
    }
    return null;
  }

  List<SubjectStatsEntity> get safeSubjects =>
      subjectStats.where((s) => s.isSafe).toList();

  List<SubjectStatsEntity> get dangerSubjects =>
      subjectStats.where((s) => !s.isSafe).toList();

  int get totalClasses => subjectStats.fold(0, (sum, s) => sum + s.total);
  int get totalAttended => subjectStats.fold(0, (sum, s) => sum + s.attended);
  double get overallPercentage =>
      totalClasses == 0 ? 0.0 : (totalAttended / totalClasses) * 100;
}
```

### Background Sync (`lib/core/services/background_sync_service.dart`)
- Uses `workmanager` (15-minute periodic task with `NetworkType.connected`), matching `campus_connectt`:
  - Initializes Firebase + `initDependencies()` in background isolate.
  - Checks `FirebaseAuth.instance.currentUser?.uid`.
  - Runs `Future.wait([syncTimetable(userId: uid), syncAttendance(userId: uid)])`.

---

# Part 3: Unified Implementation Roadmap

1. **Dependencies & Core Setup**:
   - Add `drift`, `sqlite3_flutter_libs`, `path_provider`, `path`, `workmanager`, `drift_dev` to `pubspec.yaml`.
   - Create `core/constants/attendance_constants.dart`, `core/utils/attendance_id_helper.dart`, and `core/entities/lecture_entity.dart`.
   - Create `AppDatabase` + 3 tables (`LocalTimetableTable`, `LocalAttendanceTable`, `LocalBaseStatsTable`) + 3 DAOs (`TimetableDao`, `AttendanceDao`, `BaseStatsDao`) and run `build_runner`.
2. **Firestore Security Rules**:
   - Add `lectures`, `attendance`, and `base_stats` rules to `firestore.rules` and deploy.
3. **Feature 1 — Timetable (`lib/features/timetable/`)**:
   - Domain (failures, repo, 5 use cases) → Data (`LectureModel`, Local & Remote datasources, `TimetableRepositoryImpl`) → `TimetableBloc` → DI → `TimetablePage` + `AutoTabsScaffold` shell.
4. **Feature 2 — Attendance (`lib/features/attendance/`)**:
   - Domain (entities, failures, repo, 6 use cases) → Data (models, Local & Remote datasources, `AttendanceRepositoryImpl`) → `AttendanceBloc` → DI.
   - Wire root `BlocListener<TimetableBloc, TimetableState>` → `AttendanceBloc.add(TimetableSubjectsSynced(...))`.
   - Build `AttendancePage`, Today's check-in cards, `SubjectDetailsPage`, `SubjectHistoryPage`, and `EditBaseStatsSheet` (pre-populated from `state.baseStatsFor`).
5. **Background Sync & Home Dashboard**:
   - Wire `BackgroundSyncService.initialize()` in `main.dart` and trigger `SyncRequested` on auth/app start.
   - Replace placeholder `HomePage` with Summary cards (`overallPercentage`, `safeSubjects`, `dangerSubjects`, `todayLectures`), Today's check-in, and Bunk Planner.
6. **Tests**:
   - Drift in-memory DB (`NativeDatabase.memory()`) DAO + sync reconciliation tests (push, pull, remote-delete cleanup, `userId` isolation).
   - Unit tests for `AttendanceIdHelper`, `CalculateSubjectStatsUsecase`, `TimetableBloc`, and `AttendanceBloc`.
