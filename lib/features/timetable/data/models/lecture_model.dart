import 'package:campus_connect/core/database/app_database.dart';
import 'package:campus_connect/core/entities/lecture_entity.dart';
import 'package:campus_connect/core/enums/day_of_week.dart';
import 'package:campus_connect/core/enums/lecture_type.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';

class LectureModel extends LectureEntity {
  const LectureModel({
    required super.lectureId,
    required super.userId,
    required super.subjectName,
    required super.day,
    required super.type,
    required super.startMinutes,
    required super.endMinutes,
    super.room,
    super.updatedAt,
  });

  factory LectureModel.fromEntity(LectureEntity entity) {
    return LectureModel(
      lectureId: entity.lectureId,
      userId: entity.userId,
      subjectName: entity.subjectName,
      day: entity.day,
      type: entity.type,
      startMinutes: entity.startMinutes,
      endMinutes: entity.endMinutes,
      room: entity.room,
      updatedAt: entity.updatedAt,
    );
  }

  // raw SQLiterow to lecture model
  factory LectureModel.fromDrift(LocalTimetableTableData row) {
    return LectureModel(
      lectureId: row.lectureId,
      userId: row.userId,
      subjectName: row.subjectName,
      day: DayOfWeek.fromName(row.day),
      type: LectureType.fromName(row.type),
      startMinutes: row.startMinutes,
      endMinutes: row.endMinutes,
      room: row.room,
      updatedAt: row.updatedAt,
    );
  }

  // lecture model into drift db sqlite
  LocalTimetableTableCompanion toDriftCompanion({
    bool isSynced = false,
    bool isDeleted = false,
  }) {
    return LocalTimetableTableCompanion(
      subjectKey: Value(subjectKey),
      lectureId: Value(lectureId),
      userId: Value(userId),
      subjectName: Value(subjectName),
      day: Value(day.name),
      type: Value(type.name),
      startMinutes: Value(startMinutes),
      endMinutes: Value(endMinutes),
      room: Value(room),
      updatedAt: Value(updatedAt ?? DateTime.now()),
      isSynced: Value(isSynced),
      isDeleted: Value(isDeleted),
    );
  }

  // Firestore to LectureModel
  factory LectureModel.fromFirestore(Map<String, dynamic> json, String doctId) {
    return LectureModel(
      lectureId: json['lectureId'] as String? ?? doctId,
      userId: json['userId'] as String? ?? '',
      subjectName: json['subjectName'] as String? ?? '',
      day: DayOfWeek.fromName(json['day'] as String? ?? ''),
      type: LectureType.fromName(json['type'] as String? ?? ''),
      startMinutes: (json['startMinutes'] as num?)?.toInt() ?? 0,
      endMinutes: (json['endMinutes'] as num?)?.toInt() ?? 0,
      room: json['room'] as String? ?? '',
      updatedAt: (json['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  // Lecture Model to Firestore
  Map<String, dynamic> toFirestore({required bool isCreate}) {
    return {
      'lectureId': lectureId,
      'userId': userId,
      'subjectName': subjectName,
      'subjectKey': subjectKey,
      'day': day.name,
      'type': type.name,
      'startMinutes': startMinutes,
      'endMinutes': endMinutes,
      'room': room,
      'updatedAt': FieldValue.serverTimestamp(),
      if (isCreate) 'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
