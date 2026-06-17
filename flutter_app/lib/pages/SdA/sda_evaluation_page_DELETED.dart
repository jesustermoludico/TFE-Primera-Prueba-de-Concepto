import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'builder/sda_builder.dart';
import '../../models/sda_evaluation_instrument.dart';

//Este archivo será eliminable en un futuro cercano.

class SdAEvaluationPage extends StatefulWidget {
  final int sessionIndex;
  final String sessionDescription;
  final String generalDescription;
  final Map<String, Map<String, bool>> sessionSelections;
  final Map<String, dynamic> moduleData;

  const SdAEvaluationPage({
    super.key,
    required this.sessionIndex,
    required this.sessionDescription,
    required this.generalDescription,
    required this.sessionSelections,
    required this.moduleData,
  });

  @override
  State<SdAEvaluationPage> createState() => _SdAEvaluationPageState();
}

class _SdAEvaluationPageState extends State<SdAEvaluationPage> {
  int _numeroInstrumentos = 1;
  List<Map<String, dynamic>> _instrumentos = [];

  @override
  void initState() {
    super.initState();
    _initializeInstrumentos();
  }

  void _initializeInstrumentos() {
    _instrumentos = List.generate(_numeroInstrumentos, (index) => {
      'titulo': '',
      'tipoEvaluacion': 'Lista de control', // 'Lista de control' o 'Lista de Valoración'
      'tipoContenido': 'RA/CE', // 'RA/CE' o 'Skills'
      'tipoEvaluador': 'Profesor', // 'Profesor', 'Alumno' o 'Coevaluación'
      'descripcion': '', // Input de descripción
      'elementoSeleccionado': null, // Elemento seleccionado del dropdown
    });
  }

