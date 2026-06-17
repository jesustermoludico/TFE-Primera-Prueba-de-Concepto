import 'package:thinkeducation/models/class_session.dart';

class WeeklySchedule {
  final String id;
  final String name;
  final List<ClassSession> classes;
  final TimeSlot earliestTime;
  final TimeSlot latestTime;
  final DateTime createdAt;
  final DateTime updatedAt;

  WeeklySchedule({
    required this.id,
    required this.name,
    required this.classes,
    TimeSlot? earliestTime,
    TimeSlot? latestTime,
    required this.createdAt,
    required this.updatedAt,
  }) : earliestTime = earliestTime ?? TimeSlot(hour: 8, minute: 0),
       latestTime = latestTime ?? TimeSlot(hour: 22, minute: 0);

  List<ClassSession> getClassesForDay(WeekDay weekDay) {
    return classes.where((c) => c.weekDay == weekDay && c.isActive).toList()
      ..sort((a, b) => a.startTime.totalMinutes.compareTo(b.startTime.totalMinutes));
  }

  List<TimeSlot> generateTimeSlots({int intervalMinutes = 15}) {
    final slots = <TimeSlot>[];
    final startMinutes = earliestTime.totalMinutes;
    final endMinutes = latestTime.totalMinutes;

    for (int minutes = startMinutes; minutes <= endMinutes; minutes += intervalMinutes) {
      slots.add(TimeSlot(hour: minutes ~/ 60, minute: minutes % 60));
    }

    return slots;
  }

  bool hasTimeConflict(ClassSession newClass) {
    final dayClasses = getClassesForDay(newClass.weekDay);
    return dayClasses.any((existingClass) => existingClass.hasTimeConflict(newClass));
  }

  List<TimeSlot> getAvailableTimeSlots(WeekDay weekDay, int durationMinutes) {
    final dayClasses = getClassesForDay(weekDay);
    final availableSlots = <TimeSlot>[];
    final allSlots = generateTimeSlots();

    for (int i = 0; i < allSlots.length; i++) {
      final startSlot = allSlots[i];
      final endSlot = startSlot.addMinutes(durationMinutes);

      if (endSlot.totalMinutes > latestTime.totalMinutes) break;

      final wouldConflict = dayClasses.any((classSession) {
        return !(endSlot.isBefore(classSession.startTime) ||
                startSlot.isAfter(classSession.endTime));
      });

      if (!wouldConflict) {
        availableSlots.add(startSlot);
      }
    }

    return availableSlots;
  }

  bool canMoveClass(ClassSession classSession, WeekDay newWeekDay, TimeSlot newStartTime) {
    final newEndTime = newStartTime.addMinutes(classSession.durationInMinutes);

    if (newEndTime.totalMinutes > latestTime.totalMinutes) {
      return false;
    }

    final tempClass = classSession.copyWith(
      weekDay: newWeekDay,
      startTime: newStartTime,
      endTime: newEndTime,
    );

    final otherClasses = classes.where((c) => c.id != classSession.id && c.isActive).toList();
    return !otherClasses.any((existingClass) => existingClass.hasTimeConflict(tempClass));
  }

  WeeklySchedule moveClass(ClassSession classSession, WeekDay newWeekDay, TimeSlot newStartTime) {
    if (!canMoveClass(classSession, newWeekDay, newStartTime)) {
      return this;
    }

    final newEndTime = newStartTime.addMinutes(classSession.durationInMinutes);
    final updatedClass = classSession.copyWith(
      weekDay: newWeekDay,
      startTime: newStartTime,
      endTime: newEndTime,
      updatedAt: DateTime.now(),
    );

    final updatedClasses = classes.map((c) => c.id == classSession.id ? updatedClass : c).toList();

    return copyWith(
      classes: updatedClasses,
      updatedAt: DateTime.now(),
    );
  }

  WeeklySchedule addClass(ClassSession newClass) {
    if (hasTimeConflict(newClass)) {
      return this;
    }

    return copyWith(
      classes: [...classes, newClass],
      updatedAt: DateTime.now(),
    );
  }

  WeeklySchedule removeClass(String classId) {
    return copyWith(
      classes: classes.where((c) => c.id != classId).toList(),
      updatedAt: DateTime.now(),
    );
  }

  WeeklySchedule updateClass(ClassSession updatedClass) {
    final updatedClasses = classes.map((c) => c.id == updatedClass.id ? updatedClass : c).toList();

    return copyWith(
      classes: updatedClasses,
      updatedAt: DateTime.now(),
    );
  }

  WeeklySchedule copyWith({
    String? id,
    String? name,
    List<ClassSession>? classes,
    TimeSlot? earliestTime,
    TimeSlot? latestTime,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WeeklySchedule(
      id: id ?? this.id,
      name: name ?? this.name,
      classes: classes ?? this.classes,
      earliestTime: earliestTime ?? this.earliestTime,
      latestTime: latestTime ?? this.latestTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'classes': classes.map((c) => c.toJson()).toList(),
      'earliestTime': earliestTime.toJson(),
      'latestTime': latestTime.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory WeeklySchedule.fromJson(Map<String, dynamic> json) {
    return WeeklySchedule(
      id: json['id'],
      name: json['name'],
      classes: (json['classes'] as List)
          .map((c) => ClassSession.fromJson(c))
          .toList(),
      earliestTime: TimeSlot.fromJson(json['earliestTime']),
      latestTime: TimeSlot.fromJson(json['latestTime']),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}

