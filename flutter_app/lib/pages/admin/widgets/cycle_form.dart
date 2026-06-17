import 'package:flutter/material.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/models/professional_cycle.dart';

class CycleForm extends StatefulWidget {
  final ProfessionalCycle? cycle;
  final Function(ProfessionalCycle) onSave;

  const CycleForm({
    super.key,
    this.cycle,
    required this.onSave,
  });

  @override
  State<CycleForm> createState() => _CycleFormState();
}

class _CycleFormState extends State<CycleForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _durationController;
  late final TextEditingController _ectsController;
  late CycleLevel _selectedLevel;
  late String _selectedFamily;
  late String _selectedBranch;

  @override
  void initState() {
    super.initState();
    final cycle = widget.cycle;

    _titleController = TextEditingController(text: cycle?.title ?? '');
    _durationController = TextEditingController(text: cycle?.duration.toString() ?? '2000');
    _ectsController = TextEditingController(text: cycle?.ectsCredits?.toString() ?? '120');
    _selectedLevel = cycle?.level ?? CycleLevel.gradoSuperior;
    _selectedFamily = cycle != null
        ? ProfessionalFamilies.getById(cycle.cfIdFamilia)?.nombre ?? ProfessionalFamilies.values.first.nombre
        : ProfessionalFamilies.values.first.nombre;
    _selectedBranch = cycle != null
        ? KnowledgeBranches.getById(cycle.cfIdRama)?.nombre ?? KnowledgeBranches.values.first.nombre
        : KnowledgeBranches.values.first.nombre;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    _ectsController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final now = DateTime.now();

      // Find family and branch IDs
      final familyId = ProfessionalFamilies.getByName(_selectedFamily)?.idFamilia ?? 1;
      final branchId = KnowledgeBranches.getByName(_selectedBranch)?.idRama ?? 1;

      final cycle = ProfessionalCycle(
        id: widget.cycle?.id ?? '0',
        title: _titleController.text.trim(),
        level: _selectedLevel,
        duration: int.tryParse(_durationController.text.trim()) ?? 2000,
        ectsCredits: double.tryParse(_ectsController.text.trim()),
        cfIdFamilia: familyId,
        cfIdRama: branchId,
        createdAt: widget.cycle?.createdAt ?? now,
        updatedAt: now,
      );

      widget.onSave(cycle);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.cycle != null;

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
                color: AppTheme.secondaryColor.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppTheme.radiusM),
                  topRight: Radius.circular(AppTheme.radiusM),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isEditing ? Icons.edit : Icons.work_outline,
                    color: AppTheme.secondaryColor,
                  ),
                  const SizedBox(width: AppTheme.spacingS),
                  Expanded(
                    child: Text(
                      isEditing ? 'Editar Ciclo Formativo' : 'Nuevo Ciclo Formativo',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.secondaryColor,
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
                      Text(
                        'Información Básica',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingM),

                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Título del Ciclo *',
                          hintText: 'Ej: Desarrollo de Aplicaciones Multiplataforma',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'El título es obligatorio';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: AppTheme.spacingM),

                      DropdownButtonFormField<CycleLevel>(
                        initialValue: _selectedLevel,
                        decoration: const InputDecoration(
                          labelText: 'Nivel Profesional *',
                          hintText: 'Selecciona el nivel',
                        ),
                        items: CycleLevel.values.map((level) {
                          return DropdownMenuItem<CycleLevel>(
                            value: level,
                            child: Text(level.displayName),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedLevel = value!;
                          });
                        },
                      ),

                      const SizedBox(height: AppTheme.spacingM),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _durationController,
                              decoration: const InputDecoration(
                                labelText: 'Duración (horas) *',
                                hintText: 'Por defecto: 2000',
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'La duración es obligatoria';
                                }
                                final hours = int.tryParse(value);
                                if (hours == null || hours <= 0) {
                                  return 'Debe ser un número válido';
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
                                labelText: 'Créditos ECTS *',
                                hintText: 'Por defecto: 120',
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Los créditos son obligatorios';
                                }
                                final ects = int.tryParse(value);
                                if (ects == null || ects <= 0) {
                                  return 'Debe ser un número válido';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppTheme.spacingM),

                      DropdownButtonFormField<String>(
                        initialValue: _selectedFamily,
                        decoration: const InputDecoration(
                          labelText: 'Familia Profesional *',
                          hintText: 'Selecciona la familia profesional',
                        ),
                        items: ProfessionalFamilies.values.map((family) {
                          return DropdownMenuItem<String>(
                            value: family.nombre,
                            child: Text(family.nombre),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedFamily = value!;
                          });
                        },
                      ),

                      const SizedBox(height: AppTheme.spacingM),

                      DropdownButtonFormField<String>(
                        initialValue: _selectedBranch,
                        decoration: const InputDecoration(
                          labelText: 'Rama del Conocimiento *',
                          hintText: 'Selecciona la rama del conocimiento',
                        ),
                        items: KnowledgeBranches.values.map((branch) {
                          return DropdownMenuItem<String>(
                            value: branch.nombre,
                            child: Text(branch.nombre),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedBranch = value!;
                          });
                        },
                      ),

                      const SizedBox(height: AppTheme.spacingL),

                      Container(
                        padding: const EdgeInsets.all(AppTheme.spacingM),
                        decoration: BoxDecoration(
                          color: AppTheme.secondaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppTheme.radiusS),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: AppTheme.secondaryColor,
                                  size: 20,
                                ),
                                const SizedBox(width: AppTheme.spacingS),
                                Text(
                                  'Características Avanzadas',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.secondaryColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppTheme.spacingS),
                            Text(
                              'Después de crear el ciclo, podrás añadir:',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppTheme.spacingXS),
                            Text(
                              '• Competencias profesionales, personales y sociales',
                              style: theme.textTheme.bodySmall,
                            ),
                            Text(
                              '• Cualificaciones completas e incompletas',
                              style: theme.textTheme.bodySmall,
                            ),
                            Text(
                              '• Prospectiva del título en el sector',
                              style: theme.textTheme.bodySmall,
                            ),
                            Text(
                              '• Objetivos generales',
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.secondaryColor,
                    ),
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