# Campus Connect — Unified Offline-First Timetable & Attendance Plan

A joint architecture and implementation plan for **Timetable** and **Attendance** in `campus_connect`, built **offline-first from day 1** using the **Drift (SQLite) + Firestore + Workmanager Sync** architecture from `campus_connectt`—while eliminating the cross-feature coupling, data mismatches, and sync edge-case bugs from the older codebase and following [ARCHITECTURE_AND_LEARNINGS.md](ARCHITECTURE_AND_LEARNINGS.md).

## Table of Contents

- [0. Shared Offline-First Architecture & Lessons From `campus_connectt`](#0-shared-offline-first-architecture--lessons-from-campus_connectt)
- [Part 1: Timetable Feature Plan](#part-1-timetable-feature-plan)
- [Part 2: Attendance Feature Plan](#part-2-attendance-feature-plan)
- [Part 3: Unified Implementation Roadmap](#part-3-unified-implementation-roadmap)

---

## 0. Shared Offline-First Architecture & Lessons From `campus_connectt`

### 0.1 Why Plan Timetable & Attendance Together (Offline-First From Day 1)

In `campus_connectt`, Timetable and Attendance were built separately and retrofitted with Drift later. That caused **7 concrete bugs and redundancies** we fix upfront here:

| # | Problem in `campus_connectt` | Root Cause | Unified Fix in `campus_connect` |
| :- | :--- | :--- | :--- |
| 1 | Broken "Today's Lecture" attendance lookup | `TimetablePage._markAttendance` built `lectureId` via `DateTime.toString()` while `LectureListWidget` used `DateFormat.jm()`, causing lookup misses | Single pure-Dart helper `AttendanceIdHelper.recordId(date, lectureId)` → `yyyy-MM-dd_<lectureId>` used as Drift PK, Firestore Doc ID, and UI lookup key |
| 2 | Duplicate subject entries on dashboard | `TimetablePage` logged `"$subjectName ($type)"` (e.g. `"DBMS (Lecture)"`), whereas `HomePage` passed `"DBMS"` | Canonical `lecture.subjectKey` getter (`"DBMS (Lecture)"`) on shared `LectureEntity` stored in both Drift and Firestore |
| 3 | Global attendance list overwritten | `SubjectHistoryPage` fired `FetchAttendanceEvent(subjectId)` which replaced `AttendanceState.attendance` with one subject's logs | Stream all attendance records from Drift (`watchAllAttendance(userId)`) into `AttendanceState.records`; filter history and today's cards via computed getters |
| 4 | `UpdateLectureEvent` duplicated `AddAttendanceEvent` | Two separate events and use cases both called `upsertAttendance` | Merge into one idempotent `AttendanceMarked` event and `UpsertAttendanceUsecase` |
| 5 | No `userId` scoping in Drift tables | Drift tables lacked a `userId` column, risking cross-user leaks on account switch | Every Drift table includes `userId`, all DAO queries filter by `userId`, and logout clears/isolates local rows |
| 6 | Remote deletions never propagated on pull | `syncData()` pull loop only inserted/updated remote docs—docs deleted on another device stayed as ghosts in SQLite | In pull phase, hard-delete local rows where `isSynced == true && isDeleted == false` if missing from Firestore |
| 7 | `EditBaseStatsSheet` reset to `0` on open | Sheet initialized `_presentCount = 0` instead of reading existing `baseStats` | Pre-fill steppers from `AttendanceState.baseStatsFor(subjectKey)` |

### 0.2 Packages Needed

| Status | Packages | Purpose |
| :--- | :--- | :--- |
| Already in `pubspec.yaml` | `flutter_bloc`, `bloc_concurrency`, `freezed`, `freezed_annotation`, `equatable`, `fpdart`, `cloud_firestore`, `firebase_auth`, `get_it`, `auto_route` | State management, immutability, functional errors, Firebase, DI, routing |
| Add to `dependencies` | `drift`, `sqlite3_flutter_libs`, `path_provider`, `path` | Local SQLite DB on background isolate |
| Add to `dependencies` | `workmanager` | Periodic 15-minute background sync when connected |
| Add to `dependencies` | `connectivity_plus` *(optional)* | Trigger immediate foreground sync when connectivity restores |
| Add to `dev_dependencies` | `drift_dev` | DAO and table code generation |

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

| Phase | Scope | Behavior |
| :--- | :--- | :--- |
| Reads | Instant 0ms UI via Drift `.watch()` | UI & BLoCs only read from local Drift (`watchAllLectures`, `watchAllAttendance`, `watchAllBaseStats`). Local writes and background sync auto-refresh the UI with zero manual re-fetch events |
| Writes | Local-first + optimistic remote push | Write/update/soft-delete to Drift immediately with `isSynced = false` (`isDeleted = true` for deletes), then attempt Firestore write: mark `isSynced = true` (or hard-delete) on success, or leave queued on failure |
| Sync — Push | `syncData(userId)` | Query rows where `isSynced == false` or `isDeleted == true`: delete in Firestore then hard-delete in Drift if `isDeleted`, else `set` in Firestore and mark `isSynced = true` |
| Sync — Pull | `syncData(userId)` | Fetch all Firestore docs for `userId`: insert missing (`isSynced = true`), update local rows **only if `local.isSynced == true`**, and hard-delete local rows where `isSynced == true && isDeleted == false` if missing remotely |
| BLoC Coordination | Root / shell level | Features never import each other. Both BLoCs react to `AuthBloc` (`Authenticated` → `.watch()` + `SyncRequested`, `Unauthenticated` → clear state), and a root `BlocListener<TimetableBloc, TimetableState>` forwards `state.subjectKeys` to `AttendanceBloc` via `TimetableSubjectsSynced` |

---

## Part 1: Timetable Feature Plan

### 1.1 Folder Structure (`lib/features/timetable/`)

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

### 1.2 Database Schemas (Drift + Firestore + Security Rules)

#### A. Local Drift Table (`lib/core/database/tables/local_timetable_table.dart`)

Fixes `campus_connectt`'s `DateTime` bug by storing `startMinutes` and `endMinutes` (`int`), enabling clean SQL sorting and overlap/clash detection:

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

#### B. `TimetableDao` (`lib/core/database/daos/timetable_dao.dart`)

| Method | Query / Behavior |
| :--- | :--- |
| `watchAllLectures(String userId)` | `Stream<List<LocalTimetableTableData>>` where `userId == uid && isDeleted == false`, ordered by `startMinutes` ascending |
| `upsertLecture(companion)` | `insertOnConflictUpdate` |
| `cacheLectures(list)` | Batch `insertAllOnConflictUpdate` |
| `markAsDeleted(String lectureId)` | Sets `isDeleted = true`, `isSynced = false`, `updatedAt = now` |
| `markAsSynced(String lectureId)` | Sets `isSynced = true` |
| `hardDeleteLecture(String lectureId)` | Permanently deletes row from SQLite |
| `hardDeleteMissingLectures(String userId, Set<String> remoteIds)` | Deletes rows where `userId == uid && isSynced == true && isDeleted == false` and `lectureId` not in `remoteIds` |
| `getUnsyncedLectures(String userId)` | `where(userId == uid && (isSynced == false or isDeleted == true))` |

#### C. Cloud Firestore Collection: `users/{userId}/lectures/{lectureId}`

> [!NOTE]
> Generate `lectureId` client-side via `FirebaseFirestore.instance.collection('_').doc().id` before inserting into Drift so offline creations have an instant globally-unique Firestore doc ID without ID remapping during sync.

| Field | Type | Required | Constraints / Notes |
| :--- | :--- | :--- | :--- |
| `lectureId` | `string` | Yes | Client-generated Firestore `.doc().id` (immutable) |
| `userId` | `string` | Yes | Owner UID matching `request.auth.uid` (immutable) |
| `subjectName` | `string` | Yes | Trimmed (`1..80` chars), e.g., `"DBMS"` |
| `subjectKey` | `string` | Yes | Canonical key from `LectureEntity.subjectKey` (`1..100` chars), e.g., `"DBMS (Lecture)"` |
| `day` | `string` | Yes | One of: `mon`, `tue`, `wed`, `thu`, `fri`, `sat`, `sun` |
| `type` | `string` | Yes | One of: `lecture`, `lab`, `tutorial` |
| `startMinutes` | `int` | Yes | `0..1439` (e.g., `9:30 AM` = `570`) |
| `endMinutes` | `int` | Yes | `1..1440` (`endMinutes > startMinutes`) |
| `room` | `string` | Yes | Optional classroom/lab (`0..40` chars, default `""`) |
| `createdAt` | `timestamp` | Yes | `FieldValue.serverTimestamp()` on create (immutable) |
| `updatedAt` | `timestamp` | Yes | `FieldValue.serverTimestamp()` |

#### D. Firestore Security Rules (`firestore.rules` inside `match /users/{userId}`)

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

### 1.3 Domain Layer (Shared Entity, Failures, Repository, Use Cases)

#### Shared Entity (`lib/core/entities/lecture_entity.dart`)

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

#### Failures (`lib/features/timetable/domain/failures/timetable_failures.dart`)

Base type: `sealed class TimetableFailures extends Failures`

| Failure Class | Trigger Condition |
| :--- | :--- |
| `EmptySubjectNameFailure` | Subject name is blank after trimming |
| `InvalidLectureTimeFailure` | `endMinutes <= startMinutes` or out of `0..1440` bounds |
| `TimetableCacheFailure` | Local Drift SQLite read/write failure |
| `TimetableServerFailure` | Firestore or network sync failure |

#### Repository Contract & 5 Use Cases

| Old (`campus_connectt`) | New (`campus_connect`) | Responsibility |
| :--- | :--- | :--- |
| `GetAllLecturesUsecase` + `GetLecturesForDayUsecase` | `WatchLecturesUsecase` | Reactive Drift stream `Stream<Either<TimetableFailures, List<LectureEntity>>>` |
| `AddLectureUsecase` | `AddLectureUsecase` | Validates input → saves to Drift (`isSynced: false`) → optimistic Firestore push |
| `UpdateLectureUsecase` | `UpdateLectureUsecase` | Validates input → updates Drift (`isSynced: false`) → optimistic Firestore push |
| `DeleteLectureUsecase` | `DeleteLectureUsecase` | Soft-deletes in Drift → attempts Firestore delete → hard-deletes locally if online |
| `SyncTimetableUsecase` | `SyncTimetableUsecase` | Push unsynced/deleted → Pull remote → Clean up remotely deleted rows |

### 1.4 Data Layer (`LectureModel`, Datasources, Repository)

| Component | Responsibility |
| :--- | :--- |
| `LectureModel extends LectureEntity` | Polymorphic inheritance; provides `fromFirestore(json, docId)`, `fromDrift(LocalTimetableTableData)`, `toFirestoreForUpsert()` (sets `createdAt: serverTimestamp()` on create / `SetOptions(merge: true)`), and `toDriftCompanion({required bool isSynced, bool isDeleted = false})` |
| `LocalTimetableDatasource` | Wraps `TimetableDao` (`watchAllLectures`, `upsertLecture`, `cacheLectures`, `markAsDeleted`, `markAsSynced`, `hardDeleteLecture`, `hardDeleteMissingLectures`, `getUnsyncedLectures`) |
| `FirestoreTimetableDatasource` | `getAllLectures(userId)`, `upsertLecture(model)`, `deleteLecture(userId, lectureId)` |
| `TimetableRepositoryImpl` | Coordinates Local + Remote using `_guard` and implements full Push + Pull + Remote-Delete reconciliation in `syncData` |

### 1.5 Presentation Layer: Events & State

#### Event Comparison (`campus_connectt` → `campus_connect`)

| Old `TimetableEvent` | New `TimetableEvent` | Reason |
| :--- | :--- | :--- |
| `GetAllLecturesEvent` + `GetLecturesForDayEvent` | `TimetableWatchRequested(userId)` | Subscribes to Drift `.watch()` stream via `emit.forEach` (`restartable()`) |
| *(tab state trapped in `ManageTimetablePage`)* | `TimetableDaySelected(day)` | Selected day lives cleanly in BLoC state |
| `AddLectureEvent` | `AddLectureSubmitted(lecture)` | `droppable()` prevents double-tap duplicates |
| `UpdateLectureEvent` | `UpdateLectureSubmitted(lecture)` | `droppable()` |
| `DeleteLectureEvent` | `DeleteLectureSubmitted(userId, lectureId)` | `droppable()` |
| `SyncDataEvent` | `TimetableSyncRequested(userId)` | Runs `SyncTimetableUsecase` silently; Drift `.watch()` refreshes UI automatically |
| *(missing)* | `TimetableCleared()` | Resets state on logout |

#### `TimetableState` (`lib/features/timetable/presentation/bloc/timetable_state.dart`)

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

## Part 2: Attendance Feature Plan

### 2.1 Folder Structure (`lib/features/attendance/`)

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

### 2.2 Database Schemas (Drift + Firestore + Security Rules)

#### Shared ID & Constants Helpers (`lib/core/`)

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

#### A. Local Drift Tables

**1. `LocalAttendanceTable` (`lib/core/database/tables/local_attendance_table.dart`)**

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

**2. `LocalBaseStatsTable` (`lib/core/database/tables/local_base_stats_table.dart`)**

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

#### B. `AttendanceDao` & `BaseStatsDao`

| DAO | Method | Behavior |
| :--- | :--- | :--- |
| `AttendanceDao` | `watchAllAttendance(String userId)` | `Stream<List<LocalAttendanceTableData>>` filtering `userId == uid && isDeleted == false` |
| `AttendanceDao` | `upsertAttendance(companion)` / `cacheAttendance(list)` | Insert or update single/batch records |
| `AttendanceDao` | `markAsSynced(recordId)` | Sets `isSynced = true` |
| `AttendanceDao` | `getUnsyncedRecords(userId)` / `hardDeleteMissingRecords(userId, remoteIds)` | Sync push lookup and remote-delete cleanup |
| `BaseStatsDao` | `watchAllBaseStats(String userId)` | `Stream<List<LocalBaseStatsTableData>>` for `userId` |
| `BaseStatsDao` | `upsertBaseStats(companion)` / `cacheBaseStats(list)` | Insert or update single/batch base stats |
| `BaseStatsDao` | `markAsSynced(baseStatsId)` / `getUnsyncedRecords(userId)` | Sync status tracking and push lookup |

#### C. Cloud Firestore Collections

**1. `users/{userId}/attendance/{recordId}`**

| Field | Type | Required | Constraints / Notes |
| :--- | :--- | :--- | :--- |
| `recordId` | `string` | Yes | Matches doc ID (`yyyy-MM-dd_<lectureId>`); immutable |
| `userId` | `string` | Yes | Owner UID; immutable |
| `lectureId` | `string` | Yes | Timetable `lectureId` reference; immutable |
| `subjectKey` | `string` | Yes | Canonical key (`1..100` chars); immutable |
| `dateKey` | `string` | Yes | `"yyyy-MM-dd"` (10 chars); immutable |
| `status` | `string` | Yes | One of: `present`, `absent`, `cancelled` |
| `markedAt` | `timestamp` | Yes | `FieldValue.serverTimestamp()` |

**2. `users/{userId}/base_stats/{baseStatsId}`**

| Field | Type | Required | Constraints / Notes |
| :--- | :--- | :--- | :--- |
| `baseStatsId` | `string` | Yes | Matches doc ID (`${userId}_${Uri.encodeComponent(subjectKey)}`); immutable |
| `userId` | `string` | Yes | Owner UID; immutable |
| `subjectKey` | `string` | Yes | Canonical key (`1..100` chars) |
| `attended` | `int` | Yes | `>= 0` |
| `missed` | `int` | Yes | `>= 0` |
| `cancelled` | `int` | Yes | `>= 0` |
| `updatedAt` | `timestamp` | Yes | `FieldValue.serverTimestamp()` |

#### D. Firestore Security Rules (`firestore.rules` inside `match /users/{userId}`)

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

### 2.3 Domain Layer (Entities, Failures, Repository, Use Cases)

#### Entities (`lib/features/attendance/domain/entities/`)

| Entity | Fields / Computed Properties |
| :--- | :--- |
| `AttendanceEntity` | `recordId`, `userId`, `lectureId`, `subjectKey`, `dateKey`, `status` (`AttendanceStatus`: `present`, `absent`, `cancelled`), `markedAt` |
| `SubjectBaseStatsEntity` | `baseStatsId`, `userId`, `subjectKey`, `attended`, `missed`, `cancelled`, `updatedAt` |
| `SubjectStatsEntity` | `subjectKey`, `attended`, `missed`, `cancelled`, `total` (`attended + missed`), `percentage`, `canBunk`, `mustAttend`, and `isSafe` (`percentage >= AttendanceConstants.defaultTargetPercentage`) |

#### Failures (`lib/features/attendance/domain/failures/attendance_failures.dart`)

Base type: `sealed class AttendanceFailures extends Failures`

| Failure Class | Trigger Condition |
| :--- | :--- |
| `InvalidBaseStatsFailure` | Negative counts in base stats input |
| `AttendanceCacheFailure` | Local Drift SQLite read/write failure |
| `AttendanceServerFailure` | Firestore or network sync failure |

#### Repository Contract & 6 Use Cases (Down from 8)

| Old (`campus_connectt`) | New (`campus_connect`) | Purpose |
| :--- | :--- | :--- |
| `GetAttendanceUsecase` + `GetAllAttendanceUsecase` | `WatchAttendanceRecordsUsecase` | Reactive Drift stream of all attendance logs for `userId` |
| `GetAllBaseStatsUsecase` | `WatchBaseStatsUsecase` | Reactive Drift stream of all base stats for `userId` |
| `AddAttendanceUsecase` + `UpdateAttendanceUsecase` | `UpsertAttendanceUsecase` | Local Drift save (`isSynced: false`) + optimistic Firestore push |
| `SetBaseStatsUsecase` | `SetBaseStatsUsecase` | Validates `>= 0` counts → Drift save + optimistic Firestore push |
| `GetDashboardStatsUsecase` | `CalculateSubjectStatsUsecase` | Pure Dart `call({records, baseStats, subjectKeys})` |
| `SyncAttendanceDataUsecase` | `SyncAttendanceUsecase` | Push + Pull + Remote-Delete reconciliation for both tables |

### 2.4 Data Layer (Models, Datasources, Repository)

| Component | Responsibility |
| :--- | :--- |
| `AttendanceModel extends AttendanceEntity` | `fromFirestore(json, docId)`, `fromDrift(LocalAttendanceTableData)`, `toFirestore()`, `toDriftCompanion({required bool isSynced, bool isDeleted = false})` |
| `SubjectBaseStatsModel extends SubjectBaseStatsEntity` | `fromFirestore(json, docId)`, `fromDrift(LocalBaseStatsTableData)`, `toFirestore()`, `toDriftCompanion({required bool isSynced, bool isDeleted = false})` |
| `LocalAttendanceDatasource` | Wraps `AttendanceDao` + `BaseStatsDao` |
| `FirestoreAttendanceDatasource` | Firestore reads/writes for `attendance` and `base_stats` |
| `AttendanceRepositoryImpl` | Offline-first writes + reactive Drift `.watch()` streams + `syncData(userId)` |

### 2.5 Presentation Layer: Events, State & Background Sync

#### Event Comparison (`campus_connectt` → `campus_connect`)

| Old `AttendanceEvent` | New `AttendanceEvent` | Reason |
| :--- | :--- | :--- |
| `FetchAttendanceEvent` + `FetchAllSubjectsStatsEvent` | `AttendanceWatchRequested(userId)` | Subscribes to both Drift `.watch()` streams (`records` & `baseStats`) via `restartable()` |
| `AddAttendanceEvent` + `UpdateLectureEvent` | `AttendanceMarked({userId, lecture, date, status})` | Single idempotent event using `AttendanceIdHelper.recordId`; `droppable()` |
| `SetBaseStatsEvent` | `BaseStatsUpdated({userId, subjectKey, attended, missed, cancelled})` | Validates & saves to Drift + optimistic remote push (`droppable()`) |
| `FetchAllSubjectsStatsEvent(timetableSubjects)` | `TimetableSubjectsSynced(subjectKeys)` | Triggered automatically by root `BlocListener<TimetableBloc, TimetableState>` |
| `SyncAttendanceDataEvent` | `AttendanceSyncRequested(userId)` | Runs `SyncAttendanceUsecase` silently; Drift `.watch()` refreshes UI |
| *(missing)* | `AttendanceCleared()` | Resets state on logout |

#### `AttendanceState` (`lib/features/attendance/presentation/bloc/attendance_state.dart`)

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

#### Background Sync (`lib/core/services/background_sync_service.dart`)

| Setting / Step | Behavior |
| :--- | :--- |
| Scheduler | `workmanager` 15-minute periodic task with `NetworkType.connected` |
| Isolate setup | Initializes Firebase + `initDependencies()` inside background isolate |
| Auth check | Reads `FirebaseAuth.instance.currentUser?.uid` |
| Execution | Runs `Future.wait([syncTimetable(userId: uid), syncAttendance(userId: uid)])` |

---

## Part 3: Unified Implementation Roadmap

| Step | Area | Deliverables | Notes |
| :- | :--- | :--- | :--- |
| 1 | Dependencies & Core Setup | Add `drift`, `sqlite3_flutter_libs`, `path_provider`, `path`, `workmanager`, `drift_dev`; create `attendance_constants.dart`, `attendance_id_helper.dart`, `lecture_entity.dart`; create `AppDatabase` + 3 tables (`LocalTimetableTable`, `LocalAttendanceTable`, `LocalBaseStatsTable`) + 3 DAOs (`TimetableDao`, `AttendanceDao`, `BaseStatsDao`) | Run `build_runner` after creating tables and DAOs |
| 2 | Firestore Security Rules | Add `lectures`, `attendance`, and `base_stats` rules to `firestore.rules` and deploy | Enforce `userId == request.auth.uid` and schema validation |
| 3 | Feature 1 — Timetable (`lib/features/timetable/`) | Domain (failures, repo, 5 use cases) → Data (`LectureModel`, Local & Remote datasources, `TimetableRepositoryImpl`) → `TimetableBloc` → DI → `TimetablePage` + `AutoTabsScaffold` shell | Zero imports from `attendance` |
| 4 | Feature 2 — Attendance (`lib/features/attendance/`) | Domain (entities, failures, repo, 6 use cases) → Data (models, Local & Remote datasources, `AttendanceRepositoryImpl`) → `AttendanceBloc` → DI; wire root `BlocListener` from `TimetableBloc` → `TimetableSubjectsSynced`; build `AttendancePage`, Today's check-in cards, `SubjectDetailsPage`, `SubjectHistoryPage`, `EditBaseStatsSheet` | Pre-fill `EditBaseStatsSheet` from `state.baseStatsFor` |
| 5 | Background Sync & Home Dashboard | Wire `BackgroundSyncService.initialize()` in `main.dart` and trigger `SyncRequested` on auth/app start; replace placeholder `HomePage` with Summary cards (`overallPercentage`, `safeSubjects`, `dangerSubjects`, `todayLectures`), Today's check-in, and Bunk Planner | Reads both BLoCs via builders |
| 6 | Tests | Drift in-memory DB (`NativeDatabase.memory()`) DAO + sync reconciliation tests (push, pull, remote-delete cleanup, `userId` isolation); unit tests for `AttendanceIdHelper`, `CalculateSubjectStatsUsecase`, `TimetableBloc`, and `AttendanceBloc` | Verify offline edits survive pull phase |
