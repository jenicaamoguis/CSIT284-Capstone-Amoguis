
class ClassSchedule {
  final String? documentId;
  final String subjectCode;
  final String descriptiveTitle;
  final String section;
  final String room;
  final String instructor;
  final bool isOnline;
  final String classType;
  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;

  const ClassSchedule({
    this.documentId,
    required this.subjectCode,
    required this.descriptiveTitle,
    required this.section,
    required this.room,
    required this.instructor,
    required this.isOnline,
    required this.classType,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
  });

  int get startMinutes => startHour * 60 + startMinute;

  int get endMinutes => endHour * 60 + endMinute;

  String get timetableLabel => '$subjectCode-$section';

  String get locationLabel => isOnline ? 'ONLINE' : room;

  String get subject => descriptiveTitle;

  String get roomLabel => locationLabel;
}
