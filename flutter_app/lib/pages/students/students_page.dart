import 'package:flutter/material.dart';
import 'package:thinkeducation/models/student.dart';
import 'package:thinkeducation/models/student_form_config.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/pages/students/student_form_page.dart';
import 'package:thinkeducation/pages/students/student_config_page.dart';

class StudentsPage extends StatefulWidget {
  const StudentsPage({super.key});

  @override
  State<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Student> _students = [];
  List<Student> _filteredStudents = [];
  Student? _selectedStudent;
  StudentFormConfig _formConfig = StudentFormConfig.getDefaultConfig();

  @override
  void initState() {
    super.initState();
    _loadSampleStudents();
    _filteredStudents = _students;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadSampleStudents() {
    final now = DateTime.now();
    _students = [
      Student(
        id: '1',
        firstName: 'Juan',
        lastName: 'Pérez García',
        email: 'juan.perez@estudiante.edu',
        phoneNumber: '+34 666 123 456',
        dateOfBirth: DateTime(2000, 5, 15),
        enrollmentNumber: 'EST2024001',
        enrollmentDate: now.subtract(const Duration(days: 30)),
        isActive: true,
        address: 'Calle Mayor 123, Madrid',
        emergencyContact: 'María García - +34 666 789 012',
        previousEducation: 'Bachillerato',
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now,
      ),
      Student(
        id: '2',
        firstName: 'Ana',
        lastName: 'López Martín',
        email: 'ana.lopez@estudiante.edu',
        phoneNumber: '+34 677 456 789',
        dateOfBirth: DateTime(1999, 8, 22),
        enrollmentNumber: 'EST2024002',
        enrollmentDate: now.subtract(const Duration(days: 25)),
        isActive: true,
        address: 'Avenida de la Paz 45, Barcelona',
        emergencyContact: 'Carlos López - +34 688 345 678',
        previousEducation: 'FP Grado Medio',
        createdAt: now.subtract(const Duration(days: 25)),
        updatedAt: now,
      ),
      Student(
        id: '3',
        firstName: 'Pedro',
        lastName: 'Martín Sánchez',
        email: 'pedro.martin@estudiante.edu',
        phoneNumber: '+34 655 987 321',
        dateOfBirth: DateTime(2001, 3, 10),
        enrollmentNumber: 'EST2024003',
        enrollmentDate: now.subtract(const Duration(days: 20)),
        isActive: false,
        address: 'Plaza España 8, Valencia',
        emergencyContact: 'Isabel Sánchez - +34 699 456 123',
        previousEducation: 'ESO',
        createdAt: now.subtract(const Duration(days: 20)),
        updatedAt: now,
      ),
      Student(
        id: '4',
        firstName: 'Laura',
        lastName: 'Sánchez Ruiz',
        email: 'laura.sanchez@estudiante.edu',
        phoneNumber: '+34 644 567 890',
        dateOfBirth: DateTime(2000, 11, 8),
        enrollmentNumber: 'EST2024004',
        enrollmentDate: now.subtract(const Duration(days: 15)),
        isActive: true,
        address: 'Calle Cervantes 67, Sevilla',
        emergencyContact: 'Antonio Ruiz - +34 677 234 567',
        previousEducation: 'Bachillerato',
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now,
      ),
    ];

    if (_students.isNotEmpty) {
      _selectedStudent = _students.first;
    }
  }

  void _filterStudents(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredStudents = _students;
      } else {
        _filteredStudents = _students
            .where((student) =>
                student.fullName.toLowerCase().contains(query.toLowerCase()) ||
                student.email.toLowerCase().contains(query.toLowerCase()) ||
                student.enrollmentNumber.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _filterStudents('');
    });
  }

