import 'package:flutter/material.dart';
import 'package:thinkeducation/models/class_session.dart';
import 'package:thinkeducation/models/weekly_schedule.dart';
import 'package:thinkeducation/models/course.dart';
import 'package:thinkeducation/models/teacher.dart';
import 'package:thinkeducation/models/educational_center.dart';
import 'package:thinkeducation/models/student.dart';
import 'package:thinkeducation/theme/app_theme.dart';

class ClassSessionFormPage extends StatefulWidget {
  final List<Course> availableCourses;
  final WeeklySchedule schedule;
  final ClassSession? classSession;

  const ClassSessionFormPage({super.key, required this.availableCourses, required this.schedule, this.classSession});

  @override
  State<ClassSessionFormPage> createState() => _ClassSessionFormPageState();
}

class _ClassSessionFormPageState extends State<ClassSessionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _classroomController = TextEditingController();
  final _notesController = TextEditingController();

  Course? _selectedCourse;
  Teacher? _selectedTeacher;
  EducationalCenter? _selectedCenter;
  WeekDay _selectedWeekDay = WeekDay.monday;
  TimeSlot _startTime = TimeSlot(hour: 9, minute: 0);
  TimeSlot _endTime = TimeSlot(hour: 10, minute: 30);
  List<Student> _enrolledStudents = [];
  List<Student> _availableStudents = [];

  // Sample data
  List<Teacher> _availableTeachers = [];
  List<EducationalCenter> _availableCenters = [];

  @override
  void initState() {
    super.initState();
    _initializeSampleData();
    _initializeForm();
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _classroomController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _initializeSampleData() {
    final now = DateTime.now();
  }

  void _initializeForm() {
    if (widget.classSession != null) {
      final session = widget.classSession!;
      _subjectController.text = session.subjectName;
      _selectedCourse = session.course;
      _selectedTeacher = _availableTeachers.firstWhere((t) => t.id == session.teacher.id, orElse: () => session.teacher);
      _selectedCenter = _availableCenters.firstWhere((c) => c.id == session.educationalCenter.id, orElse: () => session.educationalCenter);
      _selectedWeekDay = session.weekDay;
      _startTime = session.startTime;
      _endTime = session.endTime;
      _enrolledStudents = List.from(session.enrolledStudents);
      _classroomController.text = session.classroom ?? '';
      _notesController.text = session.notes ?? '';
    } else {
      _selectedCourse = widget.availableCourses.isNotEmpty ? widget.availableCourses.first : null;
      _selectedTeacher = _availableTeachers.isNotEmpty ? _availableTeachers.first : null;
      _selectedCenter = _availableCenters.isNotEmpty ? _availableCenters.first : null;
    }
  }

  void _saveClass() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCourse == null || _selectedTeacher == null || _selectedCenter == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor, completa todos los campos requeridos')));
      return;
    }

    if (_startTime.isAfter(_endTime)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('La hora de inicio debe ser anterior a la hora de fin')));
      return;
    }

    final newClass = ClassSession(
      id: widget.classSession?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      subjectName: _subjectController.text.trim(),
      course: _selectedCourse!,
      teacher: _selectedTeacher!,
      educationalCenter: _selectedCenter!,
      weekDay: _selectedWeekDay,
      startTime: _startTime,
      endTime: _endTime,
      enrolledStudents: _enrolledStudents,
      classroom: _classroomController.text.trim().isEmpty ? null : _classroomController.text.trim(),
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      createdAt: widget.classSession?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    // Check for conflicts only if it's a new class or the time/day changed
    if (widget.classSession == null || widget.classSession!.weekDay != _selectedWeekDay || widget.classSession!.startTime != _startTime || widget.classSession!.endTime != _endTime) {
      final tempSchedule = widget.classSession != null ? widget.schedule.removeClass(widget.classSession!.id) : widget.schedule;

      if (tempSchedule.hasTimeConflict(newClass)) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Este horario entra en conflicto con otra clase existente')));
        return;
      }
    }

    Navigator.pop(context, newClass);
  }

  void _showStudentSelection() {
    showDialog(
      context: context,
      builder: (context) => StudentSelectionDialog(
        availableStudents: _availableStudents,
        enrolledStudents: _enrolledStudents,
        onStudentsChanged: (students) {
          setState(() {
            _enrolledStudents = students;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.classSession == null ? 'Nueva Clase' : 'Editar Clase'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          TextButton(
            onPressed: _saveClass,
            child: Text('Guardar', style: TextStyle(color: AppTheme.primaryColor)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Subject name
              TextFormField(
                controller: _subjectController,
                decoration: const InputDecoration(labelText: 'Nombre de la Materia', hintText: 'Ej: Programación Web'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El nombre de la materia es requerido';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppTheme.spacingM),

              // Course dropdown
              DropdownButtonFormField<Course>(
                value: _selectedCourse,
                decoration: const InputDecoration(labelText: 'Curso'),
                items: widget.availableCourses.map((course) {
                  return DropdownMenuItem(value: course, child: Text(course.title));
                }).toList(),
                onChanged: (course) {
                  setState(() {
                    _selectedCourse = course;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Selecciona un curso';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppTheme.spacingM),

              // Teacher dropdown
              DropdownButtonFormField<Teacher>(
                value: _selectedTeacher,
                decoration: const InputDecoration(labelText: 'Profesor'),
                items: _availableTeachers.map((teacher) {
                  return DropdownMenuItem(value: teacher, child: Text(teacher.fullName));
                }).toList(),
                onChanged: (teacher) {
                  setState(() {
                    _selectedTeacher = teacher;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Selecciona un profesor';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppTheme.spacingM),

              // Educational center dropdown
              DropdownButtonFormField<EducationalCenter>(
                value: _selectedCenter,
                decoration: const InputDecoration(labelText: 'Centro Educativo'),
                items: _availableCenters.map((center) {
                  return DropdownMenuItem(value: center, child: Text(center.name));
                }).toList(),
                onChanged: (center) {
                  setState(() {
                    _selectedCenter = center;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Selecciona un centro educativo';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppTheme.spacingM),

              // Week day dropdown
              DropdownButtonFormField<WeekDay>(
                value: _selectedWeekDay,
                decoration: const InputDecoration(labelText: 'Día de la Semana'),
                items: WeekDay.values.map((day) {
                  return DropdownMenuItem(value: day, child: Text(day.displayName));
                }).toList(),
                onChanged: (day) {
                  setState(() {
                    _selectedWeekDay = day!;
                  });
                },
              ),

              const SizedBox(height: AppTheme.spacingM),

              // Time selection
              Row(
                children: [
                  Expanded(
                    child: _buildTimeSelector(
                      label: 'Hora de Inicio',
                      time: _startTime,
                      onTimeChanged: (time) {
                        setState(() {
                          _startTime = time;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingM),
                  Expanded(
                    child: _buildTimeSelector(
                      label: 'Hora de Fin',
                      time: _endTime,
                      onTimeChanged: (time) {
                        setState(() {
                          _endTime = time;
                        });
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppTheme.spacingM),

              // Classroom
              TextFormField(
                controller: _classroomController,
                decoration: const InputDecoration(labelText: 'Aula (Opcional)', hintText: 'Ej: Aula 101'),
              ),

              const SizedBox(height: AppTheme.spacingM),

              // Students section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacingM),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Alumnos Matriculados', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                          ElevatedButton.icon(
                            onPressed: _showStudentSelection,
                            icon: const Icon(Icons.person_add),
                            label: const Text('Gestionar'),
                            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spacingS),
                      Text('${_enrolledStudents.length} alumnos matriculados', style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.primaryColor)),
                      if (_enrolledStudents.isNotEmpty) ...[
                        const SizedBox(height: AppTheme.spacingS),
                        Wrap(
                          spacing: AppTheme.spacingS,
                          runSpacing: AppTheme.spacingS,
                          children: _enrolledStudents.map((student) {
                            return Chip(
                              label: Text(student.fullName),
                              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                              labelStyle: TextStyle(color: AppTheme.primaryColor),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppTheme.spacingM),

              // Notes
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'Notas (Opcional)', hintText: 'Información adicional sobre la clase'),
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeSelector({required String label, required TimeSlot time, required Function(TimeSlot) onTimeChanged}) {
    return InkWell(
      onTap: () async {
        final TimeOfDay? picked = await showTimePicker(
          context: context,
          initialTime: TimeOfDay(hour: time.hour, minute: time.minute),
          builder: (context, child) {
            return MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!);
          },
        );

        if (picked != null) {
          // Round to nearest 15 minutes
          final roundedMinute = (picked.minute / 15).round() * 15;
          final adjustedHour = roundedMinute >= 60 ? picked.hour + 1 : picked.hour;
          final finalMinute = roundedMinute >= 60 ? 0 : roundedMinute;

          onTimeChanged(TimeSlot(hour: adjustedHour, minute: finalMinute));
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(time.displayTime),
      ),
    );
  }
}

class StudentSelectionDialog extends StatefulWidget {
  final List<Student> availableStudents;
  final List<Student> enrolledStudents;
  final Function(List<Student>) onStudentsChanged;

  const StudentSelectionDialog({super.key, required this.availableStudents, required this.enrolledStudents, required this.onStudentsChanged});

  @override
  State<StudentSelectionDialog> createState() => _StudentSelectionDialogState();
}

class _StudentSelectionDialogState extends State<StudentSelectionDialog> {
  late List<Student> _selectedStudents;

  @override
  void initState() {
    super.initState();
    _selectedStudents = List.from(widget.enrolledStudents);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Seleccionar Alumnos'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: widget.availableStudents.length,
          itemBuilder: (context, index) {
            final student = widget.availableStudents[index];
            final isSelected = _selectedStudents.any((s) => s.id == student.id);

            return CheckboxListTile(
              title: Text(student.fullName),
              subtitle: Text(student.email),
              value: isSelected,
              onChanged: (bool? selected) {
                setState(() {
                  if (selected == true) {
                    _selectedStudents.add(student);
                  } else {
                    _selectedStudents.removeWhere((s) => s.id == student.id);
                  }
                });
              },
              activeColor: AppTheme.primaryColor,
            );
          },
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        ElevatedButton(
          onPressed: () {
            widget.onStudentsChanged(_selectedStudents);
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white),
          child: const Text('Confirmar'),
        ),
      ],
    );
  }
}
