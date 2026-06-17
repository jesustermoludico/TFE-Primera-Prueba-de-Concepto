import 'package:flutter/material.dart';
import 'package:thinkeducation/models/course.dart';
import 'package:thinkeducation/theme/app_theme.dart';

class CourseFormPage extends StatefulWidget {
  final Course? course;

  const CourseFormPage({super.key, this.course});

  @override
  State<CourseFormPage> createState() => _CourseFormPageState();
}

class _CourseFormPageState extends State<CourseFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _instructorController = TextEditingController();
  final _categoryController = TextEditingController();
  final _durationController = TextEditingController();
  final _imageUrlController = TextEditingController();

  String _selectedDifficulty = 'Principiante';
  bool _isActive = true;

  final List<String> _difficulties = ['Principiante', 'Intermedio', 'Avanzado'];
  final List<String> _categories = [
    'Desarrollo Web',
    'Desarrollo Móvil',
    'Ciencia de Datos',
    'Inteligencia Artificial',
    'Ciberseguridad',
    'Base de Datos',
    'DevOps',
    'Diseño UX/UI',
    'Marketing Digital',
    'Gestión de Proyectos',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.course != null) {
      _populateFields();
    }
  }

  void _populateFields() {
    final course = widget.course!;
    _titleController.text = course.title;
    _descriptionController.text = course.description;
    _instructorController.text = course.instructor;
    _categoryController.text = course.category;
    _durationController.text = course.duration.toString();
    _imageUrlController.text = course.imageUrl;
    _selectedDifficulty = course.difficulty;
    _isActive = course.isActive;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _instructorController.dispose();
    _categoryController.dispose();
    _durationController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _saveCourse() {
    if (_formKey.currentState?.validate() ?? false) {
      final now = DateTime.now();
      final course = Course(
        id: widget.course?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        instructor: _instructorController.text.trim(),
        category: _categoryController.text.trim(),
        duration: int.parse(_durationController.text),
        difficulty: _selectedDifficulty,
        imageUrl: _imageUrlController.text.trim().isEmpty
            ? 'https://via.placeholder.com/300x200'
            : _imageUrlController.text.trim(),
        createdAt: widget.course?.createdAt ?? now,
        updatedAt: now,
        isActive: _isActive,
        rating: widget.course?.rating ?? 0.0,
        enrolledStudents: widget.course?.enrolledStudents ?? 0,
      );

      Navigator.pop(context, course);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.course != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Curso' : 'Crear Nuevo Curso'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          TextButton(
            onPressed: _saveCourse,
            child: Text(
              isEditing ? 'Actualizar' : 'Guardar',
              style: TextStyle(
                color: AppTheme.menuColors['courses'],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppTheme.menuColors['courses']?.withValues(alpha: 0.1),
                  border: Border.all(
                    color: AppTheme.menuColors['courses']?.withValues(alpha: 0.3) ?? Colors.transparent,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isEditing ? Icons.edit : Icons.add_circle,
                      color: AppTheme.menuColors['courses'],
                      size: 32,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEditing ? 'Editar Curso' : 'Crear Nuevo Curso',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.menuColors['courses'],
                            ),
                          ),
                          Text(
                            isEditing
                                ? 'Modifica los campos que desees actualizar'
                                : 'Completa todos los campos requeridos',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Basic Information Section
              _buildSectionHeader(theme, Icons.info, 'Información Básica'),
              const SizedBox(height: 16),

              // Title
              _buildTextFormField(
                controller: _titleController,
                label: 'Título del curso',
                hint: 'Ej: Introducción a Flutter',
                icon: Icons.title,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El título es requerido';
                  }
                  if (value.trim().length < 3) {
                    return 'El título debe tener al menos 3 caracteres';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Instructor
              _buildTextFormField(
                controller: _instructorController,
                label: 'Instructor',
                hint: 'Ej: María García',
                icon: Icons.person,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El instructor es requerido';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Category
              _buildDropdownField(
                value: _categoryController.text.isEmpty ? null : _categoryController.text,
                items: _categories,
                label: 'Categoría',
                icon: Icons.category,
                onChanged: (value) {
                  setState(() {
                    _categoryController.text = value ?? '';
                  });
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'La categoría es requerida';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              // Course Details Section
              _buildSectionHeader(theme, Icons.school, 'Detalles del Curso'),
              const SizedBox(height: 16),

              // Description
              _buildTextFormField(
                controller: _descriptionController,
                label: 'Descripción',
                hint: 'Describe el contenido y objetivos del curso',
                icon: Icons.description,
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'La descripción es requerida';
                  }
                  if (value.trim().length < 10) {
                    return 'La descripción debe tener al menos 10 caracteres';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Duration and Difficulty Row
              Row(
                children: [
                  Expanded(
                    child: _buildTextFormField(
                      controller: _durationController,
                      label: 'Duración (horas)',
                      hint: 'Ej: 40',
                      icon: Icons.access_time,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'La duración es requerida';
                        }
                        final duration = int.tryParse(value);
                        if (duration == null || duration <= 0) {
                          return 'Ingresa un número válido';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildDropdownField(
                      value: _selectedDifficulty,
                      items: _difficulties,
                      label: 'Dificultad',
                      icon: Icons.signal_cellular_alt,
                      onChanged: (value) {
                        setState(() {
                          _selectedDifficulty = value ?? 'Principiante';
                        });
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Additional Settings Section
              _buildSectionHeader(theme, Icons.settings, 'Configuración Adicional'),
              const SizedBox(height: 16),

              // Image URL
              _buildTextFormField(
                controller: _imageUrlController,
                label: 'URL de imagen (opcional)',
                hint: 'https://ejemplo.com/imagen.jpg',
                icon: Icons.image,
                keyboardType: TextInputType.url,
              ),

              const SizedBox(height: 16),

              // Active Status
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.visibility,
                      color: theme.primaryColor,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Estado del curso',
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            _isActive
                                ? 'El curso estará visible para los estudiantes'
                                : 'El curso estará oculto para los estudiantes',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isActive,
                      onChanged: (value) {
                        setState(() {
                          _isActive = value;
                        });
                      },
                      activeTrackColor: AppTheme.menuColors['courses'],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _saveCourse,
                  icon: Icon(isEditing ? Icons.update : Icons.save),
                  label: Text(
                    isEditing ? 'Actualizar Curso' : 'Crear Curso',
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.menuColors['courses'],
                    foregroundColor: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Cancel Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, IconData icon, String title) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppTheme.menuColors['courses'],
          size: 24,
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.menuColors['courses'],
          ),
        ),
      ],
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppTheme.menuColors['courses']!,
            width: 2,
          ),
        ),
      ),
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
    );
  }

  Widget _buildDropdownField({
    required String? value,
    required List<String> items,
    required String label,
    required IconData icon,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value?.isNotEmpty == true ? value : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppTheme.menuColors['courses']!,
            width: 2,
          ),
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
      validator: validator,
    );
  }
}