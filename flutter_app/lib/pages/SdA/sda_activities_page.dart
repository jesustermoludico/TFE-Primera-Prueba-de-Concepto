import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:thinkeducation/pages/SdA/curricular_manager_singleton.dart';
import '../../theme/app_theme.dart';
import 'builder/sda_builder.dart';
import '../../services/api_chat_gpt_library.dart';
import '../../services/api/api_service.dart';
import '../../services/api/api_models.dart';
import '../../services/api/endpoints.dart';
import '../../models/session_activities_response.dart';

// --- NUEVA ARQUITECTURA ---

// import 'package:thinkeducation/widgets/curricular_panel.dart';
// Nota: No usamos CurricularPanel visualmente aquí porque este panel debe mostrar
// las selecciones ESPECÍFICAS de la sesión, no las globales del Singleton.

class SdAActivitiesPage extends StatefulWidget {
  final int sessionIndex;
  final int sessionId;
  final String sessionDescription;
  final String generalDescription;
  // Mantenemos sessionSelections porque define el contexto específico de ESTA sesión
  final Map<String, Map<String, bool>> sessionSelections;

  const SdAActivitiesPage({super.key, required this.sessionIndex, required this.sessionId, required this.sessionDescription, required this.generalDescription, required this.sessionSelections});

  @override
  State<SdAActivitiesPage> createState() => _SdAActivitiesPageState();
}

class _SdAActivitiesPageState extends State<SdAActivitiesPage> {
  // Managers y Servicios
  final _manager = CurricularManager(); // Singleton de datos
  final ChatGPTService _chatGPTService = ChatGPTService();
  final ApiService _apiService = ApiService();

  int _numeroActividades = 1;
  SessionActivitiesResponse? _actividadesExistentes;
  bool _tieneActividadesExistentes = false;
  bool _cargandoActividades = true;

  /// Estructura de cada actividad:
  /// {
  ///   'titulo': String,
  ///   'modalidad': 'Individual' | 'Parejas' | 'Grupal',
  ///   'descripcion': String,
  ///   'selectedSkills': <String>{},  // IDs locales
  ///   'selectedRACE':   <String>{},  // IDs locales
  ///   'evaluaciones': [ ... ]
  /// }
  List<Map<String, dynamic>> _actividades = [];

  // Controladores
  List<TextEditingController> _tituloControllers = [];
  List<TextEditingController> _descripcionControllers = [];
  List<List<TextEditingController>> _evaluacionTituloControllers = [];
  List<List<TextEditingController>> _evaluacionDescripcionControllers = [];

  @override
  void initState() {
    super.initState();
    _apiService.initialize(environment: 'development');
    _verificarDatosManager();
    _cargarActividadesExistentes();
  }

  void _verificarDatosManager() {
    if (_manager.moduleData == null) {
      print('⚠️ ADVERTENCIA: CurricularManager no tiene datos del módulo cargados');
      print('Los elementos curriculares no se mostrarán correctamente');
      // En un entorno real, podrías cargar los datos aquí o mostrar un error
    } else {
      print('✅ CurricularManager tiene datos del módulo');

      // Cargar selecciones específicas de la sesión
      //_manager.setModuleData(widget.sessionSelections);

    }
  }

  @override
  void dispose() {
    for (var c in _tituloControllers) c.dispose();
    for (var c in _descripcionControllers) c.dispose();
    for (var list in _evaluacionTituloControllers) {
      for (var c in list) c.dispose();
    }
    for (var list in _evaluacionDescripcionControllers) {
      for (var c in list) c.dispose();
    }
    // _apiService.dispose(); // No es necesario si es singleton
    super.dispose();
  }

  // =========================
  // Inicialización y helpers
  // =========================

  Future<void> _cargarActividadesExistentes() async {
    try {
      setState(() {
        _cargandoActividades = true;
      });

      // Hacer petición al endpoint actividades/sesion/{id_session}
      final endpoint = ApiEndpoints.replacePathParams(ApiEndpoints.activitiesBySession, {'id_sesion': widget.sessionId});
      final request = ApiRequest(endpoint: endpoint, data: {});

      final response = await _apiService.get<Map<String, dynamic>>(request);

      if (response.isSuccess && response.data != null) {
        try {
          // Intentar parsear como SessionActivitiesResponse
          final actividadesResponse = SessionActivitiesResponse.fromJson(response.data!);

          if (actividadesResponse.hasActivities) {
            // Hay actividades existentes, cargarlas
            setState(() {
              _actividadesExistentes = actividadesResponse;
              _tieneActividadesExistentes = true;
              _cargandoActividades = false;
            });

            _cargarActividadesDesdeServidor(actividadesResponse);
          } else {
            // No hay actividades, inicializar vacío
            setState(() {
              _tieneActividadesExistentes = false;
              _cargandoActividades = false;
            });
            _initializeActividades();
          }
        } catch (e) {
          // Error al parsear, probablemente no hay actividades
          setState(() {
            _tieneActividadesExistentes = false;
            _cargandoActividades = false;
          });
          _initializeActividades();
        }
      } else {
        // Error en la petición o no hay actividades
        setState(() {
          _tieneActividadesExistentes = false;
          _cargandoActividades = false;
        });
        _initializeActividades();
      }
    } catch (e) {
      // Error general, inicializar vacío
      setState(() {
        _tieneActividadesExistentes = false;
        _cargandoActividades = false;
      });
      _initializeActividades();
      debugPrint('Error cargando actividades existentes: $e');
    }
  }

  void _cargarActividadesDesdeServidor(SessionActivitiesResponse response) {
    setState(() {
      _numeroActividades = response.actividades.length;
      _actividades.clear();

      for (ActivityData actividad in response.actividades) {
        // Convertir evaluaciones del servidor a formato local
        List<Map<String, dynamic>> evaluacionesLocales = [];

        for (EvaluationData evaluacion in actividad.evaluaciones) {
          // Obtener IDs de elementos seleccionados
          List<String> elementosSeleccionados = [];

          if (evaluacion.isVinculoCE) {
            // Para CE, usar los IDs de criterios de evaluación
            elementosSeleccionados = evaluacion.criteriosEvaluacion.map((c) => c.idCe.toString()).toList();
          } else if (evaluacion.isVinculoSkills) {
            // Para Skills, usar los IDs de softskills
            elementosSeleccionados = evaluacion.softskills.map((s) => s.idSoftskillsItems.toString()).toList();
          }

          evaluacionesLocales.add({
            'id_evaluacion': evaluacion.idEvaluacion,
            'titulo': evaluacion.evaluacionTitulo,
            'descripcion': evaluacion.evaluacionDescripcion,
            'tipoEvaluacion': evaluacion.tipoEvaluacionUI,
            'tipoContenido': evaluacion.tipoContenidoUI,
            'tipoEvaluador': evaluacion.tipoEvaluadorUI,
            'elementosSeleccionados': elementosSeleccionados,
          });
        }

        // Recopilar todos los elementos seleccionados de todas las evaluaciones
        Set<String> allSelectedSkills = <String>{};
        Set<String> allSelectedRACE = <String>{};

        for (EvaluationData evaluacion in actividad.evaluaciones) {
          if (evaluacion.isVinculoCE) {
            // Agregar IDs de RA y CE
            for (var criterio in evaluacion.criteriosEvaluacion) {
              allSelectedRACE.add(criterio.idCe.toString());
              // También agregar el RA padre si está disponible - - CUIDADO, puede generar problemas. REVISAR ‼️
              allSelectedRACE.add(criterio.idRa.toString());
            }
          } else if (evaluacion.isVinculoSkills) {
            // Agregar IDs de softskills
            for (var softskill in evaluacion.softskills) {
              allSelectedSkills.add(softskill.idSoftskillsItems.toString());
            }
          }
        }

        _actividades.add({
          'id_actividad': actividad.idActividad,
          'titulo': actividad.actividadTitulo,
          'descripcion': actividad.actividadDescripcion,
          'modalidad': 'Individual', // Por defecto, se puede inferir de otros datos si existe
          'selectedSkills': allSelectedSkills,
          'selectedRACE': allSelectedRACE,
          'evaluaciones': evaluacionesLocales,
        });
      }

      _initializeControllers();
    });
  }

