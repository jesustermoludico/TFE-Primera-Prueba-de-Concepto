import 'package:flutter/material.dart';
import 'package:thinkeducation/models/course.dart';
import 'package:thinkeducation/models/curricular_design.dart';
import 'package:thinkeducation/theme/app_theme.dart';

class CurricularDesignPage extends StatefulWidget {
  final Course course;
  final CurricularDesign? curricularDesign;

  const CurricularDesignPage({
    super.key,
    required this.course,
    this.curricularDesign,
  });

  @override
  State<CurricularDesignPage> createState() => _CurricularDesignPageState();
}

class _CurricularDesignPageState extends State<CurricularDesignPage> {
  final _formKey = GlobalKey<FormState>();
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
    if (widget.curricularDesign != null) {
      final design = widget.curricularDesign!;
      _ectsController.text = design.ectsCreditsEquivalence;
      _identificationCodeController.text = design.identificationCode;
      _pedagogicalOrientationsController.text = design.pedagogicalOrientations;
      _learningOutcomes = List.from(design.learningOutcomes);
      _contentBlocks = List.from(design.basicContent.contentBlocks);
    }
  }

  @override
  void dispose() {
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

  void _saveCurricularDesign() {
    if (_formKey.currentState!.validate()) {
      final now = DateTime.now();
      final curricularDesign = CurricularDesign(
        id: widget.curricularDesign?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        courseId: widget.course.id,
        ectsCreditsEquivalence: _ectsController.text,
        identificationCode: _identificationCodeController.text,
        learningOutcomes: _learningOutcomes,
        basicContent: BasicContent(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          contentBlocks: _contentBlocks,
        ),
        pedagogicalOrientations: _pedagogicalOrientationsController.text,
        createdAt: widget.curricularDesign?.createdAt ?? now,
        updatedAt: now,
      );

      Navigator.pop(context, curricularDesign);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Diseño Curricular - ${widget.course.title}'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          TextButton(
            onPressed: _saveCurricularDesign,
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
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _ectsController,
                    decoration: const InputDecoration(
                      labelText: 'Equivalencia en créditos ECTS',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Este campo es obligatorio';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _identificationCodeController,
                    decoration: const InputDecoration(
                      labelText: 'Código de identificación',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Este campo es obligatorio';
                      }
                      return null;
                    },
                  ),
                ),
              ],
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
                hintText: 'Describa las orientaciones pedagógicas del curso...',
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
            onPressed: _saveCurricularDesign,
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