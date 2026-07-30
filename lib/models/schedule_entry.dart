class ScheduleEntry {
  final String id;
  final String courseId;
  final String title;
  final int weekday;
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final String colorHex;

  const ScheduleEntry({
    required this.id,
    required this.courseId,
    required this.title,
    required this.weekday,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    required this.colorHex,
  });

  ScheduleEntry copyWith({
    String? courseId,
    String? title,
    int? weekday,
    int? startHour,
    int? startMinute,
    int? endHour,
    int? endMinute,
    String? colorHex,
  }) =>
      ScheduleEntry(
        id: id,
        courseId: courseId ?? this.courseId,
        title: title ?? this.title,
        weekday: weekday ?? this.weekday,
        startHour: startHour ?? this.startHour,
        startMinute: startMinute ?? this.startMinute,
        endHour: endHour ?? this.endHour,
        endMinute: endMinute ?? this.endMinute,
        colorHex: colorHex ?? this.colorHex,
      );

  DateTime startOnDate(DateTime date) =>
      DateTime(date.year, date.month, date.day, startHour, startMinute);

  DateTime endOnDate(DateTime date) =>
      DateTime(date.year, date.month, date.day, endHour, endMinute);

  Map<String, dynamic> toJson() => {
        'id': id,
        'courseId': courseId,
        'title': title,
        'weekday': weekday,
        'startHour': startHour,
        'startMinute': startMinute,
        'endHour': endHour,
        'endMinute': endMinute,
        'colorHex': colorHex,
      };

  factory ScheduleEntry.fromJson(Map<String, dynamic> json) => ScheduleEntry(
        id: json['id'] as String,
        courseId: json['courseId'] as String,
        title: json['title'] as String,
        weekday: json['weekday'] as int,
        startHour: json['startHour'] as int,
        startMinute: json['startMinute'] as int,
        endHour: json['endHour'] as int,
        endMinute: json['endMinute'] as int,
        colorHex: json['colorHex'] as String? ?? '#E0F2F1',
      );
}
