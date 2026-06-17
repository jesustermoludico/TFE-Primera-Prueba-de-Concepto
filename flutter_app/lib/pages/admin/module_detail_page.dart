import 'package:flutter/material.dart';
import 'package:thinkeducation/models/module.dart';
import 'package:thinkeducation/models/curricular_design.dart';
import 'package:thinkeducation/models/module_learning_outcome.dart' as module_outcome;
import 'package:thinkeducation/models/module_content_block.dart' as module_content;
import 'package:thinkeducation/theme/app_theme.dart';

class ModuleDetailPage extends StatefulWidget {
  final Module module;
  final Function(Module, [Map<String, dynamic>?]) onSave;
  final VoidCallback? onDelete;

  const ModuleDetailPage({
    super.key,
    required this.module,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<ModuleDetailPage> createState() => _ModuleDetailPageState();
}

class _ModuleDetailPageState extends State<ModuleDetailPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationHoursController = TextEditingController();
  final _ectsController = TextEditingController();
  final _identificationCodeController = TextEditingController();
  final _pedagogicalOrientationsController = TextEditingController();

  List<LearningOutcome> _learningOutcomes = [];
  List<ContentBlock> _contentBlocks = [];

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    final module = widget.module;
    _titleController.text = module.title;
    _descriptionController.text = module.description ?? '';
    _durationHoursController.text = module.durationHours.toString();
    _ectsController.text = module.ectsCredits?.toString() ?? '';
    _identificationCodeController.text = module.identifierCode ?? '';
    _pedagogicalOrientationsController.text = module.pedagogicalOrientations ?? '';
    _learningOutcomes = List.from(module.curricularLearningOutcomes);
    _contentBlocks = List.from(module.basicContent.contentBlocks);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _durationHoursController.dispose();
    _ectsController.dispose();
    _identificationCodeController.dispose();
    _pedagogicalOrientationsController.dispose();
    super.dispose();
  }

  void _addLearningOutcome() {
    setState(() {
      _learningOutcomes.add(
        LearningOutcome(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          description: '',
          evaluationCriteria: [],
        ),
      );
    });
  }

  void _removeLearningOutcome(int index) {
    setState(() {
      _learningOutcomes.removeAt(index);
    });
  }

  void _updateLearningOutcome(int index, String description) {
    setState(() {
      _learningOutcomes[index] = _learningOutcomes[index].copyWith(
        description: description,
      );
    });
  }

  void _addEvaluationCriteria(int outcomeIndex) {
    setState(() {
      final criteria = List<EvaluationCriteria>.from(
        _learningOutcomes[outcomeIndex].evaluationCriteria,
      );
      criteria.add(
        EvaluationCriteria(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          description: '',
        ),
      );
      _learningOutcomes[outcomeIndex] = _learningOutcomes[outcomeIndex].copyWith(
        evaluationCriteria: criteria,
      );
    });
  }

  void _removeEvaluationCriteria(int outcomeIndex, int criteriaIndex) {
    setState(() {
      final criteria = List<EvaluationCriteria>.from(
        _learningOutcomes[outcomeIndex].evaluationCriteria,
      );
      criteria.removeAt(criteriaIndex);
      _learningOutcomes[outcomeIndex] = _learningOutcomes[outcomeIndex].copyWith(
        evaluationCriteria: criteria,
      );
    });
  }

  void _updateEvaluationCriteria(int outcomeIndex, int criteriaIndex, String description) {
    setState(() {
      final criteria = List<EvaluationCriteria>.from(
        _learningOutcomes[outcomeIndex].evaluationCriteria,
      );
      criteria[criteriaIndex] = criteria[criteriaIndex].copyWith(
        description: description,
      );
      _learningOutcomes[outcomeIndex] = _learningOutcomes[outcomeIndex].copyWith(
        evaluationCriteria: criteria,
      );
    });
  }

  void _addContentBlock() {
    setState(() {
      _contentBlocks.add(
        ContentBlock(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: '',
          items: [],
        ),
      );
    });
  }

  void _removeContentBlock(int index) {
    setState(() {
      _contentBlocks.removeAt(index);
    });
  }

  void _updateContentBlockTitle(int index, String title) {
    setState(() {
      _contentBlocks[index] = _contentBlocks[index].copyWith(title: title);
    });
  }

