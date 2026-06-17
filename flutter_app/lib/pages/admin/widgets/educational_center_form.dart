import 'package:flutter/material.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/models/educational_center.dart';

class EducationalCenterForm extends StatefulWidget {
  final EducationalCenter? center;
  final Function(EducationalCenter) onSave;

  const EducationalCenterForm({
    super.key,
    this.center,
    required this.onSave,
  });

  @override
  State<EducationalCenterForm> createState() => _EducationalCenterFormState();
}

class _EducationalCenterFormState extends State<EducationalCenterForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _centerCodeController;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _provinceController;
  late final TextEditingController _postalCodeController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final center = widget.center;

    _nameController = TextEditingController(text: center?.name ?? '');
    _centerCodeController = TextEditingController(text: center?.centerCode ?? '');
    _addressController = TextEditingController(text: center?.address ?? '');
    _cityController = TextEditingController(text: center?.city ?? '');
    _provinceController = TextEditingController(text: center?.province ?? '');
    _postalCodeController = TextEditingController(text: center?.postalCode ?? '');
    _phoneController = TextEditingController(text: center?.phoneNumber ?? '');
    _emailController = TextEditingController(text: center?.email ?? '');
    _isActive = center?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _centerCodeController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _provinceController.dispose();
    _postalCodeController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final now = DateTime.now();
      final center = EducationalCenter(
        id: widget.center?.id.toString() ?? '0',
        name: _nameController.text.trim(),
        centerCode: _centerCodeController.text.trim().isEmpty
            ? null
            : _centerCodeController.text.trim(),
        address: _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
        city: _cityController.text.trim().isEmpty
            ? null
            : _cityController.text.trim(),
        province: _provinceController.text.trim().isEmpty
            ? null
            : _provinceController.text.trim(),
        postalCode: _postalCodeController.text.trim().isEmpty
            ? null
            : _postalCodeController.text.trim(),
        phoneNumber: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        isActive: _isActive,
        createdAt: widget.center?.createdAt ?? now,
        updatedAt: now,
      );

      debugPrint('Saving center: ${center.toJson()}');

      widget.onSave(center);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.center != null;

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
                    isEditing ? Icons.edit : Icons.add,
                    color: AppTheme.primaryColor,
                  ),
                  const SizedBox(width: AppTheme.spacingS),
                  Expanded(
                    child: Text(
                      isEditing ? 'Editar Centro' : 'Nuevo Centro',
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
                      // Basic Information
                      Text(
                        'Información Básica',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del Centro *',
                          hintText: 'Ej: IES Miguel de Cervantes',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'El nombre es obligatorio';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: AppTheme.spacingM),

                      TextFormField(
                        controller: _centerCodeController,
                        decoration: const InputDecoration(
                          labelText: 'Código del Centro',
                          hintText: 'Ej: 28012345',
                        ),
                      ),

                      const SizedBox(height: AppTheme.spacingL),

                      // Location
                      Text(
                        'Ubicación',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      TextFormField(
                        controller: _addressController,
                        decoration: const InputDecoration(
                          labelText: 'Dirección',
                          hintText: 'Ej: Calle Mayor, 123',
                        ),
                        maxLines: 2,
                      ),

                      const SizedBox(height: AppTheme.spacingM),

                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _cityController,
                              decoration: const InputDecoration(
                                labelText: 'Ciudad',
                                hintText: 'Ej: Madrid',
                              ),
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacingM),
                          Expanded(
                            child: TextFormField(
                              controller: _postalCodeController,
                              decoration: const InputDecoration(
                                labelText: 'C.P.',
                                hintText: '28001',
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppTheme.spacingM),

                      TextFormField(
                        controller: _provinceController,
                        decoration: const InputDecoration(
                          labelText: 'Provincia',
                          hintText: 'Ej: Madrid',
                        ),
                      ),

                      const SizedBox(height: AppTheme.spacingL),

                      // Contact Information
                      Text(
                        'Información de Contacto',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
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

                      const SizedBox(height: AppTheme.spacingM),

                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          hintText: 'Ej: info@centro.edu.es',
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                            if (!emailRegex.hasMatch(value)) {
                              return 'Email inválido';
                            }
                          }
                          return null;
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
                        title: const Text('Centro Activo'),
                        subtitle: Text(_isActive
                            ? 'El centro está habilitado'
                            : 'El centro está deshabilitado'),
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