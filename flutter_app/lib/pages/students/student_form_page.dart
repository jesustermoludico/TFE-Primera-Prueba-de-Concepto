import 'package:flutter/material.dart';
import 'package:thinkeducation/models/student.dart';
import 'package:thinkeducation/models/student_form_config.dart';
import 'package:thinkeducation/theme/app_theme.dart';

class StudentFormPage extends StatefulWidget {
  final Student? student;
  final StudentFormConfig formConfig;

  const StudentFormPage({
    super.key,
    this.student,
    required this.formConfig,
  });

  @override
  State<StudentFormPage> createState() => _StudentFormPageState();
}

class _StudentFormPageState extends State<StudentFormPage> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, dynamic> _formData = {};

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _initializeForm() {
    for (final field in widget.formConfig.fields) {
      if (field.isEnabled) {
        _controllers[field.id] = TextEditingController();

        // Initialize with existing data if editing
        if (widget.student != null) {
          switch (field.id) {
            case 'firstName':
              _controllers[field.id]!.text = widget.student!.firstName;
              break;
            case 'lastName':
              _controllers[field.id]!.text = widget.student!.lastName;
              break;
            case 'email':
              _controllers[field.id]!.text = widget.student!.email;
              break;
            case 'phoneNumber':
              _controllers[field.id]!.text = widget.student!.phoneNumber ?? '';
              break;
            case 'address':
              _controllers[field.id]!.text = widget.student!.address ?? '';
              break;
            case 'emergencyContact':
              _controllers[field.id]!.text = widget.student!.emergencyContact ?? '';
              break;
            case 'medicalConditions':
              _controllers[field.id]!.text = widget.student!.medicalConditions ?? '';
              break;
            case 'previousEducation':
              _formData[field.id] = widget.student!.previousEducation;
              break;
            case 'parentalConsent':
              _formData[field.id] = widget.student!.parentalConsent ?? false;
              break;
            case 'dateOfBirth':
              _formData[field.id] = widget.student!.dateOfBirth;
              break;
          }
        }
      }
    }
  }

  void _saveStudent() {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    final enrollmentNumber = widget.student?.enrollmentNumber ??
        'EST${now.year}${(now.millisecondsSinceEpoch % 1000).toString().padLeft(3, '0')}';

    final student = Student(
      id: widget.student?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      firstName: _controllers['firstName']?.text.trim() ?? '',
      lastName: _controllers['lastName']?.text.trim() ?? '',
      email: _controllers['email']?.text.trim() ?? '',
      phoneNumber: _controllers['phoneNumber']!.text.trim().isEmpty
          ? null
          : _controllers['phoneNumber']?.text.trim(),
      dateOfBirth: _formData['dateOfBirth'],
      enrollmentNumber: enrollmentNumber,
      enrollmentDate: widget.student?.enrollmentDate ?? now,
      isActive: widget.student?.isActive ?? true,
      address: _controllers['address']!.text.trim().isEmpty
          ? null
          : _controllers['address']?.text.trim(),
      emergencyContact: _controllers['emergencyContact']!.text.trim().isEmpty
          ? null
          : _controllers['emergencyContact']?.text.trim(),
      medicalConditions: _controllers['medicalConditions']!.text.trim().isEmpty
          ? null
          : _controllers['medicalConditions']?.text.trim(),
      parentalConsent: _formData['parentalConsent'],
      previousEducation: _formData['previousEducation'],
      createdAt: widget.student?.createdAt ?? now,
      updatedAt: now,
    );

    Navigator.pop(context, student);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.student == null ? 'Nuevo Alumno' : 'Editar Alumno'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          TextButton(
            onPressed: _saveStudent,
            child: Text(
              'Guardar',
              style: TextStyle(color: AppTheme.primaryColor),
            ),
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
              // Header
              Text(
                'Información del Alumno',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppTheme.spacingS),
              Text(
                'Complete la información requerida para el alumno.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),

              const SizedBox(height: AppTheme.spacingL),

              // Dynamic form fields
              ...widget.formConfig.fields
                  .where((field) => field.isEnabled)
                  .map((field) => _buildFormField(field))
                  .toList(),

              const SizedBox(height: AppTheme.spacingXL),

              // Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveStudent,
                  icon: const Icon(Icons.save),
                  label: Text(widget.student == null ? 'Crear Alumno' : 'Actualizar Alumno'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppTheme.spacingM,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormField(StudentFormField field) {
    switch (field.fieldType) {
      case 'text':
      case 'email':
      case 'phone':
        return Padding(
          padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
          child: TextFormField(
            controller: _controllers[field.id],
            decoration: InputDecoration(
              labelText: field.label + (field.isRequired ? ' *' : ''),
              hintText: field.placeholder,
            ),
            keyboardType: field.fieldType == 'email'
                ? TextInputType.emailAddress
                : field.fieldType == 'phone'
                    ? TextInputType.phone
                    : TextInputType.text,
            validator: field.isRequired
                ? (value) {
                    if (value == null || value.trim().isEmpty) {
                      return '${field.label} es requerido';
                    }
                    if (field.fieldType == 'email' && !_isValidEmail(value)) {
                      return 'Introduce un correo electrónico válido';
                    }
                    return null;
                  }
                : null,
          ),
        );

      case 'multiline':
        return Padding(
          padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
          child: TextFormField(
            controller: _controllers[field.id],
            decoration: InputDecoration(
              labelText: field.label + (field.isRequired ? ' *' : ''),
              hintText: field.placeholder,
              alignLabelWithHint: true,
            ),
            maxLines: 3,
            validator: field.isRequired
                ? (value) {
                    if (value == null || value.trim().isEmpty) {
                      return '${field.label} es requerido';
                    }
                    return null;
                  }
                : null,
          ),
        );

      case 'date':
        return Padding(
          padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
          child: InkWell(
            onTap: () => _selectDate(field),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: field.label + (field.isRequired ? ' *' : ''),
                suffixIcon: const Icon(Icons.calendar_today),
              ),
              child: Text(
                _formData[field.id] != null
                    ? _formatDate(_formData[field.id])
                    : 'Seleccionar fecha',
                style: _formData[field.id] != null
                    ? null
                    : TextStyle(color: Colors.grey[600]),
              ),
            ),
          ),
        );

      case 'select':
        return Padding(
          padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
          child: DropdownButtonFormField<String>(
            value: _formData[field.id],
            decoration: InputDecoration(
              labelText: field.label + (field.isRequired ? ' *' : ''),
            ),
            items: field.options?.map((option) {
              return DropdownMenuItem(
                value: option,
                child: Text(option),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _formData[field.id] = value;
              });
            },
            validator: field.isRequired
                ? (value) {
                    if (value == null || value.isEmpty) {
                      return '${field.label} es requerido';
                    }
                    return null;
                  }
                : null,
          ),
        );

      case 'checkbox':
        return Padding(
          padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
          child: CheckboxListTile(
            title: Text(field.label + (field.isRequired ? ' *' : '')),
            value: _formData[field.id] ?? false,
            onChanged: (value) {
              setState(() {
                _formData[field.id] = value ?? false;
              });
            },
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: AppTheme.primaryColor,
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Future<void> _selectDate(StudentFormField field) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _formData[field.id] ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _formData[field.id] = picked;
      });
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}