  void _addNewStudent() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StudentFormPage(
          formConfig: _formConfig,
        ),
      ),
    );

    if (result != null && result is Student && mounted) {
      setState(() {
        _students.add(result);
        _filterStudents(_searchController.text);
        _selectedStudent = result;
      });
    }
  }

  void _editStudent(Student student) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StudentFormPage(
          student: student,
          formConfig: _formConfig,
        ),
      ),
    );

    if (result != null && result is Student && mounted) {
      setState(() {
        final index = _students.indexWhere((s) => s.id == student.id);
        if (index != -1) {
          _students[index] = result;
          _filterStudents(_searchController.text);
          _selectedStudent = result;
        }
      });
    }
  }

  void _deleteStudent(Student student) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Alumno'),
        content: Text('¿Estás seguro de que quieres eliminar a "${student.fullName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _students.removeWhere((s) => s.id == student.id);
                _filterStudents(_searchController.text);
                if (_selectedStudent?.id == student.id) {
                  _selectedStudent = _students.isNotEmpty ? _students.first : null;
                }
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

  void _toggleStudentStatus(Student student, bool isActive) {
    setState(() {
      final index = _students.indexWhere((s) => s.id == student.id);
      if (index != -1) {
        _students[index] = student.copyWith(
          isActive: isActive,
          updatedAt: DateTime.now(),
        );
        _filterStudents(_searchController.text);
        if (_selectedStudent?.id == student.id) {
          _selectedStudent = _students[index];
        }
      }
    });
  }

  void _configureForm() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StudentConfigPage(
          config: _formConfig,
        ),
      ),
    );

    if (result != null && result is StudentFormConfig && mounted) {
      setState(() {
        _formConfig = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Alumnos'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          IconButton(
            onPressed: _configureForm,
            icon: const Icon(Icons.settings),
            tooltip: 'Configurar formulario',
          ),
        ],
      ),
      body: Row(
        children: [
          // Left panel - Students list
          Expanded(
            flex: isLandscape ? 2 : 1,
            child: _buildStudentsList(theme),
          ),

          // Divider
          Container(
            width: 1,
            color: theme.dividerColor,
          ),

          // Right panel - Student detail
          Expanded(
            flex: isLandscape ? 3 : 2,
            child: _buildStudentDetail(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentsList(ThemeData theme) {
    return Container(
      color: theme.scaffoldBackgroundColor,
      child: Column(
        children: [
          // Header and search
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.spacingM,
              AppTheme.spacingL,
              AppTheme.spacingM,
              AppTheme.spacingS,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Alumnos',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      onPressed: _addNewStudent,
                      icon: const Icon(Icons.person_add),
                      iconSize: 24,
                      style: IconButton.styleFrom(
                        foregroundColor: AppTheme.primaryColor,
                        backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                        padding: const EdgeInsets.all(AppTheme.spacingS),
                      ),
                      tooltip: 'Añadir nuevo alumno',
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingM),
                Container(
                  decoration: BoxDecoration(
                    color: theme.brightness == Brightness.dark
                        ? AppTheme.darkCardBackground
                        : AppTheme.lightCardBackground,
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Buscar alumnos...',
                      hintStyle: TextStyle(
                        color: theme.brightness == Brightness.dark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.lightTextSecondary,
                        fontSize: 17,
                        fontWeight: FontWeight.w400,
                        letterSpacing: -0.41,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: theme.brightness == Brightness.dark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.lightTextSecondary,
                        size: 20,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.clear,
                                color: theme.brightness == Brightness.dark
                                    ? AppTheme.darkTextSecondary
                                    : AppTheme.lightTextSecondary,
                                size: 20,
                              ),
                              onPressed: _clearSearch,
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spacingM,
                        vertical: AppTheme.spacingM,
                      ),
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 17,
                      letterSpacing: -0.41,
                    ),
                    onChanged: _filterStudents,
                  ),
                ),
              ],
            ),
          ),

          // Students list
          Expanded(
            child: _filteredStudents.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: theme.disabledColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchController.text.isEmpty
                              ? 'No hay alumnos registrados'
                              : 'No se encontraron alumnos',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.disabledColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: _addNewStudent,
                          icon: const Icon(Icons.person_add),
                          label: const Text('Añadir nuevo alumno'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredStudents.length,
                    itemBuilder: (context, index) {
                      final student = _filteredStudents[index];
                      final isSelected = _selectedStudent?.id == student.id;

                      return Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spacingM,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppTheme.radiusM),
                          color: isSelected
                              ? AppTheme.primaryColor.withValues(alpha: 0.1)
                              : theme.scaffoldBackgroundColor,
                          border: isSelected
                              ? Border.all(
                                  color: AppTheme.primaryColor,
                                  width: 2,
                                )
                              : null,
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spacingM,
                            vertical: AppTheme.spacingS,
                          ),
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: student.isActive
                                  ? AppTheme.primaryColor
                                  : theme.disabledColor,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            student.fullName,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                              color: isSelected
                                  ? AppTheme.primaryColor
                                  : student.isActive
                                      ? theme.textTheme.titleMedium?.color
                                      : theme.disabledColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                student.email,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: student.isActive
                                      ? null
                                      : theme.disabledColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Text(
                                    student.enrollmentNumber,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: student.isActive
                                          ? AppTheme.primaryColor
                                          : theme.disabledColor,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: student.isActive
                                          ? AppTheme.successColor.withValues(alpha: 0.1)
                                          : AppTheme.errorColor.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      student.isActive ? 'Activo' : 'Inactivo',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: student.isActive
                                            ? AppTheme.successColor
                                            : AppTheme.errorColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          isThreeLine: true,
                          onTap: () {
                            setState(() {
                              _selectedStudent = student;
                            });
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentDetail(ThemeData theme) {
    if (_selectedStudent == null) {
      return Container(
        color: theme.cardTheme.color,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.person_outline,
                size: 100,
                color: theme.disabledColor,
              ),
              const SizedBox(height: 20),
              Text(
                'Selecciona un alumno para ver los detalles',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.disabledColor,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final student = _selectedStudent!;

    return Container(
      color: theme.cardTheme.color,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.fullName,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        student.enrollmentNumber,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => _editStudent(student),
                      icon: const Icon(Icons.edit),
                      tooltip: 'Editar alumno',
                    ),
                    IconButton(
                      onPressed: () => _deleteStudent(student),
                      icon: const Icon(Icons.delete),
                      color: AppTheme.errorColor,
                      tooltip: 'Eliminar alumno',
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Status switch
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estado del Alumno',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          student.isActive ? 'Activo' : 'Inactivo',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: student.isActive
                                ? AppTheme.successColor
                                : AppTheme.errorColor,
                          ),
                        ),
                      ],
                    ),
                    Switch(
                      value: student.isActive,
                      onChanged: (value) => _toggleStudentStatus(student, value),
                      activeColor: AppTheme.successColor,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Student information
            _buildStudentInfoSection(theme, student),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentInfoSection(ThemeData theme, Student student) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información Personal',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(theme, 'Nombre completo:', student.fullName),
            _buildInfoRow(theme, 'Correo electrónico:', student.email),
            if (student.phoneNumber != null)
              _buildInfoRow(theme, 'Teléfono:', student.phoneNumber!),
            if (student.dateOfBirth != null)
              _buildInfoRow(theme, 'Fecha de nacimiento:', _formatDate(student.dateOfBirth!)),
            if (student.address != null)
              _buildInfoRow(theme, 'Dirección:', student.address!),
            if (student.emergencyContact != null)
              _buildInfoRow(theme, 'Contacto de emergencia:', student.emergencyContact!),
            if (student.previousEducation != null)
              _buildInfoRow(theme, 'Educación previa:', student.previousEducation!),
            if (student.medicalConditions != null)
              _buildInfoRow(theme, 'Condiciones médicas:', student.medicalConditions!),
            _buildInfoRow(theme, 'Número de matrícula:', student.enrollmentNumber),
            _buildInfoRow(theme, 'Fecha de matrícula:', _formatDate(student.enrollmentDate)),
            _buildInfoRow(theme, 'Fecha de registro:', _formatDate(student.createdAt)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}