import 'package:flutter/material.dart';
import 'package:thinkeducation/models/class_session.dart';
import 'package:thinkeducation/models/weekly_schedule.dart';
import 'package:thinkeducation/models/course.dart';
import 'package:thinkeducation/models/teacher.dart';
import 'package:thinkeducation/models/educational_center.dart';
import 'package:thinkeducation/models/student.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/pages/schedule/class_session_form_page.dart';

class WeeklySchedulePage extends StatefulWidget {
  final List<Course> availableCourses;

  const WeeklySchedulePage({
    super.key,
    required this.availableCourses,
  });

  @override
  State<WeeklySchedulePage> createState() => _WeeklySchedulePageState();
}

class _WeeklySchedulePageState extends State<WeeklySchedulePage> {
  late WeeklySchedule _schedule;
  final double _hourHeight = 80.0;
  final double _headerHeight = 60.0;
  String? _dragFeedback;

  @override
  void initState() {
    super.initState();
    
  }


  void _addNewClass() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClassSessionFormPage(
          availableCourses: widget.availableCourses,
          schedule: _schedule,
        ),
      ),
    );

    if (result != null && result is ClassSession && mounted) {
      setState(() {
        _schedule = _schedule.addClass(result);
      });
    }
  }

  void _editClass(ClassSession classSession) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClassSessionFormPage(
          availableCourses: widget.availableCourses,
          schedule: _schedule,
          classSession: classSession,
        ),
      ),
    );

    if (result != null && result is ClassSession && mounted) {
      setState(() {
        _schedule = _schedule.updateClass(result);
      });
    }
  }

  void _deleteClass(ClassSession classSession) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Clase'),
        content: Text('¿Estás seguro de que quieres eliminar la clase "${classSession.subjectName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _schedule = _schedule.removeClass(classSession.id);
              });
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _moveClass(ClassSession classSession, WeekDay newWeekDay, TimeSlot newStartTime) {
    if (_schedule.canMoveClass(classSession, newWeekDay, newStartTime)) {
      setState(() {
        _schedule = _schedule.moveClass(classSession, newWeekDay, newStartTime);
      });
    } else {
      _showMoveErrorDialog(classSession);
    }
  }

  void _showMoveErrorDialog(ClassSession classSession) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('No se puede mover la clase'),
        content: Text(
          'No hay espacio suficiente para mover "${classSession.subjectName}" al horario seleccionado. '
          '¿Quieres modificar la duración o el horario de la clase?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _editClass(classSession);
            },
            child: const Text('Modificar Clase'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Horario Semanal'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          IconButton(
            onPressed: _addNewClass,
            icon: const Icon(Icons.add),
            tooltip: 'Añadir nueva clase',
          ),
        ],
      ),
      body: Column(
        children: [
          // Header with days
          _buildDaysHeader(theme),
          // Schedule grid
          Expanded(
            child: _buildScheduleGrid(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildDaysHeader(ThemeData theme) {
    return Container(
      height: _headerHeight,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(
          bottom: BorderSide(
            color: theme.dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Time column header
          SizedBox(
            width: 80,
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: theme.dividerColor,
                    width: 1,
                  ),
                ),
              ),
              child: Center(
                child: Text(
                  'Hora',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          // Day columns
          ...WeekDay.values.map((day) => Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(
                        color: theme.dividerColor,
                        width: 1,
                      ),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      day.displayName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildScheduleGrid(ThemeData theme) {
    final timeSlots = _schedule.generateTimeSlots(intervalMinutes: 15);

    return SingleChildScrollView(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Time column
          _buildTimeColumn(theme, timeSlots),
          // Days columns
          ...WeekDay.values.map((day) => _buildDayColumn(theme, day, timeSlots)),
        ],
      ),
    );
  }

  Widget _buildTimeColumn(ThemeData theme, List<TimeSlot> timeSlots) {
    return SizedBox(
      width: 80,
      child: Column(
        children: timeSlots.map((timeSlot) {
          final isHourMark = timeSlot.minute == 0;
          return Container(
            height: _hourHeight / 4, // 15 minutes each
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(
                  color: theme.dividerColor,
                  width: 1,
                ),
                bottom: BorderSide(
                  color: theme.dividerColor.withValues(alpha: isHourMark ? 1.0 : 0.3),
                  width: isHourMark ? 1 : 0.5,
                ),
              ),
            ),
            child: isHourMark
                ? Center(
                    child: Text(
                      timeSlot.displayTime,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                : null,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDayColumn(ThemeData theme, WeekDay day, List<TimeSlot> timeSlots) {
    final dayClasses = _schedule.getClassesForDay(day);

    return Expanded(
      child: DragTarget<ClassSession>(
        onWillAcceptWithDetails: (details) => true,
        onAcceptWithDetails: (details) {
          final classSession = details.data;
        },
        builder: (context, candidateData, rejectedData) {
          return Container(
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(
                  color: theme.dividerColor,
                  width: 1,
                ),
              ),
            ),
            child: Stack(
              children: [
                // Time grid background with individual drop targets
                Column(
                  children: timeSlots.map((timeSlot) {
                    final isHourMark = timeSlot.minute == 0;

                    return DragTarget<ClassSession>(
                      onWillAcceptWithDetails: (details) => true,
                      onAcceptWithDetails: (details) {
                        final classSession = details.data;
                        final newEndTime = classSession.calculateNewEndTime(timeSlot);

                        // Check if the new time fits within schedule bounds
                        if (newEndTime.totalMinutes <= _schedule.latestTime.totalMinutes) {
                          _moveClass(classSession, day, timeSlot);
                        } else {
                          _showMoveErrorDialog(classSession);
                        }
                      },
                      builder: (context, candidateData, rejectedData) {
                        return Container(
                          height: _hourHeight / 4,
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: theme.dividerColor.withValues(alpha: isHourMark ? 1.0 : 0.3),
                                width: isHourMark ? 1 : 0.5,
                              ),
                            ),
                            color: candidateData.isNotEmpty
                                ? AppTheme.primaryColor.withValues(alpha: 0.2)
                                : null,
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
                // Classes
                ...dayClasses.map((classSession) => _buildClassCell(theme, classSession, timeSlots)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildClassCell(ThemeData theme, ClassSession classSession, List<TimeSlot> timeSlots) {
    final startIndex = timeSlots.indexWhere((slot) =>
        slot.totalMinutes >= classSession.startTime.totalMinutes);
    final endIndex = timeSlots.indexWhere((slot) =>
        slot.totalMinutes >= classSession.endTime.totalMinutes);

    if (startIndex == -1) return const SizedBox.shrink();

    final actualEndIndex = endIndex == -1 ? timeSlots.length : endIndex;
    final cellHeight = (actualEndIndex - startIndex) * (_hourHeight / 4);
    final topPosition = startIndex * (_hourHeight / 4);

    return Positioned(
      top: topPosition,
      left: 4,
      right: 4,
      height: cellHeight,
      child: Draggable<ClassSession>(
        data: classSession,
        feedback: Material(
          color: Colors.transparent,
          child: Container(
            width: 150,
            height: cellHeight,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(AppTheme.radiusS),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: _buildClassContent(theme, classSession, isDragging: true),
          ),
        ),
        childWhenDragging: Container(
          decoration: BoxDecoration(
            color: theme.disabledColor.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(AppTheme.radiusS),
            border: Border.all(
              color: theme.dividerColor,
              style: BorderStyle.solid,
              width: 2,
            ),
          ),
        ),
        onDragStarted: () {
          setState(() {
            _dragFeedback = classSession.subjectName;
          });
        },
        onDragEnd: (details) {
          setState(() {
            _dragFeedback = null;
          });
        },
        child: GestureDetector(
          onTap: () => _editClass(classSession),
          onLongPress: () => _showClassOptions(classSession),
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              borderRadius: BorderRadius.circular(AppTheme.radiusS),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: _buildClassContent(theme, classSession),
          ),
        ),
      ),
    );
  }

  Widget _buildClassContent(ThemeData theme, ClassSession classSession, {bool isDragging = false}) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingS),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            classSession.timeRange,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            classSession.subjectName,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            classSession.course.title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            classSession.teacher.fullName,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          //const SizedBox(height: 2),
          //Row(
          //  children: [
          //    Icon(
          //      Icons.location_on,
          //      size: 12,
          //      color: Colors.white.withValues(alpha: 0.8),
          //    ),
          //    const SizedBox(width: 2),
          //    Expanded(
          //      child: Text(
          //        classSession.educationalCenter.name,
          //        style: theme.textTheme.bodySmall?.copyWith(
          //          color: Colors.white.withValues(alpha: 0.8),
          //          fontSize: 10,
          //        ),
          //        maxLines: 1,
          //        overflow: TextOverflow.ellipsis,
          //      ),
          //    ),
          //  ],
          //),
          //const SizedBox(height: 2),
          //Row(
          //  children: [
          //    Icon(
          //      Icons.people,
          //      size: 12,
          //      color: Colors.white.withValues(alpha: 0.8),
          //    ),
          //    const SizedBox(width: 2),
          //    Text(
          //      '${classSession.enrolledStudentsCount} alumnos',
          //      style: theme.textTheme.bodySmall?.copyWith(
          //        color: Colors.white.withValues(alpha: 0.8),
          //        fontSize: 10,
          //      ),
          //    ),
          //  ],
          //),
        ],
      ),
    );
  }

  void _showClassOptions(ClassSession classSession) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Editar clase'),
              onTap: () {
                Navigator.pop(context);
                _editClass(classSession);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: AppTheme.errorColor),
              title: const Text('Eliminar clase'),
              onTap: () {
                Navigator.pop(context);
                _deleteClass(classSession);
              },
            ),
          ],
        ),
      ),
    );
  }
}