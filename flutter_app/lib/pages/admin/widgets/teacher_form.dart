import 'package:flutter/material.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/models/teacher.dart';
import 'package:thinkeducation/models/educational_center.dart';

class TeacherForm extends StatefulWidget {
  final Teacher? teacher;
  final List<EducationalCenter> centers;
  final Function(Teacher) onSave;

  const TeacherForm({
    super.key,
    this.teacher,
    required this.centers,
    required this.onSave,
  });

  @override
  State<TeacherForm> createState() => _TeacherFormState();
}

class _TeacherFormState extends State<TeacherForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _passwordController;
  late String? _selectedCenterId;
  late String _selectedRole;
  late bool _isActive;
  bool _showPassword = false;

  final List<String> _roles = [
    'docente',
    'admin_centro',
    'coordinador',
  ];

  String _getRoleDisplayName(String role) {
    switch (role) {
      case 'docente':
        return 'Docente';
      case 'admin_centro':
        return 'Admin Centro';
      case 'coordinador':
        return 'Coordinador';
      default:
        return role;
    }
  }

  @override
  void initState() {
    super.initState();
    final teacher = widget.teacher;

    _firstNameController = TextEditingController(text: teacher?.firstName ?? '');
    _lastNameController = TextEditingController(text: teacher?.lastName ?? '');
    _emailController = TextEditingController(text: teacher?.email ?? '');
    _phoneController = TextEditingController(text: teacher?.phoneNumber ?? '');
    _passwordController = TextEditingController();
    _selectedCenterId = teacher?.centerId;
    _selectedRole = teacher?.role ?? 'docente';
    _isActive = teacher?.isActive ?? true;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      if (_selectedCenterId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Debe seleccionar un centro educativo'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
        return;
      }

      final now = DateTime.now();

      // For editing, keep existing password if new password is not provided
      String passwordHash = widget.teacher?.passwordHash ?? '';
      if (_passwordController.text.isNotEmpty) {
        // In a real app, you would hash the password here
        passwordHash = _passwordController.text; // This should be hashed
      } else if (widget.teacher == null) {
        // New teacher must have a password
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('La contraseña es obligatoria para nuevos docentes'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
        return;
      }

      final teacher = Teacher(
        id: widget.teacher?.id ?? '0',
        centerId: _selectedCenterId!,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: _emailController.text.trim(),
        passwordHash: passwordHash,
        phoneNumber: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        isActive: _isActive,
        role: _selectedRole,
        createdAt: widget.teacher?.createdAt ?? now,
        updatedAt: now,
      );

      widget.onSave(teacher);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.teacher != null;

    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppTheme.radiusM),
                  topRight: Radius.circular(AppTheme.radiusM),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isEditing ? Icons.edit : Icons.person_add,
                    color: AppTheme.primaryColor,
                  ),
                  const SizedBox(width: AppTheme.spacingS),
                  Expanded(
                    child: Text(
                      isEditing ? 'Editar Docente' : 'Nuevo Docente',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),

            // Form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Personal Information
                      Text(
                        'Información Personal',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _firstNameController,
                              decoration: const InputDecoration(
                                labelText: 'Nombre *',
                                hintText: 'Ej: Juan',
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'El nombre es obligatorio';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacingM),
                          Expanded(
                            child: TextFormField(
                              controller: _lastNameController,
                              decoration: const InputDecoration(
                                labelText: 'Apellidos *',
                                hintText: 'Ej: Pérez García',
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Los apellidos son obligatorios';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppTheme.spacingM),

                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email *',
                          hintText: 'Ej: juan.perez@centro.edu.es',
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'El email es obligatorio';
                          }
                          final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                          if (!emailRegex.hasMatch(value)) {
                            return 'Email inválido';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: AppTheme.spacingM),

                      TextFormField(
                        controller: _phoneController,
                        decoration: const InputDecoration(
                          labelText: 'Teléfono',
                          hintText: 'Ej: +34 91 123 45 67',
                        ),
                        keyboardType: TextInputType.phone,
                      ),

                      const SizedBox(height: AppTheme.spacingL),

                      // Login Information
                      Text(
                        'Información de Acceso',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      TextFormField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          labelText: isEditing ? 'Nueva Contraseña (opcional)' : 'Contraseña *',
                          hintText: 'Ingrese la contraseña',
                          suffixIcon: IconButton(
                            icon: Icon(
                              _showPassword ? Icons.visibility_off : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(() {
                                _showPassword = !_showPassword;
                              });
                            },
                          ),
                        ),
                        obscureText: !_showPassword,
                        validator: (value) {
                          if (!isEditing && (value == null || value.trim().isEmpty)) {
                            return 'La contraseña es obligatoria';
                          }
                          if (value != null && value.isNotEmpty && value.length < 6) {
                            return 'La contraseña debe tener al menos 6 caracteres';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: AppTheme.spacingL),

                      // Work Information
                      Text(
                        'Información Laboral',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      DropdownButtonFormField<String>(
                        initialValue: _selectedCenterId,
                        decoration: const InputDecoration(
                          labelText: 'Centro Educativo *',
                          hintText: 'Seleccione un centro',
                        ),
                        items: widget.centers.map((center) {
                          return DropdownMenuItem<String>(
                            value: center.id,
                            child: Text(center.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedCenterId = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Debe seleccionar un centro';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: AppTheme.spacingM),

                      DropdownButtonFormField<String>(
                        initialValue: _selectedRole,
                        decoration: const InputDecoration(
                          labelText: 'Rol *',
                          hintText: 'Seleccione un rol',
                        ),
                        items: _roles.map((role) {
                          return DropdownMenuItem<String>(
                            value: role,
                            child: Text(_getRoleDisplayName(role)),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedRole = value!;
                          });
                        },
                      ),

                      const SizedBox(height: AppTheme.spacingL),

                      // Status
                      Text(
                        'Estado',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      SwitchListTile(
                        title: const Text('Docente Activo'),
                        subtitle: Text(_isActive
                            ? 'El docente puede acceder al sistema'
                            : 'El docente no puede acceder al sistema'),
                        value: _isActive,
                        onChanged: (value) {
                          setState(() {
                            _isActive = value;
                          });
                        },
                        activeThumbColor: AppTheme.successColor,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Actions
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: theme.dividerColor),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: AppTheme.spacingM),
                  ElevatedButton(
                    onPressed: _save,
                    child: Text(isEditing ? 'Guardar' : 'Crear'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}