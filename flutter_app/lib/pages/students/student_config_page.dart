import 'package:flutter/material.dart';
import 'package:thinkeducation/models/student_form_config.dart';
import 'package:thinkeducation/theme/app_theme.dart';

class StudentConfigPage extends StatefulWidget {
  final StudentFormConfig config;

  const StudentConfigPage({
    super.key,
    required this.config,
  });

  @override
  State<StudentConfigPage> createState() => _StudentConfigPageState();
}

class _StudentConfigPageState extends State<StudentConfigPage> {
  late List<StudentFormField> _fields;

  @override
  void initState() {
    super.initState();
    _fields = List.from(widget.config.fields);
  }

  void _toggleFieldEnabled(int index, bool enabled) {
    setState(() {
      _fields[index] = _fields[index].copyWith(isEnabled: enabled);
    });
  }

  void _toggleFieldRequired(int index, bool required) {
    setState(() {
      _fields[index] = _fields[index].copyWith(isRequired: required);
    });
  }

  void _saveConfig() {
    final updatedConfig = widget.config.copyWith(
      fields: _fields,
      updatedAt: DateTime.now(),
    );

    Navigator.pop(context, updatedConfig);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración del Formulario'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          TextButton(
            onPressed: _saveConfig,
            child: Text(
              'Guardar',
              style: TextStyle(color: AppTheme.primaryColor),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Configuración de Campos',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingS),
                    Text(
                      'Configura qué campos del formulario de estudiantes estarán disponibles y cuáles serán obligatorios.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.textTheme.bodySmall?.color,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    Container(
                      padding: const EdgeInsets.all(AppTheme.spacingM),
                      decoration: BoxDecoration(
                        color: AppTheme.warningColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppTheme.radiusS),
                        border: Border.all(
                          color: AppTheme.warningColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: AppTheme.warningColor,
                            size: 20,
                          ),
                          const SizedBox(width: AppTheme.spacingS),
                          Expanded(
                            child: Text(
                              'Los campos "Nombre" y "Correo Electrónico" son siempre obligatorios y no se pueden desactivar.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppTheme.warningColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppTheme.spacingM),

            // Fields configuration
            Card(
              child: Column(
                children: _fields.asMap().entries.map((entry) {
                  final index = entry.key;
                  final field = entry.value;
                  final isAlwaysRequired = field.id == 'firstName' ||
                                          field.id == 'lastName' ||
                                          field.id == 'email';

                  return Container(
                    decoration: BoxDecoration(
                      border: index < _fields.length - 1
                          ? Border(
                              bottom: BorderSide(
                                color: theme.dividerColor,
                                width: 0.5,
                              ),
                            )
                          : null,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingM),
                      child: Row(
                        children: [
                          // Field info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  field.label,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _getFieldTypeLabel(field.fieldType),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.textTheme.bodySmall?.color,
                                  ),
                                ),
                                if (field.placeholder != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    'Placeholder: ${field.placeholder}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),

                          // Controls
                          Column(
                            children: [
                              // Enabled toggle
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Habilitado',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(width: AppTheme.spacingS),
                                  Switch(
                                    value: isAlwaysRequired ? true : field.isEnabled,
                                    onChanged: isAlwaysRequired
                                        ? null
                                        : (value) => _toggleFieldEnabled(index, value),
                                    activeColor: AppTheme.primaryColor,
                                  ),
                                ],
                              ),

                              // Required toggle
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Obligatorio',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(width: AppTheme.spacingS),
                                  Switch(
                                    value: isAlwaysRequired ? true : field.isRequired,
                                    onChanged: isAlwaysRequired || !field.isEnabled
                                        ? null
                                        : (value) => _toggleFieldRequired(index, value),
                                    activeColor: AppTheme.errorColor,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: AppTheme.spacingXL),

            // Save button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveConfig,
                icon: const Icon(Icons.save),
                label: const Text('Guardar Configuración'),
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
    );
  }

  String _getFieldTypeLabel(String fieldType) {
    switch (fieldType) {
      case 'text':
        return 'Texto';
      case 'email':
        return 'Correo electrónico';
      case 'phone':
        return 'Teléfono';
      case 'date':
        return 'Fecha';
      case 'multiline':
        return 'Texto multilínea';
      case 'checkbox':
        return 'Casilla de verificación';
      case 'select':
        return 'Lista desplegable';
      default:
        return fieldType;
    }
  }
}