import 'package:drift/drift.dart';

class LocalTimetableTable extends Table {
  TextColumn get lectureId => text()();
  TextColumn get userId => text()();
  TextColumn get subjectName => text()();
  TextColumn get subjectKey => text()();
  TextColumn get day => text()(); // 'mon'..'sun'
  TextColumn get type => text()(); // 'lecture' | 'lab' | 'tutorial'
  IntColumn get startMinutes => integer()();
  IntColumn get endMinutes => integer()();
  TextColumn get room => text().withDefault(const Constant(''))();

  // offline first sync flags
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {lectureId};
}