  void _addContentBlockItem(int blockIndex) {
    setState(() {
      final items = List<String>.from(_contentBlocks[blockIndex].items);
      items.add('');
      _contentBlocks[blockIndex] = _contentBlocks[blockIndex].copyWith(items: items);
    });
  }

  void _removeContentBlockItem(int blockIndex, int itemIndex) {
    setState(() {
      final items = List<String>.from(_contentBlocks[blockIndex].items);
      items.removeAt(itemIndex);
      _contentBlocks[blockIndex] = _contentBlocks[blockIndex].copyWith(items: items);
    });
  }

  void _updateContentBlockItem(int blockIndex, int itemIndex, String value) {
    setState(() {
      final items = List<String>.from(_contentBlocks[blockIndex].items);
      items[itemIndex] = value;
      _contentBlocks[blockIndex] = _contentBlocks[blockIndex].copyWith(items: items);
    });
  }

  void _saveModule() {
    if (_formKey.currentState!.validate()) {
      final now = DateTime.now();

      // Create the JSON structure that matches the server requirements
      final moduleJson = {
        "modulo": {
          if (widget.module.id != '0') "id_modulo": int.tryParse(widget.module.id) ?? 0,
          "modulo_titulo": _titleController.text,
          "modulo_descripcion": _descriptionController.text,
          "modulo_duracion_horas": int.tryParse(_durationHoursController.text) ?? 0,
          "modulo_creditos_ects": double.tryParse(_ectsController.text) ?? 0,
          "modulo_codigo_identificador": _identificationCodeController.text,
          "modulo_orientaciones_pedagogicas": _pedagogicalOrientationsController.text,
        },
        "resultados_aprendizaje": _learningOutcomes.asMap().entries.map((entry) {
          final index = entry.key;
          final outcome = entry.value;
          final raMap = <String, dynamic>{
            "ra_descripcion": outcome.description,
            "ra_orden": index + 1,
            "criterios_evaluacion": outcome.evaluationCriteria.asMap().entries.map((ceEntry) {
              final ceIndex = ceEntry.key;
              final criteria = ceEntry.value;
              final ceMap = <String, dynamic>{
                "ce_descripcion": criteria.description,
                "ce_orden": ceIndex + 1,
              };
              // Only add id_ce if it exists and is not a generated timestamp
              if (criteria.id.isNotEmpty && !criteria.id.contains(RegExp(r'^\d{13}$'))) {
                final ceId = int.tryParse(criteria.id);
                if (ceId != null && ceId > 0) {
                  ceMap["id_ce"] = ceId;
                }
              }
              return ceMap;
            }).toList(),
          };
          // Only add id_ra if it exists and is not a generated timestamp
          if (outcome.id.isNotEmpty && !outcome.id.contains(RegExp(r'^\d{13}$'))) {
            final raId = int.tryParse(outcome.id);
            if (raId != null && raId > 0) {
              raMap["id_ra"] = raId;
            }
          }
          return raMap;
        }).toList(),
        "bloques_contenido": _contentBlocks.asMap().entries.map((entry) {
          final index = entry.key;
          final block = entry.value;
          final blockMap = <String, dynamic>{
            "contenido_titulo": block.title,
            "contenido_orden": index + 1,
            "elementos": block.items.asMap().entries.map((itemEntry) {
              final itemIndex = itemEntry.key;
              final item = itemEntry.value;
              final elementMap = <String, dynamic>{
                "elemento_contenidos_descripcion": item,
                "elemento_contenidos_orden": itemIndex + 1,
              };
              // For elements, we need to check if it's an existing element with an ID
              // Since we're storing items as strings, we need a different approach
              // For now, we'll assume new elements don't have IDs
              return elementMap;
            }).toList(),
          };
          // Only add id_bloque if it exists and is not a generated timestamp
          if (block.id.isNotEmpty && !block.id.contains(RegExp(r'^\d{13}$'))) {
            final blockId = int.tryParse(block.id);
            if (blockId != null && blockId > 0) {
              blockMap["id_bloque"] = blockId;
            }
          }
          return blockMap;
        }).toList(),
      };

      print('JSON a enviar al servidor: ${moduleJson.toString()}');

      // Convert to module object for compatibility with existing code
      final updatedModule = widget.module.copyWith(
        title: _titleController.text,
        description: _descriptionController.text,
        durationHours: int.tryParse(_durationHoursController.text) ?? 0,
        ectsCredits: double.tryParse(_ectsController.text),
        identifierCode: _identificationCodeController.text,
        pedagogicalOrientations: _pedagogicalOrientationsController.text,
        updatedAt: now,
      );

      widget.onSave(updatedModule, moduleJson);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Diseño Curricular - ${widget.module.title}'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          TextButton(
            onPressed: _saveModule,
            child: const Text(
              'Guardar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBasicInfoSection(theme),
              const SizedBox(height: 32),
              _buildLearningOutcomesSection(theme),
              const SizedBox(height: 32),
              _buildBasicContentSection(theme),
              const SizedBox(height: 32),
              _buildPedagogicalOrientationsSection(theme),
              const SizedBox(height: 40),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información Básica',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Título del Módulo',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Este campo es obligatorio';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción del Módulo',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Este campo es obligatorio';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _durationHoursController,
                    decoration: const InputDecoration(
                      labelText: 'Duración en Horas',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Este campo es obligatorio';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Debe ser un número válido';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _ectsController,
                    decoration: const InputDecoration(
                      labelText: 'Equivalencia en créditos ECTS',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _identificationCodeController,
              decoration: const InputDecoration(
                labelText: 'Código de identificación',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLearningOutcomesSection(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Resultados de Aprendizaje',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addLearningOutcome,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Añadir'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.menuColors['courses'],
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ..._learningOutcomes.asMap().entries.map((entry) {
              final index = entry.key;
              final outcome = entry.value;
              return _buildLearningOutcomeCard(theme, index, outcome);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildLearningOutcomeCard(ThemeData theme, int index, LearningOutcome outcome) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Resultado de Aprendizaje ${index + 1}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _removeLearningOutcome(index),
                  icon: const Icon(Icons.delete),
                  color: Colors.red,
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: outcome.description,
              decoration: const InputDecoration(
                labelText: 'Descripción del resultado de aprendizaje',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              onChanged: (value) => _updateLearningOutcome(index, value),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Criterios de Evaluación',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _addEvaluationCriteria(index),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Añadir Criterio'),
                ),
              ],
            ),
            ...outcome.evaluationCriteria.asMap().entries.map((criteriaEntry) {
              final criteriaIndex = criteriaEntry.key;
              final criteria = criteriaEntry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue: criteria.description,
                        decoration: InputDecoration(
                          labelText: 'Criterio ${criteriaIndex + 1}',
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (value) => _updateEvaluationCriteria(index, criteriaIndex, value),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _removeEvaluationCriteria(index, criteriaIndex),
                      icon: const Icon(Icons.remove_circle),
                      color: Colors.red,
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicContentSection(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Contenidos Básicos',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addContentBlock,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Añadir Bloque'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.menuColors['courses'],
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ..._contentBlocks.asMap().entries.map((entry) {
              final index = entry.key;
              final block = entry.value;
              return _buildContentBlockCard(theme, index, block);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildContentBlockCard(ThemeData theme, int index, ContentBlock block) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: block.title,
                    decoration: InputDecoration(
                      labelText: 'Título del Bloque ${index + 1}',
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (value) => _updateContentBlockTitle(index, value),
                  ),
                ),
                IconButton(
                  onPressed: () => _removeContentBlock(index),
                  icon: const Icon(Icons.delete),
                  color: Colors.red,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Elementos del Bloque',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _addContentBlockItem(index),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Añadir Elemento'),
                ),
              ],
            ),
            ...block.items.asMap().entries.map((itemEntry) {
              final itemIndex = itemEntry.key;
              final item = itemEntry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue: item,
                        decoration: InputDecoration(
                          labelText: 'Elemento ${itemIndex + 1}',
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (value) => _updateContentBlockItem(index, itemIndex, value),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _removeContentBlockItem(index, itemIndex),
                      icon: const Icon(Icons.remove_circle),
                      color: Colors.red,
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildPedagogicalOrientationsSection(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Orientaciones Pedagógicas',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _pedagogicalOrientationsController,
              decoration: const InputDecoration(
                labelText: 'Orientaciones pedagógicas',
                hintText: 'Describa las orientaciones pedagógicas del módulo...',
                border: OutlineInputBorder(),
              ),
              maxLines: 8,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Este campo es obligatorio';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _saveModule,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.menuColors['courses'],
              foregroundColor: Colors.white,
            ),
            child: const Text('Guardar Diseño Curricular'),
          ),
        ),
      ],
    );
  }
}