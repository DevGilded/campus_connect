typedef JsonMap = Map<String, dynamic>;

class ScheduleData {
  final JsonMap student;
  final List<DaySchedule> weeklySchedule;
  final JsonMap summary;

  const ScheduleData({
    required this.student,
    required this.weeklySchedule,
    required this.summary,
  });

  factory ScheduleData.fromJson(JsonMap json) => ScheduleData(
        student: json['student'] as JsonMap,
        weeklySchedule: (json['weekly_schedule'] as List)
            .map((d) => DaySchedule.fromJson(d))
            .toList(),
        summary: json['summary'] as JsonMap,
      );
}

class DaySchedule {
  final String day;
  final List<JsonMap> classes;

  const DaySchedule({required this.day, required this.classes});

  factory DaySchedule.fromJson(JsonMap json) => DaySchedule(
        day: json['day'] as String,
        classes: (json['classes'] as List).cast<JsonMap>(),
      );
}