  void _initializeActividades() {
    _actividades = List.generate(_numeroActividades, (index) {
      return {'titulo': '', 'modalidad': 'Individual', 'descripcion': '', 'selectedSkills': <String>{}, 'selectedRACE': <String>{}, 'evaluaciones': <Map<String, dynamic>>[]};
    });
    _initializeControllers();
  }

  void _initializeControllers() {
    // Limpieza previa (por seguridad, aunque se gestiona en dispose)
    for (var c in _tituloControllers) c.dispose();
    for (var c in _descripcionControllers) c.dispose();

    // Crear nuevos
    _tituloControllers = List.generate(_numeroActividades, (i) => TextEditingController(text: (_actividades[i]['titulo'] ?? '').toString()));
    _descripcionControllers = List.generate(_numeroActividades, (i) => TextEditingController(text: (_actividades[i]['descripcion'] ?? '').toString()));

    // Listas anidadas para evaluaciones
    _evaluacionTituloControllers = List.generate(_numeroActividades, (actIndex) {
      final evals = (_actividades[actIndex]['evaluaciones'] as List<Map<String, dynamic>>);
      return List.generate(evals.length, (evalIndex) => TextEditingController(text: (evals[evalIndex]['titulo'] ?? '').toString()));
    });
    _evaluacionDescripcionControllers = List.generate(_numeroActividades, (actIndex) {
      final evals = (_actividades[actIndex]['evaluaciones'] as List<Map<String, dynamic>>);
      return List.generate(evals.length, (evalIndex) => TextEditingController(text: (evals[evalIndex]['descripcion'] ?? '').toString()));
    });
  }

  void _initializeEvaluacionControllers() {
    // Refresco específico para evaluaciones (útil tras cargar de GPT)
    for (var list in _evaluacionTituloControllers) for (var c in list) c.dispose();
    for (var list in _evaluacionDescripcionControllers) for (var c in list) c.dispose();

    _evaluacionTituloControllers = List.generate(_actividades.length, (actIndex) {
      final evals = (_actividades[actIndex]['evaluaciones'] as List<Map<String, dynamic>>);
      return List.generate(evals.length, (evalIndex) => TextEditingController(text: (evals[evalIndex]['titulo'] ?? '').toString()));
    });
    _evaluacionDescripcionControllers = List.generate(_actividades.length, (actIndex) {
      final evals = (_actividades[actIndex]['evaluaciones'] as List<Map<String, dynamic>>);
      return List.generate(evals.length, (evalIndex) => TextEditingController(text: (evals[evalIndex]['descripcion'] ?? '').toString()));
    });
  }

  void _ensureEvalControllerListsLength(int actividadIndex) {
    while (_evaluacionTituloControllers.length <= actividadIndex) {
      _evaluacionTituloControllers.add(<TextEditingController>[]);
    }
    while (_evaluacionDescripcionControllers.length <= actividadIndex) {
      _evaluacionDescripcionControllers.add(<TextEditingController>[]);
    }
  }

  void _updateNumeroActividades(int numero) {
    setState(() {
      _numeroActividades = numero;
      _initializeActividades();
    });
  }

  // =========================
  // Normalizadores
  // =========================

  String _normalizeTipoContenido(String raw) {
    final v = raw.trim().toLowerCase();
    if (v == 'skill' || v == 'skills') return 'Skills';
    return 'RA/CE';
  }

  String _normalizeTipoEvaluacion(String raw) {
    final v = raw.trim().toLowerCase();
    if (v.contains('valor')) return 'Lista de valoración';
    return 'Lista de control';
  }

  String _normalizeTipoEvaluador(String raw, String modalidad) {
    final v = raw.trim().toLowerCase();
    if (v.startsWith('co') || v.contains('coevalu')) {
      return modalidad == 'Grupal' ? 'Coevaluación' : 'Profesor';
    }
    if (v.startsWith('alum')) return 'Alumno';
    return 'Profesor';
  }

  List<String> _normalizeElementIds(dynamic rawList, String tipoContenido) {
    if (rawList is! List) return <String>[];
    final Set<String> out = <String>{};

    final skillIndex = {for (final s in _getSelectedSkillsElements()) (s['id']?.toString() ?? ''): true};
    final ceIndex = {for (final c in _getSelectedRACEElements()) (c['id']?.toString() ?? ''): true};

    for (final e in rawList) {
      final id = e?.toString().trim() ?? '';
      if (id.isEmpty) continue;
      final ok = (tipoContenido == 'Skills') ? skillIndex.containsKey(id) : ceIndex.containsKey(id);
      if (ok) out.add(id);
    }
    return out.toList();
  }

