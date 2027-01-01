enum LectureType {
  lecture("Lecture"),
  tutorial("Tutorial"),
  lab("Lab");

  final String label;

  const LectureType(this.label);

  static LectureType fromName(String value) => LectureType.values.firstWhere(
    (t) => t.name == value.toLowerCase(),
    orElse: () => LectureType.lecture,
  );
}
