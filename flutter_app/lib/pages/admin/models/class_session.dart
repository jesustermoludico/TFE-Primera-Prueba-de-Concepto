import 'package:thinkeducation/models/course.dart';
import 'package:thinkeducation/models/teacher.dart';
import 'package:thinkeducation/models/educational_center.dart';
import 'package:thinkeducation/models/student.dart';

enum WeekDay {
  monday('Lunes', 1),
  tuesday('Martes', 2),
  wednesday('Miércoles', 3),
  thursday('Jueves', 4),
  friday('Viernes', 5),
  saturday('Sábado', 6),
  sunday('Domingo', 7);

  const WeekDay(this.displayName, this.dayNumber);
  final String displayName;
  final int dayNumber;
}

class TimeSlot {
  final int hour;
  final int minute;

  TimeSlot({
    required this.hour,
    required this.minute,
  });

  String get displayTime {
    final hourStr = hour.toString().padLeft(2, '0');
    final minuteStr = minute.toString().padLeft(2, '0');
    return '$hourStr:$minuteStr';
  }

  int get totalMinutes => hour * 60 + minute;

  Duration get duration => Duration(hours: hour, minutes: minute);

  bool isBefore(TimeSlot other) {
    return totalMinutes < other.totalMinutes;
  }

  bool isAfter(TimeSlot other) {
    return totalMinutes > other.totalMinutes;
  }

  TimeSlot addMinutes(int minutes) {
    final totalMin = totalMinutes + minutes;
    return TimeSlot(
      hour: totalMin ~/ 60,
      minute: totalMin % 60,
    );
  }

  int differenceInMinutes(TimeSlot other) {
    return other.totalMinutes - totalMinutes;
  }

  TimeSlot copyWith({
    int? hour,
    int? minute,
  }) {
    return TimeSlot(
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hour': hour,
      'minute': minute,
    };
  }

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      hour: json['hour'],
      minute: json['minute'],
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TimeSlot &&
           other.hour == hour &&
           other.minute == minute;
  }

  @override
  int get hashCode => hour.hashCode ^ minute.hashCode;
}

class ClassSession {
  final String id;
  final String subjectName;
  final Course course;
  final Teacher teacher;
  final EducationalCenter educationalCenter;
  final WeekDay weekDay;
  final TimeSlot startTime;
  final TimeSlot endTime;
  final List<Student> enrolledStudents;
  final String? classroom;
  final String? notes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  ClassSession({
    required this.id,
    required this.subjectName,
    required this.course,
    required this.teacher,
    required this.educationalCenter,
    required this.weekDay,
    required this.startTime,
    required this.endTime,
    required this.enrolledStudents,
    this.classroom,
    this.notes,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  int get enrolledStudentsCount => enrolledStudents.length;

  int get durationInMinutes => startTime.differenceInMinutes(endTime);

  String get timeRange => '${startTime.displayTime} - ${endTime.displayTime}';

  bool hasTimeConflict(ClassSession other) {
    if (weekDay != other.weekDay) return false;

    // Check if there's any overlap in time
    return !(endTime.isBefore(other.startTime) || startTime.isAfter(other.endTime));
  }

  bool canFitInTimeSlot(WeekDay newWeekDay, TimeSlot newStartTime, TimeSlot newEndTime) {
    final duration = durationInMinutes;
    final availableDuration = newStartTime.differenceInMinutes(newEndTime);
    return availableDuration >= duration;
  }

  TimeSlot calculateNewEndTime(TimeSlot newStartTime) {
    return newStartTime.addMinutes(durationInMinutes);
  }

  ClassSession copyWith({
    String? id,
    String? subjectName,
    Course? course,
    Teacher? teacher,
    EducationalCenter? educationalCenter,
    WeekDay? weekDay,
    TimeSlot? startTime,
    TimeSlot? endTime,
    List<Student>? enrolledStudents,
    String? classroom,
    String? notes,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ClassSession(
      id: id ?? this.id,
      subjectName: subjectName ?? this.subjectName,
      course: course ?? this.course,
      teacher: teacher ?? this.teacher,
      educationalCenter: educationalCenter ?? this.educationalCenter,
      weekDay: weekDay ?? this.weekDay,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      enrolledStudents: enrolledStudents ?? this.enrolledStudents,
      classroom: classroom ?? this.classroom,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subjectName': subjectName,
      'course': course.toJson(),
      'teacher': teacher.toJson(),
      'educationalCenter': educationalCenter.toJson(),
      'weekDay': weekDay.name,
      'startTime': startTime.toJson(),
      'endTime': endTime.toJson(),
      'enrolledStudents': enrolledStudents.map((s) => s.toJson()).toList(),
      'classroom': classroom,
      'notes': notes,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ClassSession.fromJson(Map<String, dynamic> json) {
    return ClassSession(
      id: json['id'],
      subjectName: json['subjectName'],
      course: Course.fromJson(json['course']),
      teacher: Teacher.fromJson(json['teacher']),
      educationalCenter: EducationalCenter.fromJson(json['educationalCenter']),
      weekDay: WeekDay.values.firstWhere((d) => d.name == json['weekDay']),
      startTime: TimeSlot.fromJson(json['startTime']),
      endTime: TimeSlot.fromJson(json['endTime']),
      enrolledStudents: (json['enrolledStudents'] as List)
          .map((s) => Student.fromJson(s))
          .toList(),
      classroom: json['classroom'],
      notes: json['notes'],
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}