  // =========================
  // Build UI
  // =========================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Verificación de seguridad
    if (_manager.moduleData == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Actividades')),
        body: const Center(child: Text('Error: Datos del módulo no disponibles.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Actividades Sesión ${widget.sessionIndex + 1}'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ElevatedButton(
              onPressed: _cargandoActividades ? null : _guardarInstrumentos,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(_tieneActividadesExistentes ? 'Actualizar' : 'Guardar', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: isDark ? [const Color(0xFF1C1C1E), const Color(0xFF2C2C2E)] : [const Color(0xFFF2F2F7), const Color(0xFFFFFFFF)]),
        ),
        child: _cargandoActividades
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Cargando actividades...', style: TextStyle(fontSize: 16)),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.spacingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeaderSection(theme),
                    const SizedBox(height: AppTheme.spacingXL),
                    _buildCurriculumButtonsSection(theme),
                    const SizedBox(height: AppTheme.spacingXL),
                    _buildEvaluationInstrumentsSection(theme),
                  ],
                ),
              ),
      ),
    );
  }

  // =========================
  // Header
  // =========================

  Widget _buildHeaderSection(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: theme.shadowColor.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(color: AppTheme.accentColor, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.assessment, color: Colors.white, size: 30),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Actividades de la sesión',
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: AppTheme.accentColor),
                    ),
                    const SizedBox(height: AppTheme.spacingXS),
                    Text('Sesión ${widget.sessionIndex + 1}', style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),

          // Botonera de descripciones
          Row(
            children: [
              _buildInfoButton(theme, 'Descripción General SdA', widget.generalDescription, AppTheme.primaryColor),
              const SizedBox(width: AppTheme.spacingL),
              _buildInfoButton(theme, 'Descripción de la Sesión', widget.sessionDescription, AppTheme.secondaryColor),
              const SizedBox(width: AppTheme.spacingL),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Crear actividades:', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: AppTheme.spacingS),
                    ElevatedButton.icon(
                      onPressed: _crearActividadesConChatGPT,
                      icon: const Icon(Icons.auto_awesome, size: 18),
                      label: const Text('Crear actividades'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.spacingL),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nº Actividades', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: AppTheme.spacingS),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: theme.brightness == Brightness.dark ? Colors.grey[800] : Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _numeroActividades,
                          isExpanded: true,
                          items: List.generate(10, (i) => i + 1).map((n) => DropdownMenuItem(value: n, child: Text('$n'))).toList(),
                          onChanged: (value) {
                            if (value != null) _updateNumeroActividades(value);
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

  Widget _buildInfoButton(ThemeData theme, String title, String content, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: AppTheme.spacingS),
          ElevatedButton.icon(
            onPressed: () => _showDescriptionDialog(title, content),
            icon: const Icon(Icons.description, size: 18),
            label: const Text('Ver detalle'),
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // Botonera curriculum (solo lectura, contexto sesión)
  // =========================

  Widget _buildCurriculumButtonsSection(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: theme.shadowColor.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Elementos Curriculares de la Sesión',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
          ),
          const SizedBox(height: AppTheme.spacingM),
          _buildCurriculumButtons(theme),
        ],
      ),
    );
  }

  Widget _buildCurriculumButtons(ThemeData theme) {
    final buttons = [
      {'icon': Icons.school_outlined, 'label': 'Orientaciones', 'category': 'orientaciones'},
      {'icon': Icons.trending_up, 'label': 'Prospectiva', 'category': 'prospectiva'},
      {'icon': Icons.assignment, 'label': 'RA/CE', 'category': 'ra_ce'},
      {'icon': Icons.library_books, 'label': 'Contenidos', 'category': 'contenidos'},
      {'icon': Icons.flag, 'label': 'ObG', 'category': 'objetivos'},
      {'icon': Icons.psychology, 'label': 'CPPs', 'category': 'competencias'},
      {'icon': Icons.lightbulb, 'label': 'Metodologías', 'category': 'metodologias'},
      {'icon': Icons.emoji_emotions, 'label': 'Skills', 'category': 'softskills'},
      {'icon': Icons.public, 'label': 'ODs', 'category': 'ods'},
      {'icon': Icons.rocket_launch, 'label': 'XXI', 'category': 'retos'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5, childAspectRatio: 1.6, crossAxisSpacing: AppTheme.spacingM, mainAxisSpacing: AppTheme.spacingS),
      itemCount: buttons.length,
      itemBuilder: (context, index) {
        final button = buttons[index];
        final category = button['category'] as String;
        final selectedCount = _getSelectedCountForCategory(category);
        final hasSelections = selectedCount > 0;

        return _buildMenuButton(context, button['icon'] as IconData, button['label'] as String, category, hasSelections ? AppTheme.successColor : Colors.grey, selectedCount);
      },
    );
  }

  Widget _buildMenuButton(BuildContext context, IconData icon, String label, String category, Color accentColor, int selectedCount) {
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
              border: Border.all(color: accentColor, width: 2),
              boxShadow: [BoxShadow(color: accentColor.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 24, color: accentColor),
                const SizedBox(height: AppTheme.spacingXS),
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(color: accentColor, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                if (selectedCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: AppTheme.successColor, borderRadius: BorderRadius.circular(12)),
                    child: Text(
                      '$selectedCount',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCategoryDialog(String category, String title) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(width: MediaQuery.of(context).size.width * 0.9, height: MediaQuery.of(context).size.height * 0.8, constraints: const BoxConstraints(maxWidth: 1000, maxHeight: 700), child: _buildCategoryContent(category, title)),
      ),
    );
  }

  Widget _buildCategoryContent(String category, String title) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(AppTheme.radiusM), topRight: Radius.circular(AppTheme.radiusM)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                ),
              ),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
        ),
        Expanded(
          child: Padding(padding: const EdgeInsets.all(AppTheme.spacingM), child: _buildCategoryItems(category)),
        ),
      ],
    );
  }

  Widget _buildCategoryItems(String category) {
    // Usamos builders específicos que cruzan la info del Manager con la selección de la sesión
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
        return const Center(child: Text('Contenido no disponible'));
    }
  }

  // =========================
  // Lecturas de datos (Manager + Session Scope)
  // =========================

  // Helper genérico para checkboxes de solo lectura
  Widget _readOnlyCheckbox(String title, bool isSelected, {String? subtitle}) {
    return CheckboxListTile(
      title: Text(title, style: TextStyle(color: isSelected ? AppTheme.accentColor : null)),
      subtitle: subtitle != null ? Text(subtitle, style: TextStyle(color: isSelected ? AppTheme.accentColor : null)) : null,
      value: isSelected,
      onChanged: null, // Solo lectura
    );
  }

  Widget _buildReadOnlyOrientacionesItems() {
    final txt = _manager.moduleData!['orientaciones_pedagogicas'] as String?;
    if (txt == null || txt.isEmpty) return const Center(child: Text('Sin datos'));
    final isSelected = widget.sessionSelections['orientaciones']?['orientaciones'] ?? false;
    return SingleChildScrollView(child: _readOnlyCheckbox(txt, isSelected));
  }

  Widget _buildReadOnlyProspectivaItems() {
    final txt = _manager.moduleData!['informacion_ciclo']?['cf_prospectiva_descripcion'] as String?;
    if (txt == null || txt.isEmpty) return const Center(child: Text('Sin datos'));
    final isSelected = widget.sessionSelections['prospectiva']?['prospectiva'] ?? false;
    return SingleChildScrollView(child: _readOnlyCheckbox(txt, isSelected));
  }

  Widget _buildReadOnlyRACEItems() {
    final list = _manager.moduleData!['grupo_ra_con_sus_ce'] as List? ?? [];
    if (list.isEmpty) return const Center(child: Text('Sin RA/CE'));
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) {
        final item = list[i];
        final raId = item['id_ra'].toString();
        final isRaSelected = widget.sessionSelections['ra']?[raId] ?? false;
        return ExpansionTile(
          title: _readOnlyCheckbox(item['ra_descripcion'], isRaSelected),
          children: (item['criterios_evaluacion'] as List).map<Widget>((ce) {
            final ceId = ce['id_ce'].toString();
            final isCeSelected = widget.sessionSelections['ce']?[ceId] ?? false;
            return Padding(padding: const EdgeInsets.only(left: 32), child: _readOnlyCheckbox(ce['ce_descripcion'], isCeSelected));
          }).toList(),
        );
      },
    );
  }

  Widget _buildReadOnlyContenidosItems() {
    final list = _manager.moduleData!['bloques_contenidos'] as List? ?? [];
    if (list.isEmpty) return const Center(child: Text('Sin contenidos'));
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) {
        final b = list[i];
        final bId = b['id_bloque'].toString();
        final isBSelected = widget.sessionSelections['bloques']?[bId] ?? false;
        return ExpansionTile(
          title: _readOnlyCheckbox(b['contenido_titulo'], isBSelected),
          children: (b['elementos_bloque'] as List).map<Widget>((e) {
            final eId = e['id_elemento'].toString();
            final isESelected = widget.sessionSelections['elementos']?[eId] ?? false;
            // Se considera seleccionado si está explícito O si su bloque padre está seleccionado
            final isActive = isESelected || isBSelected;
            return Padding(padding: const EdgeInsets.only(left: 32), child: _readOnlyCheckbox(e['elemento_contenidos_descripcion'], isActive));
          }).toList(),
        );
      },
    );
  }

  Widget _buildReadOnlyMetodologiasItems() {
    final list = _manager.moduleData!['metodologias'] as List? ?? [];
    if (list.isEmpty) return const Center(child: Text('Sin metodologías'));
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) {
        final m = list[i];
        final mId = m['id_metodologia'].toString();
        return _readOnlyCheckbox(m['metodologia_titulo'], widget.sessionSelections['metodologias']?[mId] ?? false, subtitle: m['metodologia_descripcion']);
      },
    );
  }

  Widget _buildReadOnlyObjetivosItems() {
    final list = _manager.moduleData!['objetivos_generales_del_ciclo'] as List? ?? [];
    if (list.isEmpty) return const Center(child: Text('Sin objetivos'));
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) {
        final o = list[i];
        final oId = o['id_objetivo_general'].toString();
        return _readOnlyCheckbox(o['og_descripcion'], widget.sessionSelections['objetivos']?[oId] ?? false);
      },
    );
  }

  Widget _buildReadOnlyCompetenciasItems() {
    final list = _manager.moduleData!['competencias_profesionales_personales_sociales_del_ciclo'] as List? ?? [];
    if (list.isEmpty) return const Center(child: Text('Sin competencias'));
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) {
        final c = list[i];
        final cId = c['id_competencia'].toString();
        return _readOnlyCheckbox('${c['ccps_letra']}) ${c['ccps_descripcion']}', widget.sessionSelections['competencias']?[cId] ?? false);
      },
    );
  }

  Widget _buildReadOnlySoftskillsItems() {
    final list = _manager.moduleData!['softskills'] as List? ?? [];
    if (list.isEmpty) return const Center(child: Text('Sin softskills'));
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) {
        final cat = list[i];
        return ExpansionTile(
          title: Text(cat['sk_cat_nombre']),
          subtitle: Text(cat['sk_cat_descripcion']),
          children: (cat['softskills_items'] as List).map<Widget>((item) {
            final sId = item['id_softskills_items'].toString();
            return _readOnlyCheckbox(item['sk_item_titulo'], widget.sessionSelections['softskills']?[sId] ?? false, subtitle: item['sk_item_descripcion']);
          }).toList(),
        );
      },
    );
  }

  Widget _buildReadOnlyODSItems() {
    final list = _manager.moduleData!['ods'] as List? ?? [];
    if (list.isEmpty) return const Center(child: Text('Sin ODS'));
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) {
        final o = list[i];
        final oId = o['id_ods'].toString();
        final isOSelected = widget.sessionSelections['ods']?[oId] ?? false;
        return ExpansionTile(
          title: _readOnlyCheckbox('${o['ods_codigo']}. ${o['ods_titulo']}', isOSelected),
          children: (o['metas'] as List).map<Widget>((m) {
            final mId = m['id_meta'].toString();
            return Padding(
              padding: const EdgeInsets.only(left: 32),
              child: _readOnlyCheckbox('Meta ${m['meta_codigo']}', widget.sessionSelections['metas']?[mId] ?? false, subtitle: m['meta_descripcion']),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildReadOnlyRetosItems() {
    final list = _manager.moduleData!['retos_siglo_xxi'] as List? ?? [];
    if (list.isEmpty) return const Center(child: Text('Sin retos'));
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) {
        final r = list[i];
        final rId = r['id_reto'].toString();
        return _readOnlyCheckbox(r['reto_titulo'], widget.sessionSelections['retos']?[rId] ?? false, subtitle: r['reto_descripcion']);
      },
    );
  }

  int _getSelectedCountForCategory(String category) {
    // Mapeo simple de categoría -> clave del mapa sessionSelections
    String key = category;
    if (category == 'ra_ce') return (widget.sessionSelections['ra']?.length ?? 0) + (widget.sessionSelections['ce']?.length ?? 0); // Simplificado: cuenta totales, idealmente contar true

    // Conteo real de 'true' values
    int count = 0;
    if (category == 'ra_ce') {
      count += widget.sessionSelections['ra']?.values.where((v) => v).length ?? 0;
      count += widget.sessionSelections['ce']?.values.where((v) => v).length ?? 0;
      return count;
    }
    if (category == 'contenidos') {
      count += widget.sessionSelections['bloques']?.values.where((v) => v).length ?? 0;
      count += widget.sessionSelections['elementos']?.values.where((v) => v).length ?? 0;
      return count;
    }
    if (category == 'ods') {
      count += widget.sessionSelections['ods']?.values.where((v) => v).length ?? 0;
      count += widget.sessionSelections['metas']?.values.where((v) => v).length ?? 0;
      return count;
    }

    // Categorías directas
    if (category == 'softskills') key = 'softskills'; // Mapeo por si acaso

    return widget.sessionSelections[key]?.values.where((v) => v).length ?? 0;
  }

  // =========================
  // Sección Actividades + Evaluación
  // =========================

  Widget _buildEvaluationInstrumentsSection(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: theme.shadowColor.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Actividades',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
          ),
          const SizedBox(height: AppTheme.spacingM),
          ...List.generate(_numeroActividades, (i) => _buildActividadCard(theme, i)),
        ],
      ),
    );
  }

  Widget _buildActividadCard(ThemeData theme, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Actividad ${index + 1}${_actividades[index]['id_actividad'] != null ? ' (ID: ${_actividades[index]['id_actividad']})' : ''}',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
            ),
            const SizedBox(height: AppTheme.spacingM),
            // Título
            TextFormField(
              controller: _tituloControllers[index],
              decoration: InputDecoration(
                labelText: 'Título de la actividad',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              onChanged: (v) => setState(() => _actividades[index]['titulo'] = v),
            ),
            const SizedBox(height: AppTheme.spacingL),
            // Modalidad
            Text('Modalidad:', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            _buildModalidadSelector(theme, index),
            const SizedBox(height: AppTheme.spacingL),
            // Descripción
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Descripción:', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                Row(
                  children: [
                    IconButton(onPressed: () => _copiarTexto(_actividades[index]['descripcion'] ?? ''), icon: const Icon(Icons.copy, size: 18)),
                    IconButton(onPressed: () => _mostrarDescripcionFullScreen(index), icon: const Icon(Icons.fullscreen, size: 18)),
                  ],
                ),
              ],
            ),
            SizedBox(
              height: 120,
              child: TextFormField(
                controller: _descripcionControllers[index],
                decoration: InputDecoration(
                  hintText: 'Describe la actividad...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                maxLines: null,
                expands: true,
                onChanged: (v) => setState(() => _actividades[index]['descripcion'] = v),
              ),
            ),
            const SizedBox(height: AppTheme.spacingL),
            // Evaluaciones
            _buildEvaluacionSection(theme, index),
          ],
        ),
      ),
    );
  }

  Widget _buildEvaluacionSection(ThemeData theme, int index) {
    final evaluaciones = (_actividades[index]['evaluaciones'] as List<Map<String, dynamic>>);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Evaluación:',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
            ),
            ElevatedButton.icon(
              onPressed: () => _agregarMetodoEvaluacion(index),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Añadir'),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spacingM),
        ...evaluaciones.asMap().entries.map((e) => _buildMetodoEvaluacionCard(theme, index, e.key, e.value)),
      ],
    );
  }

  void _agregarMetodoEvaluacion(int actividadIndex) {
    setState(() {
      final evaluaciones = (_actividades[actividadIndex]['evaluaciones'] as List<Map<String, dynamic>>);
      evaluaciones.add({'titulo': '', 'descripcion': '', 'tipoEvaluacion': 'Lista de control', 'tipoContenido': 'RA/CE', 'tipoEvaluador': 'Profesor', 'elementosSeleccionados': <String>[]});
      _ensureEvalControllerListsLength(actividadIndex);
      _evaluacionTituloControllers[actividadIndex].add(TextEditingController());
      _evaluacionDescripcionControllers[actividadIndex].add(TextEditingController());
    });
  }

  void _eliminarMetodoEvaluacion(int actividadIndex, int evalIndex) {
    setState(() {
      (_actividades[actividadIndex]['evaluaciones'] as List).removeAt(evalIndex);
      if (_evaluacionTituloControllers.length > actividadIndex) _evaluacionTituloControllers[actividadIndex].removeAt(evalIndex);
      if (_evaluacionDescripcionControllers.length > actividadIndex) _evaluacionDescripcionControllers[actividadIndex].removeAt(evalIndex);
    });
  }

  Widget _buildMetodoEvaluacionCard(ThemeData theme, int actIdx, int evalIdx, Map<String, dynamic> evaluacion) {
    return Card(
      color: Colors.grey.shade50,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Evaluación ${evalIdx + 1}',
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.secondaryColor),
                ),
                IconButton(
                  onPressed: () => _eliminarMetodoEvaluacion(actIdx, evalIdx),
                  icon: const Icon(Icons.delete, color: AppTheme.errorColor),
                ),
              ],
            ),
            TextField(
              controller: _evaluacionTituloControllers[actIdx][evalIdx],
              decoration: const InputDecoration(labelText: 'Título', border: OutlineInputBorder()),
              onChanged: (v) => _actividades[actIdx]['evaluaciones'][evalIdx]['titulo'] = v,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _buildEvalToggle(actIdx, evalIdx, 'tipoEvaluacion', ['Lista de control', 'Lista de valoración'])),
                const SizedBox(width: 8),
                Expanded(child: _buildEvalToggle(actIdx, evalIdx, 'tipoContenido', ['RA/CE', 'Skills'])),
                const SizedBox(width: 8),
                Expanded(child: _buildEvalToggle(actIdx, evalIdx, 'tipoEvaluador', ['Profesor', 'Alumno', 'Coevaluación'])),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _evaluacionDescripcionControllers[actIdx][evalIdx],
              decoration: const InputDecoration(labelText: 'Descripción', border: OutlineInputBorder()),
              maxLines: 2,
              onChanged: (v) => _actividades[actIdx]['evaluaciones'][evalIdx]['descripcion'] = v,
            ),
            const SizedBox(height: 8),
            _buildElementoSelector(theme, actIdx, evalIdx, evaluacion),
          ],
        ),
      ),
    );
  }

  Widget _buildEvalToggle(int actIdx, int evalIdx, String key, List<String> opts) {
    final val = (_actividades[actIdx]['evaluaciones'][evalIdx][key] ?? opts.first).toString();
    final labelMap = {'tipoEvaluacion': 'Tipo de Evaluación', 'tipoContenido': 'Contenido a Evaluar', 'tipoEvaluador': 'Evaluador'};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelMap[key] ?? key,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
        ),
        const SizedBox(height: 6),
        Row(
          children: opts
              .map(
                (o) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: InkWell(
                      onTap: () => setState(() {
                        if (key == 'tipoContenido') _actividades[actIdx]['evaluaciones'][evalIdx]['elementosSeleccionados'] = <String>[];
                        _actividades[actIdx]['evaluaciones'][evalIdx][key] = o;
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                        constraints: const BoxConstraints(minHeight: 36),
                        decoration: BoxDecoration(
                          color: val == o ? AppTheme.primaryColor : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: val == o ? AppTheme.primaryColor : Colors.grey.shade400, width: val == o ? 2 : 1),
                        ),
                        child: Center(
                          child: Text(
                            o,
                            style: TextStyle(fontSize: 10, fontWeight: val == o ? FontWeight.bold : FontWeight.w500, color: val == o ? Colors.white : Colors.grey.shade700),
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildElementoSelector(ThemeData theme, int actIdx, int evalIdx, Map<String, dynamic> eval) {
    final tipo = (eval['tipoContenido'] ?? 'RA/CE').toString();
    final selected = List<String>.from(eval['elementosSeleccionados'] as List? ?? []);

    // Obtenemos los elementos (ahora traen el dato 'group' gracias a los pasos 1 y 2)
    //final elems = tipo == 'Skills' ? _getSelectedSkillsElements() : _getSelectedRACEElements();
    final Set<String> idsSesion = (tipo == 'Skills') ? (_getSelectedSkillsElements().map((e) => e['id'].toString()).toSet()) : (_getSelectedRACEElements().map((e) => e['id'].toString()).toSet());

    final Set<String> idsEvaluacion = selected.map((e) => e.toString()).toSet();

    // Unión: sesión + evaluación
    final Set<String> idsUnion = {...idsSesion, ...idsEvaluacion};

    final elems = (tipo == 'Skills') ? _getSkillsElementsByIdWithGroup(idsUnion) : _getRACEElementsByIdWithGroup(idsUnion);
    //final elems = (tipo == 'Skills') ? _getAllSkillsElementsWithGroup() : _getAllRACEElementsWithGroup();

    //--------

    if (elems.isEmpty)
      return Text(
        'No hay $tipo seleccionados en la sesión.',
        style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
      );

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Usamos un bucle for para poder comparar con el elemento anterior
          for (int i = 0; i < elems.length; i++) ...[
            // === LÓGICA DE SEPARADORES ===
            // Si es el primer elemento O si el grupo es diferente al anterior...
            if (i == 0 || elems[i]['group'] != elems[i - 1]['group'])
              Container(
                width: double.infinity,
                color: Colors.grey.shade200, // Color de fondo de la cabecera
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Text(
                  elems[i]['group'] ?? '', // Texto del RA o Categoría
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor, fontSize: 13),
                ),
              ),

            // ==============================
            CheckboxListTile(
              title: Text(elems[i]['text'], style: const TextStyle(fontSize: 12)),
              subtitle: elems[i]['descripcion'] != null ? Text(elems[i]['descripcion'], style: const TextStyle(fontSize: 10, color: Colors.grey)) : null,
              value: selected.contains(elems[i]['id'].toString()),
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: const EdgeInsets.only(left: 8, right: 8, top: 0, bottom: 0),
              onChanged: (v) {
                setState(() {
                  final id = elems[i]['id'].toString();
                  if (v == true) {
                    if (!selected.contains(id)) selected.add(id);
                  } else {
                    selected.remove(id);
                  }
                  _actividades[actIdx]['evaluaciones'][evalIdx]['elementosSeleccionados'] = selected;
                });
              },
            ),

            // Línea separadora sutil entre ítems del MISMO grupo (opcional)
            if (i < elems.length - 1 && elems[i]['group'] == elems[i + 1]['group']) const Divider(height: 1, indent: 40, endIndent: 10),
          ],
        ],
      ),
    );
  }


  List<Map<String, dynamic>> _getAllRACEElementsWithGroup() {
  final res = <Map<String, dynamic>>[];
  final list = _manager.moduleData!['grupo_ra_con_sus_ce'] as List? ?? [];
  for (final ra in list) {
    final raTitle = (ra['ra_descripcion'] ?? 'Resultado de Aprendizaje').toString();
    final criteria = ra['criterios_evaluacion'] as List? ?? [];
    for (final ce in criteria) {
      res.add({
        'id': ce['id_ce'].toString(),
        'text': ce['ce_descripcion'] ?? '',
        'type': 'CE',
        'group': raTitle,
      });
    }
  }
  return res;
}

List<Map<String, dynamic>> _getAllSkillsElementsWithGroup() {
  final res = <Map<String, dynamic>>[];
  final list = _manager.moduleData!['softskills'] as List? ?? [];
  for (final cat in list) {
    final catName = (cat['sk_cat_nombre'] ?? 'Soft Skills').toString();
    final items = cat['softskills_items'] as List? ?? [];
    for (final item in items) {
      res.add({
        'id': item['id_softskills_items'].toString(),
        'text': item['sk_item_titulo'] ?? '',
        'type': 'Skill',
        'descripcion': item['sk_item_descripcion'],
        'group': catName,
      });
    }
  }
  return res;
}


  // =========================
  // Data helpers (Extraer datos del Manager cruzados con session selections)
  // =========================

  /// Obtener elementos por IDs específicos (para elementos ya seleccionados por GPT)
  List<Map<String, dynamic>> _getElementsById(List<String> ids, String tipo) {
    List<Map<String, dynamic>> res = [];

    if (tipo == 'Skills') {
      final list = _manager.moduleData!['softskills'] as List? ?? [];
      for (var cat in list) {
        final items = cat['softskills_items'] as List? ?? [];
        for (var item in items) {
          final id = item['id_softskills_items'].toString();
          if (ids.contains(id)) {
            res.add({'id': id, 'text': item['sk_item_titulo'], 'type': 'Skill', 'descripcion': item['sk_item_descripcion']});
          }
        }
      }
    } else {
      // RA/CE
      final list = _manager.moduleData!['grupo_ra_con_sus_ce'] as List? ?? [];
      for (var ra in list) {
        final criteria = ra['criterios_evaluacion'] as List? ?? [];
        for (var ce in criteria) {
          final id = ce['id_ce'].toString();
          if (ids.contains(id)) {
            res.add({'id': id, 'text': ce['ce_descripcion'], 'type': 'CE'});
          }
        }
      }
    }

    return res;
  }

  List<Map<String, dynamic>> _getSelectedRACEElements() {
    List<Map<String, dynamic>> res = [];
    Set<String> addedIds = <String>{};
    final list = _manager.moduleData!['grupo_ra_con_sus_ce'] as List? ?? [];

    for (var ra in list) {
      // --- CAMBIO: Capturamos el título del RA ---
      String tituloRA = ra['ra_descripcion'] ?? 'Resultado de Aprendizaje';
      // ------------------------------------------

      final criteria = ra['criterios_evaluacion'] as List? ?? [];
      for (var ce in criteria) {
        final id = ce['id_ce'].toString();
        // Solo añadimos si está seleccionado en la sesión
        if (widget.sessionSelections['ce']?[id] == true && !addedIds.contains(id)) {
          res.add({
            'id': id,
            'text': ce['ce_descripcion'],
            'type': 'CE',
            'group': tituloRA, // Guardamos a qué grupo pertenece
          });
          addedIds.add(id);
        }
      }
    }
    return res;
  }

  List<Map<String, dynamic>> _getSelectedSkillsElements() {
    List<Map<String, dynamic>> res = [];
    Set<String> addedIds = <String>{};
    final list = _manager.moduleData!['softskills'] as List? ?? [];
    for (var cat in list) {
      // --- CAMBIO: Capturamos la categoría ---
      String categoria = cat['sk_cat_nombre'] ?? 'Soft Skills';
      // --------------------------------------

      final items = cat['softskills_items'] as List? ?? [];
      for (var item in items) {
        final id = item['id_softskills_items'].toString();
        if (widget.sessionSelections['softskills']?[id] == true && !addedIds.contains(id)) {
          res.add({
            'id': id,
            'text': item['sk_item_titulo'],
            'type': 'Skill',
            'descripcion': item['sk_item_descripcion'],
            'group': categoria, // Guardamos el grupo
          });
          addedIds.add(id);
        }
      }
    }
    return res;
  }

  List<Map<String, dynamic>> _getSelectedContenidosElements() {
    List<Map<String, dynamic>> res = [];
    final list = _manager.moduleData!['bloques_contenidos'] as List? ?? [];
    for (var bloque in list) {
      final elementos = bloque['elementos_bloque'] as List? ?? [];
      for (var elemento in elementos) {
        final id = elemento['id_elemento'].toString();
        if (widget.sessionSelections['elementos']?[id] == true) {
          res.add({'id': id, 'text': elemento['elemento_contenidos_descripcion'], 'type': 'Contenido'});
        }
      }
    }
    return res;
  }

  List<Map<String, dynamic>> _getSelectedObjetivosElements() {
    List<Map<String, dynamic>> res = [];
    final list = _manager.moduleData!['objetivos_generales_del_ciclo'] as List? ?? [];
    for (var objetivo in list) {
      final id = objetivo['id_objetivo_general'].toString();
      if (widget.sessionSelections['objetivos']?[id] == true) {
        res.add({'id': id, 'text': objetivo['og_descripcion'], 'type': 'Objetivo General'});
      }
    }
    return res;
  }

  List<Map<String, dynamic>> _getSelectedCompetenciasElements() {
    List<Map<String, dynamic>> res = [];
    final list = _manager.moduleData!['competencias_profesionales_personales_sociales_del_ciclo'] as List? ?? [];
    for (var competencia in list) {
      final id = competencia['id_competencia'].toString();
      if (widget.sessionSelections['competencias']?[id] == true) {
        res.add({'id': id, 'text': '${competencia['ccps_letra']}) ${competencia['ccps_descripcion']}', 'type': 'Competencia CPP'});
      }
    }
    return res;
  }

  List<Map<String, dynamic>> _getSelectedMetodologiasElements() {
    List<Map<String, dynamic>> res = [];
    final list = _manager.moduleData!['metodologias'] as List? ?? [];
    for (var metodologia in list) {
      final id = metodologia['id_metodologia'].toString();
      if (widget.sessionSelections['metodologias']?[id] == true) {
        res.add({'id': id, 'text': metodologia['metodologia_titulo'], 'type': 'Metodología', 'descripcion': metodologia['metodologia_descripcion']});
      }
    }
    return res;
  }

  // Métodos para obtener IDs (similares a los de arriba pero devolviendo solo int List)
  List<int> _getIds(String key) {
    final map = widget.sessionSelections[key];
    if (map == null) return [];
    return map.entries.where((e) => e.value).map((e) => int.tryParse(e.key)!).toList();
  }

  List<int> _getContenidosIds() {
    // Solo elementos, no bloques
    return _getIds('elementos');
  }

  List<int> _getOdsIds() {
    // Solo metas, que son lo vinculable generalmente, o ODS si se requiere
    return _getIds('metas'); // Asumiendo metas
  }

  List<int> _getRaCeIds() => _getIds('ce'); // Vinculamos CE generalmente

  // =========================
  // Guardado
  // =========================

  Future<void> _guardarInstrumentos() async {
    // 1. Capturamos el resultado del diálogo en la variable 'confirmar'
    final bool? confirmar = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmar selección'),
          content: const Text('Por favor, asegúrate de que tienes seleccionado algún elemento en todas las actividades.'),
          actions: [
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                // Devolvemos FALSE al cerrar
                Navigator.of(context).pop(false);
              },
            ),
            ElevatedButton(
              child: const Text('Continuar'),
              onPressed: () {
                // Devolvemos TRUE al cerrar
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );

    // 2. Si confirmar es false (cancelar) o null (pulsar fuera), cortamos la ejecución aquí.
    if (confirmar != true) {
      return;
    }

    _mostrarCargando();
    try {
      final actJson = _actividades.asMap().entries.map((e) {
        final idx = e.key;
        final a = e.value;
        final evals = (a['evaluaciones'] as List).map((ev) {
          final tCont = _normalizeTipoContenido(ev['tipoContenido']);
          final tEval = _normalizeTipoEvaluacion(ev['tipoEvaluacion']);
          final tEvalr = _normalizeTipoEvaluador(ev['tipoEvaluador'], a['modalidad']);
          final sel = List<String>.from(ev['elementosSeleccionados'] ?? []);

          final idsInt = sel.map((s) => int.tryParse(s)).whereType<int>().toList();

          return {
            'id_evaluacion': ev['id_evaluacion'],
            'evaluacion_titulo': ev['titulo'],
            'evaluacion_descripcion': ev['descripcion'],
            'evaluacion_tipo': tEval == 'Lista de valoración' ? 'lista_valoracion' : 'lista_control',
            'evaluacion_vinculo': tCont == 'Skills' ? 'skills' : 'ce',
            'evaluacion_evaluador': tEvalr.toLowerCase(),
            'evaluacion_ce_seleccionados': tCont != 'Skills' ? idsInt : [],
            'evaluacion_skills_seleccionados': tCont == 'Skills' ? idsInt : [],
          };
        }).toList();

        return {
          'id_actividad': a['id_actividad'], // Incluir ID si existe (para actualizar)
          'id_sesion': widget.sessionId,
          'actividad_titulo': a['titulo'],
          'actividad_descripcion': a['descripcion'],
          'actividad_orden': idx + 1,
          'relacion_ce': _getRaCeIds(),
          'relacion_contenidos': _getContenidosIds(),
          'relacion_cpps': _getIds('competencias'),
          'relacion_metodologias': _getIds('metodologias'),
          'relacion_skills': _getIds('softskills'),
          'relacion_ods': _getOdsIds(),
          'relacion_xxi': _getIds('retos'),
          'relacion_objetivos': _getIds('objetivos'),
          'evaluaciones': evals,
        };
      }).toList();

      final req = ApiRequest(endpoint: ApiEndpoints.activitiesSync, data: {'actividades': actJson});
      final res = await _apiService.post<Map<String, dynamic>>(req);

      _ocultarCargando();
      if (res.isSuccess) {
        _actualizarActividadesConRespuestaServidor(res.data);
        final mensaje = _tieneActividadesExistentes ? 'Actividades actualizadas correctamente' : 'Actividades guardadas correctamente';
        _mostrarExito(mensaje);

        // Si no tenía actividades antes, ahora sí las tiene
        if (!_tieneActividadesExistentes) {
          setState(() {
            _tieneActividadesExistentes = true;
          });
        }
      } else {
        final mensaje = _tieneActividadesExistentes ? 'Error al actualizar actividades' : 'Error al guardar actividades';
        _mostrarError(res.message ?? mensaje);
      }
    } catch (e) {
      _ocultarCargando();
      _mostrarError('Excepción: $e');
    }
  }

  void _actualizarActividadesConRespuestaServidor(Map<String, dynamic>? data) {
    if (data == null || data['actividades'] == null) return;
    final lista = data['actividades'] as List;
    for (int i = 0; i < lista.length && i < _actividades.length; i++) {
      final s = lista[i];
      _actividades[i]['id_actividad'] = s['id_actividad'];
      final evs = s['evaluaciones'] as List?;
      final evl = _actividades[i]['evaluaciones'] as List;
      if (evs != null) {
        for (int j = 0; j < evs.length && j < evl.length; j++) {
          evl[j]['id_evaluacion'] = evs[j]['id_evaluacion'];
        }
      }
    }
    setState(() {});
  }

  List<Map<String, dynamic>> _getRACEElementsByIdWithGroup(Set<String> ids) {
    final res = <Map<String, dynamic>>[];
    final list = _manager.moduleData!['grupo_ra_con_sus_ce'] as List? ?? [];

    for (final ra in list) {
      final raTitle = (ra['ra_descripcion'] ?? 'Resultado de Aprendizaje').toString();
      final criteria = ra['criterios_evaluacion'] as List? ?? [];

      for (final ce in criteria) {
        final id = ce['id_ce'].toString();
        if (ids.contains(id)) {
          res.add({'id': id, 'text': ce['ce_descripcion'], 'type': 'CE', 'group': raTitle});
        }
      }
    }

    return res;
  }

  List<Map<String, dynamic>> _getSkillsElementsByIdWithGroup(Set<String> ids) {
    final res = <Map<String, dynamic>>[];
    final list = _manager.moduleData!['softskills'] as List? ?? [];

    for (final cat in list) {
      final catName = (cat['sk_cat_nombre'] ?? 'Soft Skills').toString();
      final items = cat['softskills_items'] as List? ?? [];

      for (final item in items) {
        final id = item['id_softskills_items'].toString();
        if (ids.contains(id)) {
          res.add({'id': id, 'text': item['sk_item_titulo'], 'type': 'Skill', 'descripcion': item['sk_item_descripcion'], 'group': catName});
        }
      }
    }

    return res;
  }

  // =========================
  // ChatGPT
  // =========================

  Future<void> _crearActividadesConChatGPT() async {
    _mostrarCargando();
    try {
      final elementosSeleccionados = _obtenerTodosLosElementosSeleccionados();
      if (elementosSeleccionados.isEmpty) {
        _ocultarCargando();
        _mostrarError('Nada seleccionado en la sesión');
        return;
      }

      // Usar el nuevo método detallado
      final res = await _chatGPTService.crearActividadesDetalladas(numeroActividades: _numeroActividades, elementosSeleccionados: elementosSeleccionados, contextoSesion: widget.sessionDescription, descripcionGeneral: widget.generalDescription);

      _procesarRespuestaActividades(res);
      _ocultarCargando();
    } catch (e) {
      _ocultarCargando();
      _mostrarError('IA Error: $e');
    }
  }

  Map<String, dynamic> _obtenerTodosLosElementosSeleccionados() {
    Map<String, dynamic> elementos = {};

    // RA/CE seleccionados
    final raceElements = _getSelectedRACEElements();
    if (raceElements.isNotEmpty) {
      elementos['ra_ce'] = raceElements;
    }

    // Skills seleccionados
    final skillsElements = _getSelectedSkillsElements();
    if (skillsElements.isNotEmpty) {
      elementos['softskills'] = skillsElements;
    }

    // Contenidos seleccionados
    final contenidos = _getSelectedContenidosElements();
    if (contenidos.isNotEmpty) {
      elementos['contenidos'] = contenidos;
    }

    // Objetivos seleccionados
    final objetivos = _getSelectedObjetivosElements();
    if (objetivos.isNotEmpty) {
      elementos['objetivos'] = objetivos;
    }

    // Competencias seleccionadas
    final competencias = _getSelectedCompetenciasElements();
    if (competencias.isNotEmpty) {
      elementos['competencias'] = competencias;
    }

    // Metodologías seleccionadas
    final metodologias = _getSelectedMetodologiasElements();
    if (metodologias.isNotEmpty) {
      elementos['metodologias'] = metodologias;
    }

    return elementos;
  }

  void _procesarRespuestaActividades(Map<String, dynamic> res) {
  try {
    if (!res.containsKey('actividades')) {
      throw Exception('La respuesta no contiene el campo "actividades"');
    }

    final list = res['actividades'] as List;
    if (list.isEmpty) {
      throw Exception('La lista de actividades está vacía');
    }

    // Contar evaluaciones recibidas
    int totalEvaluacionesRecibidas = 0;
    for (var act in list) {
      if (act is Map && act.containsKey('metodos_evaluacion')) {
        totalEvaluacionesRecibidas += (act['metodos_evaluacion'] as List).length;
      }
    }

    // Calcular evaluaciones esperadas
    final totalCE = _getSelectedRACEElements().length;
    final totalSkills = _getSelectedSkillsElements().length;
    final totalEsperadas = totalCE + totalSkills;

    print('📊 Evaluaciones esperadas: $totalEsperadas (CE: $totalCE + Skills: $totalSkills)');
    print('📊 Evaluaciones recibidas: $totalEvaluacionesRecibidas');

    if (totalEvaluacionesRecibidas < totalEsperadas) {
      _mostrarAdvertencia('GPT creó $totalEvaluacionesRecibidas evaluaciones pero se esperaban $totalEsperadas. Revisa las evaluaciones.');
    }

    setState(() {
      if (list.length != _numeroActividades) {
        _numeroActividades = list.length;
      }

      _actividades.clear();

      for (int i = 0; i < list.length; i++) {
        var actividad = list[i];
        if (actividad is! Map<String, dynamic>) continue;

        List<Map<String, dynamic>> evaluaciones = [];
        final metodosEval = actividad['metodos_evaluacion'] as List? ?? [];

        for (var metodo in metodosEval) {
          if (metodo is Map<String, dynamic>) {
            // Extraer IDs
            List<String> rawIds = [];
            if (metodo.containsKey('elementosEvaluados') && metodo['elementosEvaluados'] is List) {
              rawIds = (metodo['elementosEvaluados'] as List)
                  .map((e) => e.toString())
                  .where((id) => id.isNotEmpty)
                  .toList();
            }

            // VALIDACIÓN: Debe haber exactamente 1 ID por evaluación
            if (rawIds.length != 1) {
              print('⚠️ ADVERTENCIA: Evaluación "${metodo['titulo']}" tiene ${rawIds.length} IDs, se esperaba 1');
            }

            String tipoContenido = _normalizeTipoContenido(
              metodo['tipoContenido']?.toString() ?? 'RA/CE'
            );

            // Validar IDs con la sesión
            List<String> idsSanitizados = _validarIdsConSesion(rawIds, tipoContenido);

            // Validar que la descripción sea corta (1 pregunta)
            String descripcion = metodo['descripcion']?.toString() ?? '';
            if (descripcion.length > 150) {
              print('⚠️ ADVERTENCIA: Pregunta muy larga (${descripcion.length} chars): "${descripcion.substring(0, 50)}..."');
            }

            evaluaciones.add({
              'titulo': metodo['titulo']?.toString() ?? 'Evaluación',
              'descripcion': descripcion,
              'tipoEvaluacion': _normalizeTipoEvaluacion(
                metodo['tipoEvaluacion']?.toString() ?? 'Lista de control'
              ),
              'tipoContenido': tipoContenido,
              'tipoEvaluador': _normalizeTipoEvaluador(
                metodo['tipoEvaluador']?.toString() ?? 'Profesor',
                actividad['modalidad']?.toString() ?? 'Individual'
              ),
              'elementosSeleccionados': idsSanitizados,
            });
          }
        }

        // Si no hay evaluaciones, no crear default (GPT debe crearlas)
        if (evaluaciones.isEmpty) {
          print('⚠️ ADVERTENCIA: Actividad ${i + 1} no tiene evaluaciones');
        }

        _actividades.add({
          'id_actividad': null,
          'titulo': actividad['titulo']?.toString() ?? 'Actividad ${i + 1}',
          'descripcion': actividad['descripcion']?.toString() ?? '',
          'modalidad': _normalizeModalidad(
            actividad['modalidad']?.toString() ?? 'Individual'
          ),
          'selectedSkills': <String>{},
          'selectedRACE': <String>{},
          'evaluaciones': evaluaciones,
        });
      }

      _initializeControllers();
    });

    _mostrarExito('$_numeroActividades actividades creadas con $totalEvaluacionesRecibidas evaluaciones');
  } catch (e) {
    _mostrarError('Error procesando respuesta de IA: $e');
    debugPrint('Error en _procesarRespuestaActividades: $e');
  }
}

void _mostrarAdvertencia(String m) => ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text(m),
    backgroundColor: Colors.orange,
    duration: const Duration(seconds: 5),
  ),
);
  // =========================
  // NUEVO MÉTODO DE VALIDACIÓN (Sanitizer)
  // =========================
  List<String> _validarIdsConSesion(List<String> idsSugestidosPorGPT, String tipoContenido) {
    // 1. Obtenemos la lista REAL de lo que hay en la sesión (la "verdad absoluta")
    final validos = tipoContenido == 'Skills' ? _getSelectedSkillsElements() : _getSelectedRACEElements();

    // Creamos un Set con los IDs válidos para búsqueda rápida
    final idsValidosSet = validos.map((e) => e['id'].toString()).toSet();

    // 2. Filtramos: Solo dejamos pasar los IDs de GPT que existan en nuestros válidos
    final idsFiltrados = idsSugestidosPorGPT.where((id) {
      return idsValidosSet.contains(id);
    }).toList();

    return idsFiltrados;
  }

  String _normalizeModalidad(String modalidad) {
    final m = modalidad.toLowerCase().trim();
    if (m.contains('pareja') || m.contains('duo') || m.contains('binario')) return 'Parejas';
    if (m.contains('grupo') || m.contains('equipo') || m.contains('colectiv')) return 'Grupal';
    return 'Individual';
  }

  // Helpers visuales
  void _mostrarCargando() => showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );
  void _ocultarCargando() => Navigator.pop(context);
  void _mostrarError(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), backgroundColor: Colors.red));
  void _mostrarExito(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), backgroundColor: Colors.green));

  void _showDescriptionDialog(String t, String d) => showDialog(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(t),
      content: Text(d),
      actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
    ),
  );
  void _copiarTexto(String t) => Clipboard.setData(ClipboardData(text: t));
  void _mostrarDescripcionFullScreen(int i) {
    showDialog(
      context: context,
      builder: (c) => Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(c)),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(controller: _descripcionControllers[i], maxLines: null, expands: true),
          ),
        ),
      ),
    );
  }

  Widget _buildModalidadSelector(ThemeData t, int i) {
    final m = ['Individual', 'Parejas', 'Grupal'];
    final curr = _actividades[i]['modalidad'];
    return Row(
      children: m
          .map(
            (v) => Expanded(
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: curr == v ? AppTheme.primaryColor : Colors.grey[300], foregroundColor: curr == v ? Colors.white : Colors.black),
                  onPressed: () => setState(() => _actividades[i]['modalidad'] = v),
                  child: Text(v, style: const TextStyle(fontSize: 11)),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
