import 'package:flutter/material.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/models/module.dart';

class ModuleForm extends StatefulWidget {
  final Module? module;
  final Function(Module) onSave;

  const ModuleForm({
    super.key,
    this.module,
    required this.onSave,
  });

  @override
  State<ModuleForm> createState() => _ModuleFormState();
}

class _ModuleFormState extends State<ModuleForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _durationController;
  late final TextEditingController _ectsController;
  late final TextEditingController _identifierCodeController;
  late final TextEditingController _pedagogicalOrientationsController;
  late String _selectedCycleId;

  @override
  void initState() {
    super.initState();
    final module = widget.module;

    _titleController = TextEditingController(text: module?.title ?? '');
    _descriptionController = TextEditingController(text: module?.description ?? '');
    _durationController = TextEditingController(text: module?.durationHours.toString() ?? '');
    _ectsController = TextEditingController(text: module?.ectsCredits?.toString() ?? '');
    _identifierCodeController = TextEditingController(text: module?.identifierCode ?? '');
    _pedagogicalOrientationsController = TextEditingController(text: module?.pedagogicalOrientations ?? '');
    _selectedCycleId = module?.cycleId ?? '1'; // Default cycle ID
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    _ectsController.dispose();
    _identifierCodeController.dispose();
    _pedagogicalOrientationsController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final now = DateTime.now();

      final module = Module(
        id: widget.module?.id ?? '0',
        cycleId: _selectedCycleId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        durationHours: int.tryParse(_durationController.text.trim()) ?? 0,
        ectsCredits: _ectsController.text.trim().isEmpty
            ? null
            : double.tryParse(_ectsController.text.trim()),
        identifierCode: _identifierCodeController.text.trim().isEmpty
            ? null
            : _identifierCodeController.text.trim(),
        pedagogicalOrientations: _pedagogicalOrientationsController.text.trim().isEmpty
            ? null
            : _pedagogicalOrientationsController.text.trim(),
        createdAt: widget.module?.createdAt ?? now,
        updatedAt: now,
      );

      widget.onSave(module);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.module != null;

    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 800, maxHeight: 700),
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
                    isEditing ? Icons.edit : Icons.library_add,
                    color: AppTheme.primaryColor,
                  ),
                  const SizedBox(width: AppTheme.spacingS),
                  Expanded(
                    child: Text(
                      isEditing ? 'Editar Módulo' : 'Nuevo Módulo',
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
                        'Información Básicante',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Título del Módulo *',
                          hintText: 'Ej: Introducción a Flutter',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'El título es obligatorio';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: AppTheme.spacingM),

                      TextFormField(
                        controller: _identifierCodeController,
                        decoration: const InputDecoration(
                          labelText: 'Código de Identificación',
                          hintText: 'Ej: MOD001',
                        ),
                      ),

                      const SizedBox(height: AppTheme.spacingM),

                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Descripción',
                          hintText: 'Descripción del módulo',
                        ),
                        maxLines: 3,
                      ),

                      const SizedBox(height: AppTheme.spacingM),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _durationController,
                              decoration: const InputDecoration(
                                labelText: 'Duración (horas) *',
                                hintText: 'Ej: 120',
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'La duración es obligatoria';
                                }
                                final hours = int.tryParse(value);
                                if (hours == null || hours <= 0) {
                                  return 'Debe ser un número válido mayor a 0';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacingM),
                          Expanded(
                            child: TextFormField(
                              controller: _ectsController,
                              decoration: const InputDecoration(
                                labelText: 'Créditos ECTS',
                                hintText: 'Ej: 6.5',
                              ),
                              keyboardType: TextInputType.numberWithOptions(decimal: true),
                              validator: (value) {
                                if (value != null && value.trim().isNotEmpty) {
                                  final ects = double.tryParse(value);
                                  if (ects == null || ects < 0) {
                                    return 'Debe ser un número válido';
                                  }
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppTheme.spacingL),

                      // Pedagogical Orientations
                      Text(
                        'Orientaciones Pedagógicas',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      TextFormField(
                        controller: _pedagogicalOrientationsController,
                        decoration: const InputDecoration(
                          labelText: 'Orientaciones Pedagógicas',
                          hintText: 'Describe las orientaciones pedagógicas del módulo...',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 5,
                      ),

                      const SizedBox(height: AppTheme.spacingL),

                      // Note about additional features
                      Container(
                        padding: const EdgeInsets.all(AppTheme.spacingM),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppTheme.radiusS),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: AppTheme.primaryColor,
                                  size: 20,
                                ),
                                const SizedBox(width: AppTheme.spacingS),
                                Text(
                                  'Características Avanzadas',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppTheme.spacingS),
                            Text(
                              'Después de crear el módulo, podrás añadir:',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppTheme.spacingXS),
                            Text(
                              '• Resultados de Aprendizaje (RA) y Criterios de Evaluación (CE)',
                              style: theme.textTheme.bodySmall,
                            ),
                            Text(
                              '• Contenidos Básicos y Bloques de Contenido',
                              style: theme.textTheme.bodySmall,
                            ),
                            Text(
                              '• Vinculación con Ciclos Profesionales',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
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