  void _updateNumeroInstrumentos(int numero) {
    setState(() {
      _numeroInstrumentos = numero;
      _initializeInstrumentos();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('Evaluación Sesión ${widget.sessionIndex + 1}'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ElevatedButton(
              onPressed: _guardarInstrumentos,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Guardar',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    const Color(0xFF1C1C1E),
                    const Color(0xFF2C2C2E),
                  ]
                : [
                    const Color(0xFFF2F2F7),
                    const Color(0xFFFFFFFF),
                  ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header section
              _buildHeaderSection(theme),
              const SizedBox(height: AppTheme.spacingXL),

              // Curriculum buttons section
              _buildCurriculumButtonsSection(theme),
              const SizedBox(height: AppTheme.spacingXL),

              // Evaluation instruments section
              _buildEvaluationInstrumentsSection(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.accentColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.assessment,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Instrumentos de evaluación de la sesión',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.accentColor,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingXS),
                    Text(
                      'Sesión ${widget.sessionIndex + 1}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),

          // Descripción SdA y Descripción de sesión al mismo nivel
          Row(
            children: [
              // Descripción General
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Descripción General',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingS),
                    ElevatedButton.icon(
                      onPressed: () => _showDescriptionDialog('Descripción General', widget.generalDescription),
                      icon: const Icon(Icons.description, size: 18),
                      label: const Text('Ver/Editar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.spacingL),
              // Descripción de Sesión
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Descripción de la Sesión',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingS),
                    ElevatedButton.icon(
                      onPressed: () => _showDescriptionDialog('Descripción de la Sesión', widget.sessionDescription),
                      icon: const Icon(Icons.description, size: 18),
                      label: const Text('Ver/Editar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.secondaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.spacingL),
              // Selector de número de instrumentos
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Número de instrumentos',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingS),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: theme.brightness == Brightness.dark
                            ? Colors.grey[800]
                            : Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _numeroInstrumentos,
                          items: List.generate(10, (index) => index + 1)
                              .map((number) => DropdownMenuItem(
                                    value: number,
                                    child: Text('$number'),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              _updateNumeroInstrumentos(value);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCurriculumButtonsSection(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Elementos Curriculares de la Sesión',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),
          _buildCurriculumButtons(theme),
        ],
      ),
    );
  }

  Widget _buildCurriculumButtons(ThemeData theme) {
    final buttons = [
      {
        'icon': Icons.school_outlined,
        'label': 'Orientaciones',
        'category': 'orientaciones',
      },
      {
        'icon': Icons.trending_up,
        'label': 'Prospectiva',
        'category': 'prospectiva',
      },
      {
        'icon': Icons.assignment,
        'label': 'RA/CE',
        'category': 'ra_ce',
      },
      {
        'icon': Icons.library_books,
        'label': 'Contenidos',
        'category': 'contenidos',
      },
      {
        'icon': Icons.flag,
        'label': 'ObG',
        'category': 'objetivos',
      },
      {
        'icon': Icons.psychology,
        'label': 'CPPs',
        'category': 'competencias',
      },
      {
        'icon': Icons.lightbulb,
        'label': 'Metodologías',
        'category': 'metodologias',
      },
      {
        'icon': Icons.emoji_emotions,
        'label': 'Skills',
        'category': 'softskills',
      },
      {
        'icon': Icons.public,
        'label': 'ODs',
        'category': 'ods',
      },
      {
        'icon': Icons.rocket_launch,
        'label': 'XXI',
        'category': 'retos',
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        childAspectRatio: 1.6,
        crossAxisSpacing: AppTheme.spacingM,
        mainAxisSpacing: AppTheme.spacingS,
      ),
      itemCount: buttons.length,
      itemBuilder: (context, index) {
        final button = buttons[index];
        final selectedCount = _getSelectedCountForCategory(button['category'] as String);
        final hasSelections = selectedCount > 0;

        return _buildMenuButton(
          context,
          button['icon'] as IconData,
          button['label'] as String,
          button['category'] as String,
          hasSelections ? AppTheme.successColor : Colors.grey,
          selectedCount,
        );
      },
    );
  }

  Widget _buildMenuButton(
    BuildContext context,
    IconData icon,
    String label,
    String category,
    Color accentColor,
    int selectedCount,
  ) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _showCategoryDialog(category, label),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: accentColor,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icono principal
                Icon(
                  icon,
                  size: 24,
                  color: accentColor,
                ),
                const SizedBox(height: AppTheme.spacingXS),

                // Título del botón
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),

                // Contador de elementos seleccionados
                if (selectedCount > 0) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.successColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$selectedCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEvaluationInstrumentsSection(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Instrumentos de Evaluación',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),
          ...List.generate(_numeroInstrumentos, (index) {
            return _buildInstrumentCard(theme, index);
          }),
        ],
      ),
    );
  }

  Widget _buildInstrumentCard(ThemeData theme, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
        color: theme.scaffoldBackgroundColor,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Instrumento ${index + 1}',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.secondaryColor,
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),

          // Título del instrumento
          TextField(
            decoration: InputDecoration(
              labelText: 'Título del instrumento',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            onChanged: (value) {
              setState(() {
                _instrumentos[index]['titulo'] = value;
              });
            },
          ),
          const SizedBox(height: AppTheme.spacingL),

          // Botones de configuración (todos en una fila)
          Row(
            children: [
              // Grupo 1: Lista de Control / Lista de Valoración
              Expanded(
                flex: 2,
                child: _buildToggleButtonGroup(
                  index,
                  'tipoEvaluacion',
                  ['Lista de control', 'Lista de Valoración'],
                  theme,
                ),
              ),
              const SizedBox(width: AppTheme.spacingS),
              // Grupo 2: Skills / RA/CE
              Expanded(
                flex: 1,
                child: _buildToggleButtonGroup(
                  index,
                  'tipoContenido',
                  ['Skills', 'RA/CE'],
                  theme,
                ),
              ),
              const SizedBox(width: AppTheme.spacingS),
              // Grupo 3: Tipo de evaluador (con color diferente)
              Expanded(
                flex: 2,
                child: _buildToggleButtonGroupWithColor(
                  index,
                  'tipoEvaluador',
                  ['Profesor', 'Alumno', 'Coevaluación'],
                  theme,
                  AppTheme.accentColor, // Color diferente para evaluadores
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingL),

          // Input de descripción
          TextField(
            decoration: InputDecoration(
              labelText: 'Descripción adicional',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            maxLines: 3,
            onChanged: (value) {
              setState(() {
                _instrumentos[index]['descripcion'] = value;
              });
            },
          ),
          const SizedBox(height: AppTheme.spacingM),

          // Selector dinámico según tipo de contenido
          _buildDynamicSelector(theme, index),
        ],
      ),
    );
  }

  Widget _buildDynamicSelector(ThemeData theme, int index) {
    final tipoContenido = _instrumentos[index]['tipoContenido'];
    final List<Map<String, dynamic>> elementos;

    if (tipoContenido == 'RA/CE') {
      elementos = _getSelectedRACEElements();
    } else {
      elementos = _getSelectedSkillsElements();
    }

    if (elementos.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Text(
          tipoContenido == 'RA/CE'
            ? 'No hay elementos RA/CE seleccionados en esta sesión'
            : 'No hay Skills seleccionados en esta sesión',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
      );
    }

    // Verificar si el valor seleccionado actualmente existe en la nueva lista
    final currentValue = _instrumentos[index]['elementoSeleccionado'];
    final isCurrentValueValid = currentValue == null ||
        elementos.any((elemento) => elemento['id'] == currentValue);

    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: tipoContenido == 'RA/CE' ? 'Seleccionar RA/CE' : 'Seleccionar Skill',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      initialValue: isCurrentValueValid ? currentValue : null,
      items: elementos.map((elemento) {
        return DropdownMenuItem<String>(
          value: elemento['id'],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${elemento['type']}: ${elemento['text']}',
                style: theme.textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _instrumentos[index]['elementoSeleccionado'] = value;
        });
      },
    );
  }

  List<Map<String, dynamic>> _getSelectedRACEElements() {
    final List<Map<String, dynamic>> selectedElements = [];

    // Obtener RA seleccionados
    final raSelections = widget.sessionSelections['ra'];
    final raList = widget.moduleData['grupo_ra_con_sus_ce'] as List?;

    if (raList != null && raSelections != null) {
      for (final ra in raList) {
        final raId = ra['id_ra'].toString();
        if (raSelections[raId] == true) {
          selectedElements.add({
            'id': raId,
            'text': ra['ra_descripcion'],
            'type': 'RA',
          });
        }

        // Obtener CE seleccionados de este RA
        final ceSelections = widget.sessionSelections['ce'];
        if (ceSelections != null) {
          final criterios = ra['criterios_evaluacion'] as List;
          for (final ce in criterios) {
            final ceId = ce['id_ce'].toString();
            if (ceSelections[ceId] == true) {
              selectedElements.add({
                'id': ceId,
                'text': ce['ce_descripcion'],
                'type': 'CE',
              });
            }
          }
        }
      }
    }

    return selectedElements;
  }

  List<Map<String, dynamic>> _getSelectedSkillsElements() {
    final List<Map<String, dynamic>> selectedElements = [];

    final softskillsSelections = widget.sessionSelections['softskills'];
    final softskillsList = widget.moduleData['softskills'] as List?;

    if (softskillsList != null && softskillsSelections != null) {
      for (final categoria in softskillsList) {
        final items = categoria['softskills_items'] as List;
        for (final item in items) {
          final itemId = item['id_softskills_items'].toString();
          if (softskillsSelections[itemId] == true) {
            selectedElements.add({
              'id': itemId,
              'text': item['sk_item_titulo'],
              'type': 'Skill',
            });
          }
        }
      }
    }

    return selectedElements;
  }

  int _getSelectedCountForCategory(String category) {
    // Mapear las categorías de los botones a las claves de sessionSelections
    String selectionKey = category;
    switch (category) {
      case 'ra_ce':
        // Combinar RA y CE
        final raCount = widget.sessionSelections['ra']?.values.where((selected) => selected).length ?? 0;
        final ceCount = widget.sessionSelections['ce']?.values.where((selected) => selected).length ?? 0;
        return raCount + ceCount;
      case 'contenidos':
        // Contenidos combina bloques + elementos
        final bloquesCount = widget.sessionSelections['bloques']?.values.where((selected) => selected).length ?? 0;
        final elementosCount = widget.sessionSelections['elementos']?.values.where((selected) => selected).length ?? 0;
        return bloquesCount + elementosCount;
      case 'objetivos':
        selectionKey = 'objetivos';
        break;
      case 'competencias':
        selectionKey = 'competencias';
        break;
      case 'ods':
        // ODS combina ods + metas
        final odsCount = widget.sessionSelections['ods']?.values.where((selected) => selected).length ?? 0;
        final metasCount = widget.sessionSelections['metas']?.values.where((selected) => selected).length ?? 0;
        return odsCount + metasCount;
      case 'retos':
        selectionKey = 'retos';
        break;
    }

    final categorySelections = widget.sessionSelections[selectionKey];
    if (categorySelections == null) return 0;
    return categorySelections.values.where((selected) => selected).length;
  }

  void _showCategoryDialog(String category, String title) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          height: MediaQuery.of(context).size.height * 0.8,
          constraints: const BoxConstraints(maxWidth: 1000, maxHeight: 700),
          child: _buildCategoryContent(category, title),
        ),
      ),
    );
  }

  Widget _buildCategoryContent(String category, String title) {
    final theme = Theme.of(context);

    return Column(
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
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        // Content
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            child: _buildCategoryItems(category),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryItems(String category) {
    switch (category) {
      case 'orientaciones':
        return _buildReadOnlyOrientacionesItems();
      case 'prospectiva':
        return _buildReadOnlyProspectivaItems();
      case 'ra_ce':
        return _buildReadOnlyRACEItems();
      case 'contenidos':
        return _buildReadOnlyContenidosItems();
      case 'objetivos':
        return _buildReadOnlyObjetivosItems();
      case 'competencias':
        return _buildReadOnlyCompetenciasItems();
      case 'metodologias':
        return _buildReadOnlyMetodologiasItems();
      case 'softskills':
        return _buildReadOnlySoftskillsItems();
      case 'ods':
        return _buildReadOnlyODSItems();
      case 'retos':
        return _buildReadOnlyRetosItems();
      default:
        return const Center(child: Text('Contenido no disponible para esta categoría'));
    }
  }

  Widget _buildReadOnlyOrientacionesItems() {
    final orientaciones = widget.moduleData['orientaciones_pedagogicas'] as String?;
    final orientacionesSelections = widget.sessionSelections['orientaciones'];

    if (orientaciones == null || orientaciones.isEmpty) {
      return const Center(child: Text('No hay orientaciones pedagógicas disponibles'));
    }

    final isSelected = orientacionesSelections?['orientaciones'] ?? false;

    return SingleChildScrollView(
      child: CheckboxListTile(
        title: Text(
          orientaciones,
          style: TextStyle(
            color: isSelected ? AppTheme.accentColor : null,
          ),
        ),
        value: isSelected,
        onChanged: null, // Disabled
      ),
    );
  }

  Widget _buildReadOnlyProspectivaItems() {
    final prospectiva = widget.moduleData['informacion_ciclo']['cf_prospectiva_descripcion'] as String?;
    final prospectivaSelections = widget.sessionSelections['prospectiva'];

    if (prospectiva == null || prospectiva.isEmpty) {
      return const Center(child: Text('No hay información de prospectiva disponible'));
    }

    final isSelected = prospectivaSelections?['prospectiva'] ?? false;

    return ListTile(
      title: Text(
        prospectiva,
        style: TextStyle(
          color: isSelected ? AppTheme.accentColor : null,
        ),
      ),
      leading: Checkbox(
        value: isSelected,
        onChanged: null, // Disabled
      ),
    );
  }

  Widget _buildReadOnlyRACEItems() {
    final raList = widget.moduleData['grupo_ra_con_sus_ce'] as List?;
    final raSelections = widget.sessionSelections['ra'];
    final ceSelections = widget.sessionSelections['ce'];

    if (raList == null || raList.isEmpty) {
      return const Center(child: Text('No hay RA/CE disponibles'));
    }

    return ListView.builder(
      itemCount: raList.length,
      itemBuilder: (context, index) {
        final ra = raList[index];
        final raId = ra['id_ra'].toString();
        final criterios = ra['criterios_evaluacion'] as List;
        final isRASelected = raSelections?[raId] ?? false;

        return ExpansionTile(
          title: CheckboxListTile(
            title: Text(
              ra['ra_descripcion'],
              style: TextStyle(
                color: isRASelected ? AppTheme.accentColor : null,
              ),
            ),
            value: isRASelected,
            onChanged: null, // Disabled
          ),
          children: criterios.map<Widget>((ce) {
            final ceId = ce['id_ce'].toString();
            final isCESelected = ceSelections?[ceId] ?? false;

            return Padding(
              padding: const EdgeInsets.only(left: 32.0),
              child: CheckboxListTile(
                title: Text(
                  ce['ce_descripcion'],
                  style: TextStyle(
                    color: isCESelected ? AppTheme.accentColor : null,
                  ),
                ),
                value: isCESelected,
                onChanged: null, // Disabled
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildReadOnlyContenidosItems() {
    final bloquesList = widget.moduleData['bloques_contenidos'] as List?;
    final bloquesSelections = widget.sessionSelections['bloques'];

    if (bloquesList == null || bloquesList.isEmpty) {
      return const Center(child: Text('No hay bloques de contenidos disponibles'));
    }

    return ListView.builder(
      itemCount: bloquesList.length,
      itemBuilder: (context, index) {
        final bloque = bloquesList[index];
        final bloqueId = bloque['id_bloque'].toString();
        final elementos = bloque['elementos_bloque'] as List;
        final isBloqueSelected = bloquesSelections?[bloqueId] ?? false;

        return ExpansionTile(
          title: CheckboxListTile(
            title: Text(
              bloque['contenido_titulo'],
              style: TextStyle(
                color: isBloqueSelected ? AppTheme.accentColor : null,
              ),
            ),
            value: isBloqueSelected,
            onChanged: null, // Disabled
          ),
          children: elementos.map<Widget>((elemento) {
            final elementoId = elemento['id_elemento']?.toString() ?? '';
            // Verificar tanto en bloques como en elementos
            final isElementoSelectedInBloques = bloquesSelections?[elementoId] ?? false;
            final elementosSelections = widget.sessionSelections['elementos'];
            final isElementoSelectedInElementos = elementosSelections?[elementoId] ?? false;
            final isElementoSelected = isElementoSelectedInBloques || isElementoSelectedInElementos;

            return Padding(
              padding: const EdgeInsets.only(left: 32.0),
              child: CheckboxListTile(
                title: Text(
                  elemento['elemento_contenidos_descripcion'] ?? 'Sin título',
                  style: TextStyle(
                    color: isElementoSelected ? AppTheme.accentColor : null,
                  ),
                ),
                value: isElementoSelected,
                onChanged: null, // Disabled
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildReadOnlyMetodologiasItems() {
    final metodologiasList = widget.moduleData['metodologias'] as List?;
    final metodologiasSelections = widget.sessionSelections['metodologias'];

    if (metodologiasList == null || metodologiasList.isEmpty) {
      return const Center(child: Text('No hay metodologías disponibles'));
    }

    return ListView.builder(
      itemCount: metodologiasList.length,
      itemBuilder: (context, index) {
        final metodologia = metodologiasList[index];
        final metodologiaId = metodologia['id_metodologia'].toString();
        final isSelected = metodologiasSelections?[metodologiaId] ?? false;

        return CheckboxListTile(
          title: Text(
            metodologia['metodologia_titulo'],
            style: TextStyle(
              color: isSelected ? AppTheme.accentColor : null,
            ),
          ),
          subtitle: metodologia['metodologia_descripcion'] != null
              ? Text(
                  metodologia['metodologia_descripcion'],
                  style: TextStyle(
                    color: isSelected ? AppTheme.accentColor : null,
                  ),
                )
              : null,
          value: isSelected,
          onChanged: null, // Disabled
        );
      },
    );
  }

  Widget _buildReadOnlySoftskillsItems() {
    final softskillsList = widget.moduleData['softskills'] as List?;
    final softskillsSelections = widget.sessionSelections['softskills'];

    if (softskillsList == null || softskillsList.isEmpty) {
      return const Center(child: Text('No hay softskills disponibles'));
    }

    return ListView.builder(
      itemCount: softskillsList.length,
      itemBuilder: (context, index) {
        final categoria = softskillsList[index];
        final items = categoria['softskills_items'] as List;

        return ExpansionTile(
          title: Text(categoria['sk_cat_nombre']),
          subtitle: Text(categoria['sk_cat_descripcion']),
          children: items.map<Widget>((item) {
            final itemId = item['id_softskills_items'].toString();
            final isSelected = softskillsSelections?[itemId] ?? false;

            return Padding(
              padding: const EdgeInsets.only(left: 32.0),
              child: CheckboxListTile(
                title: Text(
                  item['sk_item_titulo'],
                  style: TextStyle(
                    color: isSelected ? AppTheme.accentColor : null,
                  ),
                ),
                subtitle: Text(
                  item['sk_item_descripcion'],
                  style: TextStyle(
                    color: isSelected ? AppTheme.accentColor : null,
                  ),
                ),
                value: isSelected,
                onChanged: null, // Disabled
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildReadOnlyObjetivosItems() {
    final objetivosList = widget.moduleData['objetivos_generales_del_ciclo'] as List?;
    final objetivosSelections = widget.sessionSelections['objetivos'];

    if (objetivosList == null || objetivosList.isEmpty) {
      return const Center(child: Text('No hay objetivos generales disponibles'));
    }

    return ListView.builder(
      itemCount: objetivosList.length,
      itemBuilder: (context, index) {
        final objetivo = objetivosList[index];
        final objetivoId = objetivo['id_objetivo_general'].toString();
        final isSelected = objetivosSelections?[objetivoId] ?? false;

        return CheckboxListTile(
          title: Text(
            objetivo['og_descripcion'],
            style: TextStyle(
              color: isSelected ? AppTheme.accentColor : null,
            ),
          ),
          value: isSelected,
          onChanged: null, // Disabled
        );
      },
    );
  }

  Widget _buildReadOnlyCompetenciasItems() {
    final competenciasList = widget.moduleData['competencias_profesionales_personales_sociales_del_ciclo'] as List?;
    final competenciasSelections = widget.sessionSelections['competencias'];

    if (competenciasList == null || competenciasList.isEmpty) {
      return const Center(child: Text('No hay competencias disponibles'));
    }

    return ListView.builder(
      itemCount: competenciasList.length,
      itemBuilder: (context, index) {
        final competencia = competenciasList[index];
        final competenciaId = competencia['id_competencia'].toString();
        final isSelected = competenciasSelections?[competenciaId] ?? false;

        return CheckboxListTile(
          title: Text(
            '${competencia['ccps_letra']}) ${competencia['ccps_descripcion']}',
            style: TextStyle(
              color: isSelected ? AppTheme.accentColor : null,
            ),
          ),
          value: isSelected,
          onChanged: null, // Disabled
        );
      },
    );
  }

  Widget _buildReadOnlyODSItems() {
    final odsList = widget.moduleData['ods'] as List?;
    final odsSelections = widget.sessionSelections['ods'];
    final metasSelections = widget.sessionSelections['metas'];

    if (odsList == null || odsList.isEmpty) {
      return const Center(child: Text('No hay ODS disponibles'));
    }

    return ListView.builder(
      itemCount: odsList.length,
      itemBuilder: (context, index) {
        final ods = odsList[index];
        final odsId = ods['id_ods'].toString();
        final metas = ods['metas'] as List;
        final isODSSelected = odsSelections?[odsId] ?? false;

        // Verificar si alguna meta de este ODS está seleccionada
        final hasSelectedMetas = metas.any((meta) {
          final metaId = meta['id_meta'].toString();
          return metasSelections?[metaId] ?? false;
        });

        // El ODS se destaca si está seleccionado directamente o tiene metas seleccionadas
        final shouldHighlightODS = isODSSelected || hasSelectedMetas;

        return ExpansionTile(
          title: CheckboxListTile(
            title: Text(
              '${ods['ods_codigo']}. ${ods['ods_titulo']}',
              style: TextStyle(
                color: shouldHighlightODS ? AppTheme.accentColor : null,
              ),
            ),
            subtitle: Text(
              ods['ods_descripcion'],
              style: TextStyle(
                color: shouldHighlightODS ? AppTheme.accentColor : null,
              ),
            ),
            value: isODSSelected,
            onChanged: null, // Disabled
          ),
          children: metas.map<Widget>((meta) {
            final metaId = meta['id_meta'].toString();
            final isMetaSelected = metasSelections?[metaId] ?? false;

            return Padding(
              padding: const EdgeInsets.only(left: 32.0),
              child: CheckboxListTile(
                title: Text(
                  'Meta ${meta['meta_codigo']}',
                  style: TextStyle(
                    color: isMetaSelected ? AppTheme.accentColor : null,
                  ),
                ),
                subtitle: Text(
                  meta['meta_descripcion'],
                  style: TextStyle(
                    color: isMetaSelected ? AppTheme.accentColor : null,
                  ),
                ),
                value: isMetaSelected,
                onChanged: null, // Disabled
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildReadOnlyRetosItems() {
    final retosList = widget.moduleData['retos_siglo_xxi'] as List?;
    final retosSelections = widget.sessionSelections['retos'];

    if (retosList == null || retosList.isEmpty) {
      return const Center(child: Text('No hay retos del siglo XXI disponibles'));
    }

    return ListView.builder(
      itemCount: retosList.length,
      itemBuilder: (context, index) {
        final reto = retosList[index];
        final retoId = reto['id_reto'].toString();
        final isSelected = retosSelections?[retoId] ?? false;

        return CheckboxListTile(
          title: Text(
            reto['reto_titulo'],
            style: TextStyle(
              color: isSelected ? AppTheme.accentColor : null,
            ),
          ),
          subtitle: Text(
            reto['reto_descripcion'],
            style: TextStyle(
              color: isSelected ? AppTheme.accentColor : null,
            ),
          ),
          value: isSelected,
          onChanged: null, // Disabled
        );
      },
    );
  }


  Widget _buildToggleButtonGroup(
    int blockIndex,
    String propertyKey,
    List<String> options,
    ThemeData theme,
  ) {
    final currentValue = _instrumentos[blockIndex][propertyKey];

    return Row(
      children: options.map((option) {
        final isSelected = currentValue == option;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(
              right: option == options.first ? AppTheme.spacingXS : 0,
              left: option == options.last ? AppTheme.spacingXS : 0,
            ),
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  _instrumentos[blockIndex][propertyKey] = option;
                  // Reset elementoSeleccionado when changing tipoContenido
                  if (propertyKey == 'tipoContenido') {
                    _instrumentos[blockIndex]['elementoSeleccionado'] = null;
                  }
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isSelected ? AppTheme.primaryColor : Colors.grey.shade300,
                foregroundColor: isSelected ? Colors.white : Colors.grey.shade700,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.horizontal(
                    left: option == options.first ? const Radius.circular(8) : Radius.zero,
                    right: option == options.last ? const Radius.circular(8) : Radius.zero,
                  ),
                ),
                elevation: isSelected ? 2 : 0,
              ),
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildToggleButtonGroupWithColor(
    int blockIndex,
    String propertyKey,
    List<String> options,
    ThemeData theme,
    Color selectedColor,
  ) {
    final currentValue = _instrumentos[blockIndex][propertyKey];

    return Row(
      children: options.map((option) {
        final isSelected = currentValue == option;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(
              right: option == options.first ? AppTheme.spacingXS : 0,
              left: option == options.last ? AppTheme.spacingXS : 0,
            ),
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  _instrumentos[blockIndex][propertyKey] = option;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isSelected ? selectedColor : Colors.grey.shade300,
                foregroundColor: isSelected ? Colors.white : Colors.grey.shade700,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.horizontal(
                    left: option == options.first ? const Radius.circular(8) : Radius.zero,
                    right: option == options.last ? const Radius.circular(8) : Radius.zero,
                  ),
                ),
                elevation: isSelected ? 2 : 0,
              ),
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _showDescriptionDialog(String title, String description) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(
            child: Text(description.isEmpty ? 'Sin descripción' : description),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  // Método para guardar instrumentos en el builder
  void _guardarInstrumentos() {
    try {
      // Crear lista de instrumentos a partir de los datos actuales
      List<SdAEvaluationInstrument> instruments = [];

      for (int i = 0; i < _instrumentos.length; i++) {
        final instrumento = _instrumentos[i];
        instruments.add(SdAEvaluationInstrument(
          titulo: instrumento['titulo'] ?? '',
          tipoEvaluacion: instrumento['tipoEvaluacion'] ?? 'Lista de control',
          tipoContenido: instrumento['tipoContenido'] ?? 'RA/CE',
          tipoEvaluador: instrumento['tipoEvaluador'] ?? 'Profesor',
          descripcion: instrumento['descripcion'] ?? '',
          elementoSeleccionado: instrumento['elementoSeleccionado'],
        ));
      }

        /**
         * BUILDER MANAGER DESACTIVADO TEMPORALMENTE
         */
      //final builderManager = SdABuilderManager();
      //builderManager.builder.updateSessionInstruments(widget.sessionIndex, instruments);

      // Mostrar confirmación
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Instrumentos de evaluación guardados para la sesión ${widget.sessionIndex + 1}'),
          backgroundColor: AppTheme.successColor,
          duration: const Duration(seconds: 2),
        ),
      );

      // Debug: mostrar datos guardados
      //final sdaData = builderManager.build();
      //if (sdaData != null) {
      //  print('=== SdA Data Guardado ===');
      //  print('Descripción SdA: ${sdaData.descripcionSdA}');
      //  print('Número de sesiones: ${sdaData.numeroSesiones}');
      //  print('Duración de sesiones: ${sdaData.duracionSesiones} minutos');
      //  print('Sesión ${widget.sessionIndex + 1} instrumentos: ${instruments.length}');
      //  for (var instrument in instruments) {
      //    print('  - ${instrument.titulo} (${instrument.tipoEvaluacion}, ${instrument.tipoContenido})');
      //  }
      //}

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar instrumentos: $e'),
          backgroundColor: AppTheme.errorColor,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}