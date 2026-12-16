import 'package:campus_connect/features/timetable/domain/enums/day_of_week.dart';
import 'package:campus_connect/features/timetable/domain/enums/lecture_type.dart';
import 'package:equatable/equatable.dart';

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

  LectureEntity({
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

  LectureEntity copyWith({
    String? lectureId,
    String? userId,
    String? subjectName,
    DayOfWeek? day,
    LectureType? type,
    int? startMinutes,
    int? endMinutes,
    String? room,
    DateTime? updatedAt,
  }) {
    return LectureEntity(
      lectureId: lectureId ?? this.lectureId,
      userId: userId ?? this.userId,
      subjectName: subjectName ?? this.subjectName,
      day: day ?? this.day,
      type: type ?? this.type,
      room: room ?? this.room,
      updatedAt: updatedAt ?? this.updatedAt,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
    );
  }

  @override
  List<Object?> get props => [
    lectureId,
    userId,
    subjectName,
    day,
    type,
    room,
    updatedAt,
    startMinutes,
    endMinutes,
  ];
}
