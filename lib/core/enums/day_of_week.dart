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
