import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:thinkeducation/pages/SdA/curricular_manager_singleton.dart';
import 'package:thinkeducation/pages/SdA/curricular_panel.dart';
import 'package:thinkeducation/services/api/api_models.dart';
import 'package:thinkeducation/services/api/api_service.dart';
import 'package:thinkeducation/services/api/endpoints.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/services/api_chat_gpt_library.dart';
import 'sda_activities_page.dart';
import '../contenido/contenido_page.dart';
import 'sda_preview_page.dart';
import 'sda_resume_page.dart';
import '../../models/sda_session.dart';
import '../../models/session_save_response.dart';

// --- NUEVA ARQUITECTURA ---

class SdASessionsPage extends StatefulWidget {
  final int sdaId;
  final String moduleId;
  final String cycleId;
  final String descripcionSdA;

  // Nota: Ya no pasamos los mapas selectedXYZ ni moduleData por constructor.
  // Se leen directamente del Singleton CurricularManager.

  const SdASessionsPage({super.key, required this.sdaId, required this.moduleId, required this.cycleId, required this.descripcionSdA});

  @override
  State<SdASessionsPage> createState() => _SdASessionsPageState();
}

class _SdASessionsPageState extends State<SdASessionsPage> {
  // Managers y Servicios
  final _manager = CurricularManager();
  final ApiService _apiService = ApiService();
  final ChatGPTService _chatGPTService = ChatGPTService();

  // Controladores Generales
  late TextEditingController _descripcionController;

  // Estado de la página
  bool _isSaving = false;
  List<int?> _sessionDbIds = [];

  // Configuración de sesiones
  int _numeroSesiones = 1;
  int _duracionSesiones = 50;

  // Controladores por Sesión
  final List<TextEditingController> _sessionControllers = [];
  final List<TextEditingController> _sessionTitleControllers = [];
  final List<TextEditingController> _sessionObjectivesControllers = [];

  // Controlador para mejorar indicaciones IA
  final TextEditingController _mejoraIndicacionesController = TextEditingController();

  // Datos locales por Sesión (Qué elementos tiene asignada CADA sesión)
  final List<Map<String, Map<String, bool>>> _sessionSelections = [];

  // Configuración local de IA por Sesión
  final List<Map<String, bool>> _sessionButtonsMarkedForIA = [];

  // Estado visual del botón "Check"
  Color _checkRACEButtonColor = Colors.grey;

  // Elementos que faltan por asignar (para el Check)
  final Map<String, Set<String>> _elementosFaltantes = {
    'orientaciones': {},
    'prospectiva': {},
    'ra': {},
    'ce': {},
    'bloques': {},
    'elementos': {},
    'objetivos': {},
    'competencias': {},
    'metodologias': {},
    'softskills': {},
    'ods': {},
    'metas': {},
    'retos': {},
  };

  @override
  void initState() {
    super.initState();
    _apiService.initialize(environment: 'development');
    _descripcionController = TextEditingController(text: widget.descripcionSdA);

    // Inicializar controladores y cargar datos si existen
    _inicializarControladores();
    _cargarSesionesExistentes();
  }

  @override
  void dispose() {
    _descripcionController.dispose();
    _mejoraIndicacionesController.dispose();

    for (var c in _sessionControllers) c.dispose();
    for (var c in _sessionTitleControllers) c.dispose();
    for (var c in _sessionObjectivesControllers) c.dispose();
    //_apiService.dispose();  // No es necesario si es singleton
    super.dispose();
  }

  /// Inicializa las listas de controladores y selecciones locales para las sesiones.
  /// Se llama al inicio y cuando cambia el número de sesiones.
  void _inicializarControladores() {
    _sessionControllers.clear();
    _sessionTitleControllers.clear();
    _sessionObjectivesControllers.clear();
    _sessionSelections.clear();
    _sessionButtonsMarkedForIA.clear();
    _sessionDbIds.clear(); // Limpiar IDs cuando se reinicializan controladores

    // Inicializar lista de IDs con nulls para el número correcto de sesiones
    _sessionDbIds = List<int?>.filled(_numeroSesiones, null, growable: true);

    for (int i = 0; i < _numeroSesiones; i++) {
      _sessionControllers.add(TextEditingController());
      _sessionTitleControllers.add(TextEditingController());
      _sessionObjectivesControllers.add(TextEditingController());

      // IMPORTANTE: Inicializamos las selecciones de cada sesión copiando
      // las selecciones GLOBALES del Manager. Así, por defecto, cada sesión
      // tiene "acceso" a lo que se seleccionó en la página anterior.
      // (Opcionalmente podrías iniciarlas vacías si prefieres una distribución manual desde cero).
      _sessionSelections.add({
        'orientaciones': Map.from(_manager.selectedOrientaciones),
        'prospectiva': Map.from(_manager.selectedProspectiva),
        'ra': Map.from(_manager.selectedRA),
        'ce': Map.from(_manager.selectedCE),
        'bloques': Map.from(_manager.selectedBloques),
        'elementos': Map.from(_manager.selectedElementos),
        'objetivos': Map.from(_manager.selectedObjetivos),
        'competencias': Map.from(_manager.selectedCompetencias),
        'metodologias': Map.from(_manager.selectedMetodologias),
        'softskills': Map.from(_manager.selectedSoftskills),
        'ods': Map.from(_manager.selectedODS),
        'metas': Map.from(_manager.selectedMetas),
        'retos': Map.from(_manager.selectedRetos),
      });

      // Inicializar estado de botones IA (todo desactivado al inicio)
      _sessionButtonsMarkedForIA.add({'orientaciones': false, 'prospectiva': false, 'ra_ce': false, 'contenidos': false, 'objetivos': false, 'competencias': false, 'metodologias': false, 'softskills': false, 'ods': false, 'retos': false});
    }
  }

  Future<void> _cargarSesionesExistentes() async {
    try {
      final request = ApiRequest(endpoint: ApiEndpoints.sessionsByLearningSituation, pathParams: {'id': widget.sdaId.toString()});

      final response = await _apiService.get<Map<String, dynamic>>(request);

      if (response.isSuccess && response.data != null && response.data!['data'] != null) {
        final List<dynamic> sesionesData = response.data!['data'];

        if (sesionesData.isNotEmpty) {
          sesionesData.sort((a, b) => int.parse(a['sesion_numero_sesion'].toString()).compareTo(int.parse(b['sesion_numero_sesion'].toString())));

          setState(() {
            _numeroSesiones = sesionesData.length;
            _sessionDbIds.clear();

            // Reiniciamos todo para cargar lo que viene de la DB
            _sessionControllers.clear();
            _sessionTitleControllers.clear();
            _sessionObjectivesControllers.clear();
            _sessionSelections.clear();
            _sessionButtonsMarkedForIA.clear();

            for (var sesion in sesionesData) {
              _sessionDbIds.add(int.parse(sesion['id_sesion'].toString()));
              _sessionTitleControllers.add(TextEditingController(text: sesion['sesion_titulo'] ?? ''));
              _sessionObjectivesControllers.add(TextEditingController(text: sesion['sesion_objetivos'] ?? ''));
              _sessionControllers.add(TextEditingController(text: sesion['sesion_descripcion'] ?? ''));

              // TODO: Si tu backend devuelve los elementos seleccionados por sesión, cárgalos aquí.
              // Por ahora iniciamos vacío para que el usuario distribuya.
              //_sessionSelections.add({'orientaciones': {}, 'prospectiva': {}, 'ra': {}, 'ce': {}, 'bloques': {}, 'elementos': {}, 'objetivos': {}, 'competencias': {}, 'metodologias': {}, 'softskills': {}, 'ods': {}, 'metas': {}, 'retos': {}});
              // Inicializar con las selecciones GLOBALES del Manager
              // (igual que en _inicializarControladores para sesiones nuevas)
              _sessionSelections.add({
                'orientaciones': Map.from(_manager.selectedOrientaciones),
                'prospectiva': Map.from(_manager.selectedProspectiva),
                'ra': Map.from(_manager.selectedRA),
                'ce': Map.from(_manager.selectedCE),
                'bloques': Map.from(_manager.selectedBloques),
                'elementos': Map.from(_manager.selectedElementos),
                'objetivos': Map.from(_manager.selectedObjetivos),
                'competencias': Map.from(_manager.selectedCompetencias),
                'metodologias': Map.from(_manager.selectedMetodologias),
                'softskills': Map.from(_manager.selectedSoftskills),
                'ods': Map.from(_manager.selectedODS),
                'metas': Map.from(_manager.selectedMetas),
                'retos': Map.from(_manager.selectedRetos),
              });

              _sessionButtonsMarkedForIA.add({'orientaciones': false, 'prospectiva': false, 'ra_ce': false, 'contenidos': false, 'objetivos': false, 'competencias': false, 'metodologias': false, 'softskills': false, 'ods': false, 'retos': false});
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Error al cargar sesiones existentes: $e');
      // En caso de error, aseguramos que haya al menos 1 sesión inicializada
      if (_sessionControllers.isEmpty) _inicializarControladores();
    }
  }

  // ===========================================================================
  // UI BUILDERS
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Verificación de seguridad: Si el Manager no tiene datos (reload de página), salir.
    if (_manager.moduleData == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Sesiones SdA')),
        body: const Center(child: Text('Error: Datos del módulo no disponibles. Por favor, vuelve a la pantalla anterior.')),
      );
    }

    final moduleInfo = _manager.moduleData!['informacion_modulo'];
    final cycleInfo = _manager.moduleData!['informacion_ciclo'];

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        // No necesitamos lógica especial al salir
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Sesiones SdA - ${moduleInfo['modulo_titulo']}'),
          backgroundColor: theme.appBarTheme.backgroundColor,
          actions: [
            IconButton(icon: const Icon(Icons.preview_rounded), tooltip: 'Vista previa', onPressed: _isSaving ? null : _navegarAPreview),
            IconButton(icon: const Icon(Icons.arrow_forward_rounded), tooltip: 'Resumen', onPressed: _isSaving ? null : _navegarAResumen),
            IconButton(
              icon: _isSaving ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)) : Icon(_sessionDbIds.isEmpty ? Icons.save_alt_rounded : Icons.update_rounded),
              tooltip: 'Guardar Sesiones',
              onPressed: _isSaving ? null : _guardarSesiones,
            ),
            const SizedBox(width: AppTheme.spacingS),
          ],
        ),
        body: SingleChildScrollView(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: isDark ? [const Color(0xFF1C1C1E), const Color(0xFF2C2C2E)] : [const Color(0xFFF2F2F7), const Color(0xFFFFFFFF)]),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cabecera con controles globales
                  _buildHeaderSection(theme, moduleInfo, cycleInfo),

                  const SizedBox(height: AppTheme.spacingXL),

                  // --- INTEGRACIÓN CURRICULAR PANEL ---
                  // Muestra los botones globales. Al usar 'const', Flutter optimiza
                  // y el widget gestiona su propio estado conectado al Singleton.
                  const CurricularPanel(),

                  const SizedBox(height: AppTheme.spacingXL),

                  // Lista de Inputs por Sesión
                  _buildSessionInputs(theme),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection(ThemeData theme, Map<String, dynamic> moduleInfo, Map<String, dynamic> cycleInfo) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: theme.shadowColor.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(color: AppTheme.secondaryColor, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.schedule, color: Colors.white, size: 30),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Crear Sesiones de la SdA',
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: AppTheme.secondaryColor),
                    ),
                    const SizedBox(height: AppTheme.spacingXS),
                    Text('${moduleInfo['modulo_titulo']} • ${cycleInfo['cf_nombre']}', style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),

          // Fila de controles: Descripción Global, Botones de Acción y Selectores
          Row(
            children: [
              // Columna Izquierda: Descripción y Acciones
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Descripción SdA', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: AppTheme.spacingS),
                    Row(
                      children: [
                        Expanded(child: _actionButton(Icons.description, 'Ver/Editar', AppTheme.primaryColor, _mostrarDescripcionPopup)),
                        const SizedBox(width: 8),
                        Expanded(child: _actionButton(Icons.auto_awesome, 'Distribuir', AppTheme.secondaryColor, _distribuirEnSesiones)),
                        const SizedBox(width: 8),
                        Expanded(child: _actionButton(Icons.check_circle, 'Check RA/CE', _checkRACEButtonColor, _checkAllElementsDistribution)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.spacingL),

              // Columna Derecha: Selectores numéricos
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    Expanded(
                      child: _dropdownSelector('Nº Sesiones', _numeroSesiones, List.generate(20, (i) => i + 1), (v) {
                        setState(() {
                          _numeroSesiones = v!;
                          _inicializarControladores(); // Ya incluye limpieza de IDs
                        });
                      }, theme),
                    ),
                    const SizedBox(width: AppTheme.spacingM),
                    Expanded(
                      child: _dropdownSelector('Duración (min)', _duracionSesiones, [30, 45, 50, 55, 60, 90, 120], (v) {
                        setState(() => _duracionSesiones = v!);
                      }, theme),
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

  Widget _buildSessionInputs(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sesiones de la SdA',
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
        ),
        const SizedBox(height: AppTheme.spacingM),
        ...List.generate(_numeroSesiones, (index) => _buildSessionCard(theme, index)),
      ],
    );
  }

  Widget _buildSessionCard(ThemeData theme, int sessionIndex) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingXL),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor),
        boxShadow: [BoxShadow(color: theme.shadowColor.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header de la Tarjeta de Sesión
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: AppTheme.secondaryColor, borderRadius: BorderRadius.circular(8)),
                child: Center(
                  child: Text(
                    '${sessionIndex + 1}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text('Sesión ${sessionIndex + 1}', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              ),

              // Botones de herramientas por sesión
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _miniToolButton(Icons.auto_awesome, 'Vincular', AppTheme.primaryColor, () => _vincularElementosSession(sessionIndex)),
                  const SizedBox(width: 8),
                  _miniToolButton(Icons.description, 'Contenido', AppTheme.primaryColor.withValues(alpha: 0.8), () => _contenidoSession(sessionIndex)),
                  const SizedBox(width: 8),
                  _miniToolButton(Icons.psychology, 'Mejorar', AppTheme.secondaryColor, () => _mejorarElementosSession(sessionIndex)),
                  const SizedBox(width: 8),
                  _miniToolButton(Icons.list_alt, 'Actividades', AppTheme.warningColor, () => _activitiesSession(sessionIndex)),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),

          // Iconos de selección de elementos (Local para la sesión)
          _buildSessionButtonsRow(theme, sessionIndex),

          const SizedBox(height: AppTheme.spacingM),

          // Inputs de texto
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.brightness == Brightness.dark ? Colors.grey[800] : Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _inputField('Título de la sesión', _sessionTitleControllers[sessionIndex], 'Título...', theme),
                const SizedBox(height: 16),
                _inputField(
                  'Objetivos de la sesión',
                  _sessionObjectivesControllers[sessionIndex],
                  'Objetivos...',
                  theme,
                  height: 100,
                  onCopy: () => _copiarTexto(_sessionObjectivesControllers[sessionIndex].text),
                  onFull: () => _mostrarObjetivosFullScreen(sessionIndex),
                ),
                const SizedBox(height: 16),
                _inputField(
                  'Descripción de la sesión',
                  _sessionControllers[sessionIndex],
                  'Descripción...',
                  theme,
                  height: 150,
                  onCopy: () => _copiarTexto(_sessionControllers[sessionIndex].text),
                  onFull: () => _mostrarSesionFullScreen(sessionIndex),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- HELPERS UI ---

  Widget _actionButton(IconData icon, String label, Color color, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _miniToolButton(IconData icon, String label, Color color, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), minimumSize: const Size(0, 32)),
    );
  }

  Widget _dropdownSelector<T>(String label, T val, List<T> items, ValueChanged<T?> onChange, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: theme.brightness == Brightness.dark ? Colors.grey[800] : Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.dividerColor),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: val,
              isExpanded: true,
              items: items.map((e) => DropdownMenuItem(value: e, child: Text('$e'))).toList(),
              onChanged: onChange,
            ),
          ),
        ),
      ],
    );
  }

  Widget _inputField(String label, TextEditingController ctrl, String hint, ThemeData theme, {double? height, VoidCallback? onCopy, VoidCallback? onFull}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            ),
            if (onCopy != null) IconButton(onPressed: onCopy, icon: const Icon(Icons.copy, size: 18), constraints: const BoxConstraints(), padding: const EdgeInsets.all(4)),
            if (onFull != null) IconButton(onPressed: onFull, icon: const Icon(Icons.fullscreen, size: 18), constraints: const BoxConstraints(), padding: const EdgeInsets.all(4)),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: height,
          child: TextField(
            controller: ctrl,
            maxLines: height != null ? null : 1,
            expands: height != null,
            decoration: InputDecoration(
              hintText: hint,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
              contentPadding: const EdgeInsets.all(12),
            ),
            style: theme.textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }

  Widget _buildSessionButtonsRow(ThemeData theme, int sessionIndex) {
    final buttons = [
      {'i': Icons.school_outlined, 'c': 'orientaciones'},
      {'i': Icons.trending_up, 'c': 'prospectiva'},
      {'i': Icons.assignment, 'c': 'ra_ce'},
      {'i': Icons.library_books, 'c': 'contenidos'},
      {'i': Icons.flag, 'c': 'objetivos'},
      {'i': Icons.psychology, 'c': 'competencias'},
      {'i': Icons.lightbulb, 'c': 'metodologias'},
      {'i': Icons.emoji_emotions, 'c': 'softskills'},
      {'i': Icons.public, 'c': 'ods'},
      {'i': Icons.rocket_launch, 'c': 'retos'},
    ];

    // Verificar si hay elementos seleccionados
    final hasAnySelection = buttons.any((btn) => _hasSessionSelections(sessionIndex, btn['c'] as String));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Grid de botones existente
        Wrap(
          spacing: AppTheme.spacingS,
          runSpacing: AppTheme.spacingS,
          children: buttons.map((btn) {
            final cat = btn['c'] as String;
            final hasSelect = _hasSessionSelections(sessionIndex, cat);
            final isMarked = _sessionButtonsMarkedForIA[sessionIndex][cat] ?? false;
            final isMissing = _elementosFaltantes[cat]?.isNotEmpty ?? false;

            Color color = Colors.grey;
            if (isMarked && hasSelect)
              color = AppTheme.primaryColor;
            else if (isMissing)
              color = AppTheme.accentColor;
            else if (hasSelect)
              color = AppTheme.successColor;

            return GestureDetector(
              onTap: () => _showSessionCategoryDialog(sessionIndex, cat, _getCategoryTitle(cat)),
              onLongPress: () => _handleSessionButtonLongPress(sessionIndex, cat),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color, width: 2),
                  boxShadow: [BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 4, offset: const Offset(0, 2))],
                ),
                child: Stack(
                  children: [
                    Center(child: Icon(btn['i'] as IconData, color: color, size: 24)),
                    if (isMissing)
                      Positioned(
                        top: 2,
                        right: 2,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: AppTheme.accentColor, shape: BoxShape.circle),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(width: AppTheme.spacingXXL),

        // Botón de seleccionar todo
        Container(
          margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
          child: ElevatedButton.icon(
            onPressed: hasAnySelection ? () => _toggleAllSessionButtons(sessionIndex) : null,
            icon: const Icon(Icons.select_all, size: 18),
            label: const Text('Marcar Todo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: hasAnySelection ? AppTheme.warningColor : Colors.grey,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // LOGICA DE NEGOCIO (Helpers, Checks, IA)
  // ===========================================================================

  bool _hasSessionSelections(int sessionIndex, String category) {
    if (sessionIndex >= _sessionSelections.length) return false;
    final data = _sessionSelections[sessionIndex];

    // Verificamos si hay algún true dentro del mapa de la categoría
    if (category == 'ra_ce') return (data['ra']?.containsValue(true) ?? false) || (data['ce']?.containsValue(true) ?? false);
    if (category == 'contenidos') return (data['bloques']?.containsValue(true) ?? false) || (data['elementos']?.containsValue(true) ?? false);
    if (category == 'ods') return (data['ods']?.containsValue(true) ?? false) || (data['metas']?.containsValue(true) ?? false);

    return data[category]?.containsValue(true) ?? false;
  }

  String _getCategoryTitle(String cat) {
    const map = {
      'ra_ce': 'RA/CE',
      'contenidos': 'Contenidos',
      'objetivos': 'ObG',
      'competencias': 'CPPs',
      'metodologias': 'Metodologías',
      'softskills': 'Skills',
      'ods': 'ODs',
      'retos': 'XXI',
      'orientaciones': 'Orientaciones',
      'prospectiva': 'Prospectiva',
    };
    return map[cat] ?? cat;
  }

  void _handleSessionButtonLongPress(int sessionIndex, String category) {
    if (!_hasSessionSelections(sessionIndex, category)) {
      _mostrarError('Selecciona elementos primero antes de marcar para IA');
      return;
    }
    setState(() {
      final current = _sessionButtonsMarkedForIA[sessionIndex][category] ?? false;
      _sessionButtonsMarkedForIA[sessionIndex][category] = !current;
    });
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_sessionButtonsMarkedForIA[sessionIndex][category]! ? 'Marcado para IA' : 'Desmarcado'), duration: const Duration(milliseconds: 800)));
  }

  void _toggleAllSessionButtons(int sessionIndex) {
    // Verificar si todos los botones que tienen selecciones están marcados para IA
    final categories = ['orientaciones', 'prospectiva', 'ra_ce', 'contenidos', 'objetivos', 'competencias', 'metodologias', 'softskills', 'ods', 'retos'];

    bool todosActivados = true;
    List<String> categoriasConSeleccion = [];

    for (var cat in categories) {
      if (_hasSessionSelections(sessionIndex, cat)) {
        categoriasConSeleccion.add(cat);
        if (!(_sessionButtonsMarkedForIA[sessionIndex][cat] ?? false)) {
          todosActivados = false;
        }
      }
    }

    if (categoriasConSeleccion.isEmpty) {
      _mostrarError('No hay elementos seleccionados en esta sesión');
      return;
    }

    // Si todos están activados, desactivar. Si no, activar todos
    setState(() {
      for (var cat in categoriasConSeleccion) {
        _sessionButtonsMarkedForIA[sessionIndex][cat] = !todosActivados;
      }
    });

    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(todosActivados ? 'Todos desmarcados' : 'Todos marcados para IA'), duration: const Duration(milliseconds: 800)));
  }

  void _showSessionCategoryDialog(int sessionIndex, String category, String title) {
    FocusScope.of(context).unfocus();

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        child: Container(
          width: MediaQuery.of(ctx).size.width * 0.9,
          height: MediaQuery.of(ctx).size.height * 0.8,
          constraints: const BoxConstraints(maxWidth: 1000, maxHeight: 700),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppTheme.primaryColor.withValues(alpha: 0.1)),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$title - Sesión ${sessionIndex + 1}',
                        style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                    ),
                    IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                  ],
                ),
              ),
              Expanded(
                child: StatefulBuilder(
                  builder: (context, setDialogState) {
                    return _buildSessionCategoryContent(sessionIndex, category, setDialogState);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /**
   * Construye el contenido del diálogo para una categoría específica en una sesión.
   */
  Widget _buildSessionCategoryContent(int idx, String cat, StateSetter setSt) {
    // Usamos datos del Manager (Fuente de la Verdad)
    final data = _manager.moduleData!;

    switch (cat) {
      case 'orientaciones':
        final txt = data['orientaciones_pedagogicas'] as String? ?? '';
        if (txt.isEmpty) return const Center(child: Text('Sin orientaciones pedagógicas'));
        return SingleChildScrollView(child: _cbTile(txt, idx, 'orientaciones', 'orientaciones', setSt));

      case 'prospectiva':
        final txt = data['informacion_ciclo']?['cf_prospectiva_descripcion'] as String? ?? '';
        if (txt.isEmpty) return const Center(child: Text('Sin prospectiva profesional'));
        return SingleChildScrollView(child: _cbTile(txt, idx, 'prospectiva', 'prospectiva', setSt));

      case 'ra_ce':
        final list = data['grupo_ra_con_sus_ce'] as List? ?? [];
        if (list.isEmpty) return const Center(child: Text('Sin RA/CE disponibles'));
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (_, i) {
            final item = list[i];
            final raId = item['id_ra'].toString();
            return ExpansionTile(
              title: _cb(
                item['ra_descripcion'],
                idx,
                'ra',
                raId,
                setSt,
                onChange: (v) {
                  // Seleccionar/deseleccionar todos los hijos (CE)
                  for (var ce in (item['criterios_evaluacion'] as List? ?? [])) {
                    _sessionSelections[idx]['ce']![ce['id_ce'].toString()] = v;
                  }
                },
              ),
              children: (item['criterios_evaluacion'] as List? ?? []).map<Widget>((ce) => Padding(padding: const EdgeInsets.only(left: 32), child: _cbTile(ce['ce_descripcion'], idx, 'ce', ce['id_ce'].toString(), setSt))).toList(),
            );
          },
        );

      case 'contenidos':
        final list = data['bloques_contenidos'] as List? ?? [];
        if (list.isEmpty) return const Center(child: Text('Sin contenidos disponibles'));
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (_, i) {
            final bloque = list[i];
            final bloqueId = bloque['id_bloque'].toString();
            return ExpansionTile(
              title: _cb(
                bloque['contenido_titulo'],
                idx,
                'bloques',
                bloqueId,
                setSt,
                onChange: (v) {
                  // Seleccionar/deseleccionar todos los elementos del bloque
                  for (var elemento in (bloque['elementos_bloque'] as List? ?? [])) {
                    _sessionSelections[idx]['elementos']![elemento['id_elemento'].toString()] = v;
                  }
                },
              ),
              children: (bloque['elementos_bloque'] as List? ?? [])
                  .map<Widget>((elemento) => Padding(padding: const EdgeInsets.only(left: 32), child: _cbTile(elemento['elemento_contenidos_descripcion'], idx, 'elementos', elemento['id_elemento'].toString(), setSt)))
                  .toList(),
            );
          },
        );

      case 'objetivos':
        final list = data['objetivos_generales_del_ciclo'] as List? ?? [];
        if (list.isEmpty) return const Center(child: Text('Sin objetivos generales disponibles'));
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (_, i) {
            final objetivo = list[i];
            final objetivoId = objetivo['id_objetivo_general'].toString();
            return _cbTile(objetivo['og_descripcion'], idx, 'objetivos', objetivoId, setSt);
          },
        );

      case 'competencias':
        final list = data['competencias_profesionales_personales_sociales_del_ciclo'] as List? ?? [];
        if (list.isEmpty) return const Center(child: Text('Sin competencias disponibles'));
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (_, i) {
            final competencia = list[i];
            final competenciaId = competencia['id_competencia'].toString();
            return _cbTile('${competencia['ccps_letra']}) ${competencia['ccps_descripcion']}', idx, 'competencias', competenciaId, setSt);
          },
        );

      case 'metodologias':
        final list = data['metodologias'] as List? ?? [];
        if (list.isEmpty) return const Center(child: Text('Sin metodologías disponibles'));
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (_, i) {
            final metodologia = list[i];
            final metodologiaId = metodologia['id_metodologia'].toString();
            return _cbTile(metodologia['metodologia_titulo'], idx, 'metodologias', metodologiaId, setSt, subtitle: metodologia['metodologia_descripcion']);
          },
        );
      case 'softskills':
        final list = data['softskills'] as List? ?? [];
        if (list.isEmpty) return const Center(child: Text('Sin softskills disponibles'));
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (_, i) {
            final categoria = list[i];
            return ExpansionTile(
              title: Text(categoria['sk_cat_nombre'], style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(categoria['sk_cat_descripcion'] ?? '', style: const TextStyle(fontSize: 14)),
              children: (categoria['softskills_items'] as List? ?? []).map<Widget>((item) => _cbTile(item['sk_item_titulo'], idx, 'softskills', item['id_softskills_items'].toString(), setSt, subtitle: item['sk_item_descripcion'])).toList(),
            );
          },
        );

      case 'ods':
        final list = data['ods'] as List? ?? [];
        if (list.isEmpty) return const Center(child: Text('Sin ODS disponibles'));
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (_, i) {
            final ods = list[i];
            final odsId = ods['id_ods'].toString();
            return ExpansionTile(
              title: _cb(
                '${ods['ods_codigo']}. ${ods['ods_titulo']}',
                idx,
                'ods',
                odsId,
                setSt,
                onChange: (v) {
                  // Seleccionar/deseleccionar todas las metas del ODS
                  for (var meta in (ods['metas'] as List? ?? [])) {
                    _sessionSelections[idx]['metas']![meta['id_meta'].toString()] = v;
                  }
                },
              ),
              children: (ods['metas'] as List? ?? [])
                  .map<Widget>((meta) => Padding(padding: const EdgeInsets.only(left: 32), child: _cbTile('Meta ${meta['meta_codigo']}: ${meta['meta_descripcion']}', idx, 'metas', meta['id_meta'].toString(), setSt)))
                  .toList(),
            );
          },
        );

      case 'retos':
        final list = data['retos_siglo_xxi'] as List? ?? [];
        if (list.isEmpty) return const Center(child: Text('Sin retos del siglo XXI disponibles'));
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (_, i) {
            final reto = list[i];
            final retoId = reto['id_reto'].toString();
            return _cbTile(reto['reto_titulo'], idx, 'retos', retoId, setSt, subtitle: reto['reto_descripcion']);
          },
        );

      default:
        return const Center(child: Text('Categoría no reconocida'));
    }
  }

  // Helper actualizado para soportar subtitle con tamaño de letra más grande
  Widget _cbTile(String title, int idx, String key, String id, StateSetter setSt, {String? subtitle}) {
    final isMissing = _elementosFaltantes[key]?.contains(id) ?? false;
    return CheckboxListTile(
      title: Text(title, style: TextStyle(color: isMissing ? AppTheme.accentColor : null)),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: const TextStyle(fontSize: 16, height: 1.3), // Aumentado de 11 a 13 y agregado altura de línea
            )
          : null,
      value: _sessionSelections[idx][key]?[id] ?? false,
      onChanged: (v) {
        setState(() => _sessionSelections[idx][key]![id] = v!);
        setSt(() {});
      },
    );
  }

  // Helpers para checkboxes de sesión
  //Widget _cbTile(String title, int idx, String key, String id, StateSetter setSt) {
  //  final isMissing = _elementosFaltantes[key]?.contains(id) ?? false;
  //  return CheckboxListTile(
  //    title: Text(title, style: TextStyle(color: isMissing ? AppTheme.accentColor : null)),
  //    value: _sessionSelections[idx][key]?[id] ?? false,
  //    onChanged: (v) {
  //      setState(() => _sessionSelections[idx][key]![id] = v!);
  //      setSt(() {});
  //    },
  //  );
  //}

  Widget _cb(String title, int idx, String key, String id, StateSetter setSt, {Function(bool)? onChange}) {
    final isMissing = _elementosFaltantes[key]?.contains(id) ?? false;
    return CheckboxListTile(
      title: Text(title, style: TextStyle(color: isMissing ? AppTheme.accentColor : null)),
      value: _sessionSelections[idx][key]?[id] ?? false,
      onChanged: (v) {
        setState(() => _sessionSelections[idx][key]![id] = v!);
        if (onChange != null) onChange(v!);
        setSt(() {});
      },
    );
  }

  // --- LOGICA DE DISTRIBUCIÓN E IA ---

  void _checkAllElementsDistribution() {
    _elementosFaltantes.forEach((_, v) => v.clear());

    // Compara selecciones globales (Manager) vs Locales (Sesiones)
    _check('orientaciones', _manager.selectedOrientaciones);
    _check('prospectiva', _manager.selectedProspectiva);
    _check('ra', _manager.selectedRA);
    _check('ce', _manager.selectedCE);
    // ... etc para todas

    bool ok = _elementosFaltantes.values.every((s) => s.isEmpty);
    setState(() => _checkRACEButtonColor = ok ? AppTheme.successColor : AppTheme.accentColor);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Todo distribuido correctamente' : 'Faltan elementos por asignar'), backgroundColor: ok ? Colors.green : Colors.orange));
  }

  void _check(String key, Map<String, bool> global) {
    final globalSelected = global.entries.where((e) => e.value).map((e) => e.key).toSet();
    final localSelected = <String>{};
    for (var sesion in _sessionSelections) {
      localSelected.addAll(sesion[key]?.entries.where((e) => e.value).map((e) => e.key) ?? []);
    }
    _elementosFaltantes[key] = globalSelected.difference(localSelected);
  }

  // Método para distribuir contenido en sesiones con ChatGPT
  Future<void> _distribuirEnSesiones() async {
    if (!_chatGPTService.validarApiKey()) {
      _mostrarError('API Key de ChatGPT no configurada');
      return;
    }

    if (_descripcionController.text.trim().isEmpty) {
      _mostrarError('Escribe una descripción de la SdA primero');
      return;
    }

    // Crear estructura JSON para las sesiones
    final sesionesJson = _crearJsonSesiones();

    _mostrarCargando('Distribuyendo contenido en $_numeroSesiones sesiones...');

    try {
      // Crear descripción completa incluyendo duración para distribución

      final sesionesDistribuidas = await _chatGPTService.distribuirEnSesiones(descripcionSdA: widget.descripcionSdA, numeroSesiones: _numeroSesiones, estructuraSesiones: sesionesJson);

      // Validar la respuesta antes de aplicarla
      if (sesionesDistribuidas.isEmpty) {
        throw Exception('La respuesta de ChatGPT está vacía');
      }

      if (!sesionesDistribuidas.containsKey('sesiones')) {
        throw Exception('La respuesta no contiene el campo "sesiones"');
      }

      final sesiones = sesionesDistribuidas['sesiones'];
      if (sesiones is! List) {
        throw Exception('El campo "sesiones" no es una lista válida');
      }

      if (sesiones.isEmpty) {
        throw Exception('La lista de sesiones está vacía');
      }

      print('DEBUG: Respuesta ChatGPT recibida con ${sesiones.length} sesiones');
      for (int i = 0; i < sesiones.length; i++) {
        final sesion = sesiones[i];
        if (sesion is Map<String, dynamic>) {
          print('DEBUG: Sesión $i tiene campos: ${sesion.keys.join(", ")}');
        }
      }

      // Aplicar la distribución directamente
      _aplicarDistribucionSesionesDirecto(sesionesDistribuidas);

      _ocultarCargando();
      _mostrarExito('Contenido distribuido correctamente');
    } catch (e) {
      _ocultarCargando();
      print('Error en distribución: $e');
      _mostrarError('Error al distribuir contenido: $e');
    }
  }

  // Crear estructura JSON para enviar a ChatGPT
  Map<String, dynamic> _crearJsonSesiones() {
    Map<String, dynamic> estructura = {'numero_sesiones': _numeroSesiones, 'sesiones': <Map<String, dynamic>>[]};

    for (int i = 0; i < _numeroSesiones; i++) {
      estructura['sesiones'].add({
        'numero_sesion': i + 1,
        'titulo': _sessionTitleControllers[i].text.trim().isEmpty ? 'Sesión ${i + 1}' : _sessionTitleControllers[i].text,
        'objetivos': _sessionObjectivesControllers[i].text.trim().isEmpty ? '• Objetivo de la sesión ${i + 1}' : _sessionObjectivesControllers[i].text,
        'descripcion': _sessionControllers[i].text.trim().isEmpty ? 'Descripción de la sesión ${i + 1}' : _sessionControllers[i].text,
        'duracion_estimada': '$_duracionSesiones minutos',
      });
    }

    return estructura;
  }

  // Método para aplicar la respuesta de la IA a los controladores
  void _aplicarDistribucionSesionesDirecto(Map<String, dynamic> sesionesDistribuidas) {
    if (sesionesDistribuidas.containsKey('sesiones') && sesionesDistribuidas['sesiones'] is List) {
      final sesiones = sesionesDistribuidas['sesiones'] as List;

      // Asegurar que no procesamos más sesiones de las que tenemos controladores
      final maxSesiones = math.min(sesiones.length, _sessionControllers.length);

      for (int i = 0; i < maxSesiones; i++) {
        final sesion = sesiones[i];
        if (sesion is! Map<String, dynamic>) continue;

        setState(() {
          // Actualizar Título
          if (sesion.containsKey('titulo')) {
            _sessionTitleControllers[i].text = sesion['titulo'].toString().trim();
          }

          // Actualizar Objetivos
          if (sesion.containsKey('objetivos')) {
            _sessionObjectivesControllers[i].text = sesion['objetivos'].toString().trim();
          }

          // Actualizar Descripción - Priorizar 'descripcion' sobre 'contenido_esperado'
          String descripcionFinal = '';
          if (sesion.containsKey('descripcion') && sesion['descripcion'].toString().trim().isNotEmpty) {
            descripcionFinal = sesion['descripcion'].toString().trim();
          } else if (sesion.containsKey('contenido_esperado') && sesion['contenido_esperado'].toString().trim().isNotEmpty) {
            descripcionFinal = sesion['contenido_esperado'].toString().trim();
          }

          if (descripcionFinal.isNotEmpty) {
            _sessionControllers[i].text = descripcionFinal;
          }

          // Si hay actividades, agregarlas a la descripción
          if (sesion.containsKey('actividades') && sesion['actividades'] is List) {
            final actividades = sesion['actividades'] as List;
            if (actividades.isNotEmpty) {
              String actividadesTexto = '\n\nActividades:\n';
              for (int j = 0; j < actividades.length; j++) {
                actividadesTexto += '${j + 1}. ${actividades[j].toString().trim()}\n';
              }
              _sessionControllers[i].text = '${_sessionControllers[i].text}$actividadesTexto';
            }
          }
        });
      }
    }
  }

  void _navegarAResumen() {
    // Seguridad mínima: si no hay datos de módulo, no seguimos
    if (_manager.moduleData == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: Datos del módulo no disponibles.')));
      return;
    }

    final moduleData = _manager.moduleData!;

    // Si el usuario ha editado la descripción en esta pantalla, úsala;
    // si no, tiramos de la que viene del widget.
    final descripcion = _descripcionController.text.trim().isNotEmpty ? _descripcionController.text.trim() : widget.descripcionSdA;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SdAResumePage(
          sdaId: widget.sdaId,
          moduleId: widget.moduleId,
          cycleId: widget.cycleId,
          descripcionSdA: descripcion,
          moduleData: moduleData,
          // Selecciones GLOBALES del Singleton (no por sesión)
          selectedOrientaciones: Map<String, bool>.from(_manager.selectedOrientaciones),
          selectedProspectiva: Map<String, bool>.from(_manager.selectedProspectiva),
          selectedRA: Map<String, bool>.from(_manager.selectedRA),
          selectedCE: Map<String, bool>.from(_manager.selectedCE),
          selectedBloques: Map<String, bool>.from(_manager.selectedBloques),
          selectedElementos: Map<String, bool>.from(_manager.selectedElementos),
          selectedObjetivos: Map<String, bool>.from(_manager.selectedObjetivos),
          selectedCompetencias: Map<String, bool>.from(_manager.selectedCompetencias),
          selectedMetodologias: Map<String, bool>.from(_manager.selectedMetodologias),
          selectedSoftskills: Map<String, bool>.from(_manager.selectedSoftskills),
          selectedODS: Map<String, bool>.from(_manager.selectedODS),
          selectedMetas: Map<String, bool>.from(_manager.selectedMetas),
          selectedRetos: Map<String, bool>.from(_manager.selectedRetos),
        ),
      ),
    );
  }

  void _navegarAPreview() {
    // 1. Preparar datos del ciclo y módulo desde el Manager
    final cycleInfo = _manager.moduleData!['informacion_ciclo'];
    final moduleInfo = _manager.moduleData!['informacion_modulo'];

    final cycleData = {'ciclo_nombre': cycleInfo['cf_nombre'] ?? 'Ciclo Formativo', 'cf_nombre': cycleInfo['cf_nombre'], 'id_ciclo': cycleInfo['id_ciclo']};

    final moduleData = {'modulo_nombre': moduleInfo['modulo_nombre'] ?? 'Módulo', 'id_modulo': moduleInfo['id_modulo'], 'modulo_codigo': moduleInfo['modulo_codigo']};

    // 2. Preparar datos de la SdA
    final sdaData = {
      'id_sda': widget.sdaId,
      'sda_titulo': widget.descripcionSdA, // O el título si lo pasaste
      'sda_descripcion': _descripcionController.text,
      'sda_numero_sesiones': _numeroSesiones,
      'sda_duracion_sesiones': _duracionSesiones,
      // Convertimos los objetos SdASession a Map para la vista previa
      'sessions': _buildSessionsForPreview()
          .map((session) => {'sessionIndex': session.sessionIndex, 'tituloSesion': session.tituloSesion, 'objetivosSesion': session.objetivosSesion, 'descripcionSesion': session.descripcionSesion, 'sessionSelections': session.sessionSelections})
          .toList(),
    };

    // 3. Navegar
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SdAPreviewPage(moduleData: moduleData, cycleData: cycleData, sdaData: sdaData),
      ),
    );
  }

  // Construye la lista de objetos SdASession con los datos actuales de la pantalla
  // Construye la lista de objetos SdASession con los datos actuales de la pantalla
  List<SdASession> _buildSessionsForPreview() {
    List<SdASession> sessions = [];
    for (int i = 0; i < _numeroSesiones; i++) {
      sessions.add(
        SdASession(
          sessionIndex: i,
          tituloSesion: _sessionTitleControllers[i].text.trim().isEmpty ? 'Sesión ${i + 1}' : _sessionTitleControllers[i].text.trim(),
          objetivosSesion: _sessionObjectivesControllers[i].text.trim(),
          descripcionSesion: _sessionControllers[i].text.trim(),
          sessionSelections: _sessionSelections[i],
          instruments: [], // Se llenan en la fase de evaluación
        ),
      );
    }
    return sessions;
  }

  Future<void> _vincularElementosSession(int sessionIndex) async {
    if (!_chatGPTService.validarApiKey()) {
      _mostrarError('API Key de ChatGPT no configurada');
      return;
    }

    // Validar que la sesión tenga contenido
    if (_sessionControllers[sessionIndex].text.trim().isEmpty) {
      _mostrarError('La sesión debe tener al menos una descripción');
      return;
    }

    _mostrarCargando('Vinculando elementos para sesión ${sessionIndex + 1}...');

    try {
      // 1. Obtener el contenido actual de la sesión
      final contenidoSesion = {
        'numero_sesion': sessionIndex + 1,
        'titulo': _sessionTitleControllers[sessionIndex].text.trim(),
        'objetivos': _sessionObjectivesControllers[sessionIndex].text.trim(),
        'descripcion': _sessionControllers[sessionIndex].text.trim(),
        'duracion': _duracionSesiones,
      };

      // 2. Obtener los elementos YA seleccionados para esta sesión
      final elementosDisponibles = _obtenerElementosSeleccionadosDeSesion(sessionIndex);

      if (elementosDisponibles.isEmpty) {
        _ocultarCargando();
        _mostrarError('No hay elementos curriculares seleccionados en esta sesión');
        return;
      }

      // 3. Llamar a ChatGPT para filtrar/vincular
      final elementosVinculados = await _chatGPTService.vincularElementosSesion(contenidoSesion: contenidoSesion, elementosDisponibles: elementosDisponibles);

      // 4. Aplicar la nueva selección refinada
      _aplicarElementosVinculadosASesion(sessionIndex, elementosVinculados);

      _ocultarCargando();
      _mostrarExito('Elementos vinculados correctamente a la sesión ${sessionIndex + 1}');
    } catch (e) {
      _ocultarCargando();
      _mostrarError('Error al vincular elementos: $e');
      debugPrint('Error en _vincularElementosSession: $e');
    }
  }

  /// Aplica los elementos vinculados por IA a la sesión
  void _aplicarElementosVinculadosASesion(int sessionIndex, Map<String, dynamic> elementosVinculados) {
    setState(() {
      // Primero limpiamos TODAS las selecciones de esta sesión
      _sessionSelections[sessionIndex] = {'orientaciones': {}, 'prospectiva': {}, 'ra': {}, 'ce': {}, 'bloques': {}, 'elementos': {}, 'objetivos': {}, 'competencias': {}, 'metodologias': {}, 'softskills': {}, 'ods': {}, 'metas': {}, 'retos': {}};

      // Orientaciones
      if (elementosVinculados.containsKey('orientaciones_pedagogicas')) {
        _sessionSelections[sessionIndex]['orientaciones']!['orientaciones'] = true;
      }

      // Prospectiva
      if (elementosVinculados.containsKey('prospectiva_profesional')) {
        _sessionSelections[sessionIndex]['prospectiva']!['prospectiva'] = true;
      }

      // RA/CE
      if (elementosVinculados.containsKey('grupo_ra_con_sus_ce')) {
        final raList = elementosVinculados['grupo_ra_con_sus_ce'] as List;
        for (var ra in raList) {
          final raId = ra['id_ra'].toString();
          _sessionSelections[sessionIndex]['ra']![raId] = true;

          // Marcar los CE de este RA
          for (var ce in (ra['criterios_evaluacion'] as List? ?? [])) {
            _sessionSelections[sessionIndex]['ce']![ce['id_ce'].toString()] = true;
          }
        }
      }

      // Contenidos
      if (elementosVinculados.containsKey('bloques_contenidos')) {
        final bloquesList = elementosVinculados['bloques_contenidos'] as List;
        for (var bloque in bloquesList) {
          final bloqueId = bloque['id_bloque'].toString();
          _sessionSelections[sessionIndex]['bloques']![bloqueId] = true;

          // Marcar los elementos de este bloque
          for (var elemento in (bloque['elementos_bloque'] as List? ?? [])) {
            _sessionSelections[sessionIndex]['elementos']![elemento['id_elemento'].toString()] = true;
          }
        }
      }

      // Objetivos generales
      if (elementosVinculados.containsKey('objetivos_generales_del_ciclo')) {
        final objetivosList = elementosVinculados['objetivos_generales_del_ciclo'] as List;
        for (var objetivo in objetivosList) {
          _sessionSelections[sessionIndex]['objetivos']![objetivo['id_objetivo_general'].toString()] = true;
        }
      }

      // Competencias
      if (elementosVinculados.containsKey('competencias_profesionales_personales_sociales_del_ciclo')) {
        final competenciasList = elementosVinculados['competencias_profesionales_personales_sociales_del_ciclo'] as List;
        for (var competencia in competenciasList) {
          _sessionSelections[sessionIndex]['competencias']![competencia['id_competencia'].toString()] = true;
        }
      }

      // Metodologías
      if (elementosVinculados.containsKey('metodologias')) {
        final metodologiasList = elementosVinculados['metodologias'] as List;
        for (var metodologia in metodologiasList) {
          _sessionSelections[sessionIndex]['metodologias']![metodologia['id_metodologia'].toString()] = true;
        }
      }

      // Softskills
      if (elementosVinculados.containsKey('softskills')) {
        final softskillsList = elementosVinculados['softskills'] as List;
        for (var categoria in softskillsList) {
          for (var item in (categoria['softskills_items'] as List? ?? [])) {
            _sessionSelections[sessionIndex]['softskills']![item['id_softskills_items'].toString()] = true;
          }
        }
      }

      // ODS
      if (elementosVinculados.containsKey('ods')) {
        final odsList = elementosVinculados['ods'] as List;
        for (var ods in odsList) {
          final odsId = ods['id_ods'].toString();
          _sessionSelections[sessionIndex]['ods']![odsId] = true;

          // Marcar las metas de este ODS
          for (var meta in (ods['metas'] as List? ?? [])) {
            _sessionSelections[sessionIndex]['metas']![meta['id_meta'].toString()] = true;
          }
        }
      }

      // Retos XXI
      if (elementosVinculados.containsKey('retos_siglo_xxi')) {
        final retosList = elementosVinculados['retos_siglo_xxi'] as List;
        for (var reto in retosList) {
          _sessionSelections[sessionIndex]['retos']![reto['id_reto'].toString()] = true;
        }
      }
    });
  }

  Future<void> _mejorarElementosSession(int sessionIndex) async {
  // 1. Validar API Key
  if (!_chatGPTService.validarApiKey()) {
    _mostrarError('API Key de ChatGPT no configurada');
    return;
  }
  
  // 2. Validar que la sesión tenga contenido
  if (_sessionControllers[sessionIndex].text.trim().isEmpty) {
    _mostrarError('La sesión debe tener una descripción para mejorar');
    return;
  }
  
  // 3. Validar que haya al menos una categoría marcada para IA
  final categoriasParaIA = _sessionButtonsMarkedForIA[sessionIndex];
  final hayCategoriasParaIA = categoriasParaIA.values.any((marked) => marked == true);
  
  if (!hayCategoriasParaIA) {
    _mostrarError('Marca al menos una categoría para IA (mantén pulsado el botón o usa "Seleccionar todo")');
    return;
  }
  
  // 4. 👇 NUEVO: Mostrar diálogo para obtener indicaciones del usuario
  final String? indicacionesUsuario = await _mostrarDialogoIndicacionesMejora(context);
  
  // Si el usuario cancela, salir
  if (indicacionesUsuario == null) {
    return;
  }
  
  _mostrarCargando('Mejorando sesión ${sessionIndex + 1} con IA...');
  
  try {
    // 5. Obtener elementos seleccionados FILTRADOS por categorías marcadas para IA
    final elementosSeleccionados = _obtenerElementosSeleccionadosParaIA(sessionIndex);
    
    if (elementosSeleccionados.isEmpty) {
      _ocultarCargando();
      _mostrarError('Las categorías marcadas para IA no tienen elementos seleccionados');
      return;
    }
    
    // 6. Preparar el contexto completo de la sesión
    final contextoSesion = {
      'numero_sesion': sessionIndex + 1,
      'titulo_actual': _sessionTitleControllers[sessionIndex].text.trim(),
      'objetivos_actuales': _sessionObjectivesControllers[sessionIndex].text.trim(),
      'descripcion_actual': _sessionControllers[sessionIndex].text.trim(),
      'duracion': _duracionSesiones,
    };
    
    // 7. 👇 MODIFICADO: Llamar al servicio de ChatGPT con las indicaciones del usuario
    final respuesta = await _chatGPTService.mejorarSesion(
      contextoSesion: contextoSesion,
      elementosSeleccionados: elementosSeleccionados,
      descripcionGeneralSdA: widget.descripcionSdA,
      indicacionesUsuario: indicacionesUsuario, // 👈 NUEVO parámetro
    );
    
    // 8. Aplicar las mejoras
    if (respuesta is Map<String, dynamic>) {
      setState(() {
        if (respuesta.containsKey('titulo') && respuesta['titulo'].toString().isNotEmpty) {
          _sessionTitleControllers[sessionIndex].text = respuesta['titulo'].toString();
        }
        
        if (respuesta.containsKey('objetivos') && respuesta['objetivos'].toString().isNotEmpty) {
          _sessionObjectivesControllers[sessionIndex].text = respuesta['objetivos'].toString();
        }
        
        if (respuesta.containsKey('descripcion') && respuesta['descripcion'].toString().isNotEmpty) {
          _sessionControllers[sessionIndex].text = respuesta['descripcion'].toString();
        }
      });
      
      _ocultarCargando();
      _mostrarExito('Sesión ${sessionIndex + 1} mejorada con éxito');
    } else {
      throw Exception('Respuesta inválida de ChatGPT');
    }
  } catch (e) {
    _ocultarCargando();
    _mostrarError('Error al mejorar sesión: $e');
    debugPrint('Error en _mejorarElementosSession: $e');
  }
}

  /// Obtiene elementos seleccionados SOLO de las categorías marcadas para IA
  Map<String, dynamic> _obtenerElementosSeleccionadosParaIA(int sessionIndex) {
    Map<String, dynamic> elementos = {};
    final data = _manager.moduleData;
    if (data == null) return elementos;

    final sessionSelections = _sessionSelections[sessionIndex];
    final marcadosParaIA = _sessionButtonsMarkedForIA[sessionIndex];

    // Orientaciones pedagógicas
    if (marcadosParaIA['orientaciones'] == true && sessionSelections['orientaciones']?['orientaciones'] == true) {
      elementos['orientaciones_pedagogicas'] = data['orientaciones_pedagogicas'];
    }

    // Prospectiva profesional
    if (marcadosParaIA['prospectiva'] == true && sessionSelections['prospectiva']?['prospectiva'] == true) {
      elementos['prospectiva_profesional'] = data['informacion_ciclo']['cf_prospectiva_descripcion'];
    }

    // RA/CE
    if (marcadosParaIA['ra_ce'] == true) {
      List<Map<String, dynamic>> raSeleccionados = [];
      final raList = data['grupo_ra_con_sus_ce'] as List? ?? [];
      for (var ra in raList) {
        String raId = ra['id_ra'].toString();
        if (sessionSelections['ra']?[raId] == true) {
          List<Map<String, dynamic>> ceSeleccionados = [];
          for (var ce in (ra['criterios_evaluacion'] as List? ?? [])) {
            if (sessionSelections['ce']?[ce['id_ce'].toString()] == true) {
              ceSeleccionados.add(ce);
            }
          }
          if (ceSeleccionados.isNotEmpty) {
            raSeleccionados.add({...ra, 'criterios_evaluacion': ceSeleccionados});
          }
        }
      }
      if (raSeleccionados.isNotEmpty) {
        elementos['grupo_ra_con_sus_ce'] = raSeleccionados;
      }
    }

    // Bloques de contenidos
    if (marcadosParaIA['contenidos'] == true) {
      List<Map<String, dynamic>> bloquesSeleccionados = [];
      final bloquesList = data['bloques_contenidos'] as List? ?? [];
      for (var bloque in bloquesList) {
        String bloqueId = bloque['id_bloque'].toString();
        if (sessionSelections['bloques']?[bloqueId] == true) {
          List<Map<String, dynamic>> elementosSeleccionados = [];
          for (var elemento in (bloque['elementos_bloque'] as List? ?? [])) {
            if (sessionSelections['elementos']?[elemento['id_elemento'].toString()] == true) {
              elementosSeleccionados.add(elemento);
            }
          }
          if (elementosSeleccionados.isNotEmpty) {
            bloquesSeleccionados.add({...bloque, 'elementos_bloque': elementosSeleccionados});
          }
        }
      }
      if (bloquesSeleccionados.isNotEmpty) {
        elementos['bloques_contenidos'] = bloquesSeleccionados;
      }
    }

    // Objetivos generales
    if (marcadosParaIA['objetivos'] == true) {
      List<Map<String, dynamic>> objetivosSeleccionados = [];
      final objetivosList = data['objetivos_generales_del_ciclo'] as List? ?? [];
      for (var objetivo in objetivosList) {
        if (sessionSelections['objetivos']?[objetivo['id_objetivo_general'].toString()] == true) {
          objetivosSeleccionados.add(objetivo);
        }
      }
      if (objetivosSeleccionados.isNotEmpty) {
        elementos['objetivos_generales_del_ciclo'] = objetivosSeleccionados;
      }
    }

    // Competencias profesionales
    if (marcadosParaIA['competencias'] == true) {
      List<Map<String, dynamic>> competenciasSeleccionadas = [];
      final competenciasList = data['competencias_profesionales_personales_sociales_del_ciclo'] as List? ?? [];
      for (var competencia in competenciasList) {
        if (sessionSelections['competencias']?[competencia['id_competencia'].toString()] == true) {
          competenciasSeleccionadas.add(competencia);
        }
      }
      if (competenciasSeleccionadas.isNotEmpty) {
        elementos['competencias_profesionales_personales_sociales_del_ciclo'] = competenciasSeleccionadas;
      }
    }

    // Metodologías
    if (marcadosParaIA['metodologias'] == true) {
      List<Map<String, dynamic>> metodologiasSeleccionadas = [];
      final metodologiasList = data['metodologias'] as List? ?? [];
      for (var metodologia in metodologiasList) {
        if (sessionSelections['metodologias']?[metodologia['id_metodologia'].toString()] == true) {
          metodologiasSeleccionadas.add(metodologia);
        }
      }
      if (metodologiasSeleccionadas.isNotEmpty) {
        elementos['metodologias'] = metodologiasSeleccionadas;
      }
    }

    // Softskills
    if (marcadosParaIA['softskills'] == true) {
      List<Map<String, dynamic>> softskillsSeleccionadas = [];
      final softskillsList = data['softskills'] as List? ?? [];
      for (var categoria in softskillsList) {
        List<Map<String, dynamic>> itemsSeleccionados = [];
        for (var item in (categoria['softskills_items'] as List? ?? [])) {
          if (sessionSelections['softskills']?[item['id_softskills_items'].toString()] == true) {
            itemsSeleccionados.add(item);
          }
        }
        if (itemsSeleccionados.isNotEmpty) {
          softskillsSeleccionadas.add({...categoria, 'softskills_items': itemsSeleccionados});
        }
      }
      if (softskillsSeleccionadas.isNotEmpty) {
        elementos['softskills'] = softskillsSeleccionadas;
      }
    }

    // ODS
    if (marcadosParaIA['ods'] == true) {
      List<Map<String, dynamic>> odsSeleccionados = [];
      final odsList = data['ods'] as List? ?? [];
      for (var ods in odsList) {
        if (sessionSelections['ods']?[ods['id_ods'].toString()] == true) {
          List<Map<String, dynamic>> metasSeleccionadas = [];
          for (var meta in (ods['metas'] as List? ?? [])) {
            if (sessionSelections['metas']?[meta['id_meta'].toString()] == true) {
              metasSeleccionadas.add(meta);
            }
          }
          if (metasSeleccionadas.isNotEmpty) {
            odsSeleccionados.add({...ods, 'metas': metasSeleccionadas});
          }
        }
      }
      if (odsSeleccionados.isNotEmpty) {
        elementos['ods'] = odsSeleccionados;
      }
    }

    // Retos del siglo XXI
    if (marcadosParaIA['retos'] == true) {
      List<Map<String, dynamic>> retosSeleccionados = [];
      final retosList = data['retos_siglo_xxi'] as List? ?? [];
      for (var reto in retosList) {
        if (sessionSelections['retos']?[reto['id_reto'].toString()] == true) {
          retosSeleccionados.add(reto);
        }
      }
      if (retosSeleccionados.isNotEmpty) {
        elementos['retos_siglo_xxi'] = retosSeleccionados;
      }
    }

    return elementos;
  }

  /// Obtiene los elementos curriculares seleccionados específicos de UNA sesión
  Map<String, dynamic> _obtenerElementosSeleccionadosDeSesion(int sessionIndex) {
    Map<String, dynamic> elementos = {};
    final data = _manager.moduleData;
    if (data == null) return elementos;

    final sessionSelections = _sessionSelections[sessionIndex];

    // Orientaciones pedagógicas
    if (sessionSelections['orientaciones']?['orientaciones'] == true) {
      elementos['orientaciones_pedagogicas'] = data['orientaciones_pedagogicas'];
    }

    // Prospectiva profesional
    if (sessionSelections['prospectiva']?['prospectiva'] == true) {
      elementos['prospectiva_profesional'] = data['informacion_ciclo']['cf_prospectiva_descripcion'];
    }

    // RA/CE
    List<Map<String, dynamic>> raSeleccionados = [];
    final raList = data['grupo_ra_con_sus_ce'] as List? ?? [];
    for (var ra in raList) {
      String raId = ra['id_ra'].toString();
      if (sessionSelections['ra']?[raId] == true) {
        List<Map<String, dynamic>> ceSeleccionados = [];
        for (var ce in (ra['criterios_evaluacion'] as List? ?? [])) {
          if (sessionSelections['ce']?[ce['id_ce'].toString()] == true) {
            ceSeleccionados.add(ce);
          }
        }
        if (ceSeleccionados.isNotEmpty) {
          raSeleccionados.add({...ra, 'criterios_evaluacion': ceSeleccionados});
        }
      }
    }
    if (raSeleccionados.isNotEmpty) {
      elementos['grupo_ra_con_sus_ce'] = raSeleccionados;
    }

    // Bloques de contenidos
    List<Map<String, dynamic>> bloquesSeleccionados = [];
    final bloquesList = data['bloques_contenidos'] as List? ?? [];
    for (var bloque in bloquesList) {
      String bloqueId = bloque['id_bloque'].toString();
      if (sessionSelections['bloques']?[bloqueId] == true) {
        List<Map<String, dynamic>> elementosSeleccionados = [];
        for (var elemento in (bloque['elementos_bloque'] as List? ?? [])) {
          if (sessionSelections['elementos']?[elemento['id_elemento'].toString()] == true) {
            elementosSeleccionados.add(elemento);
          }
        }
        if (elementosSeleccionados.isNotEmpty) {
          bloquesSeleccionados.add({...bloque, 'elementos_bloque': elementosSeleccionados});
        }
      }
    }
    if (bloquesSeleccionados.isNotEmpty) {
      elementos['bloques_contenidos'] = bloquesSeleccionados;
    }

    // Objetivos generales
    List<Map<String, dynamic>> objetivosSeleccionados = [];
    final objetivosList = data['objetivos_generales_del_ciclo'] as List? ?? [];
    for (var objetivo in objetivosList) {
      if (sessionSelections['objetivos']?[objetivo['id_objetivo_general'].toString()] == true) {
        objetivosSeleccionados.add(objetivo);
      }
    }
    if (objetivosSeleccionados.isNotEmpty) {
      elementos['objetivos_generales_del_ciclo'] = objetivosSeleccionados;
    }

    // Competencias profesionales
    List<Map<String, dynamic>> competenciasSeleccionadas = [];
    final competenciasList = data['competencias_profesionales_personales_sociales_del_ciclo'] as List? ?? [];
    for (var competencia in competenciasList) {
      if (sessionSelections['competencias']?[competencia['id_competencia'].toString()] == true) {
        competenciasSeleccionadas.add(competencia);
      }
    }
    if (competenciasSeleccionadas.isNotEmpty) {
      elementos['competencias_profesionales_personales_sociales_del_ciclo'] = competenciasSeleccionadas;
    }

    // Metodologías
    List<Map<String, dynamic>> metodologiasSeleccionadas = [];
    final metodologiasList = data['metodologias'] as List? ?? [];
    for (var metodologia in metodologiasList) {
      if (sessionSelections['metodologias']?[metodologia['id_metodologia'].toString()] == true) {
        metodologiasSeleccionadas.add(metodologia);
      }
    }
    if (metodologiasSeleccionadas.isNotEmpty) {
      elementos['metodologias'] = metodologiasSeleccionadas;
    }

    // Softskills
    List<Map<String, dynamic>> softskillsSeleccionadas = [];
    final softskillsList = data['softskills'] as List? ?? [];
    for (var categoria in softskillsList) {
      List<Map<String, dynamic>> itemsSeleccionados = [];
      for (var item in (categoria['softskills_items'] as List? ?? [])) {
        if (sessionSelections['softskills']?[item['id_softskills_items'].toString()] == true) {
          itemsSeleccionados.add(item);
        }
      }
      if (itemsSeleccionados.isNotEmpty) {
        softskillsSeleccionadas.add({...categoria, 'softskills_items': itemsSeleccionados});
      }
    }
    if (softskillsSeleccionadas.isNotEmpty) {
      elementos['softskills'] = softskillsSeleccionadas;
    }

    // ODS
    List<Map<String, dynamic>> odsSeleccionados = [];
    final odsList = data['ods'] as List? ?? [];
    for (var ods in odsList) {
      if (sessionSelections['ods']?[ods['id_ods'].toString()] == true) {
        List<Map<String, dynamic>> metasSeleccionadas = [];
        for (var meta in (ods['metas'] as List? ?? [])) {
          if (sessionSelections['metas']?[meta['id_meta'].toString()] == true) {
            metasSeleccionadas.add(meta);
          }
        }
        if (metasSeleccionadas.isNotEmpty) {
          odsSeleccionados.add({...ods, 'metas': metasSeleccionadas});
        }
      }
    }
    if (odsSeleccionados.isNotEmpty) {
      elementos['ods'] = odsSeleccionados;
    }

    // Retos del siglo XXI
    List<Map<String, dynamic>> retosSeleccionados = [];
    final retosList = data['retos_siglo_xxi'] as List? ?? [];
    for (var reto in retosList) {
      if (sessionSelections['retos']?[reto['id_reto'].toString()] == true) {
        retosSeleccionados.add(reto);
      }
    }
    if (retosSeleccionados.isNotEmpty) {
      elementos['retos_siglo_xxi'] = retosSeleccionados;
    }

    return elementos;
  }

  // --- NAVEGACIÓN Y UTILIDADES ---
  // Retorna true si se guardó correctamente, false si falló
  Future<bool> _guardarSesiones() async {
    // Evitar guardar si ya se está guardando
    if (_isSaving) return false;

    setState(() {
      _isSaving = true;
    });
    _mostrarCargando('Guardando sesiones...');

    try {
      // 1. Construir el payload.
      // Aquí aplicamos la lógica: Si existe ID local, se envía (Update). Si no, null (Insert).
      final List<Map<String, dynamic>> sesionesPayload = [];

      for (int i = 0; i < _numeroSesiones; i++) {
        int? idSesionExistente;
        // Verificamos si ya tenemos un ID para esta posición
        if (i < _sessionDbIds.length) {
          idSesionExistente = _sessionDbIds[i];
        }

        sesionesPayload.add({
          'id_sesion': idSesionExistente, // CLAVE: El servidor decide INSERT o UPDATE basado en esto
          'sesion_numero_sesion': i + 1,
          'sesion_titulo': _sessionTitleControllers[i].text.trim(),
          'sesion_objetivos': _sessionObjectivesControllers[i].text.trim(),
          'sesion_descripcion': _sessionControllers[i].text.trim(),
        });
      }

      final payload = {'sesiones': sesionesPayload};

      // 2. Enviar al endpoint (POST)
      final request = ApiRequest(endpoint: ApiEndpoints.saveSessionsForSituation, pathParams: {'idSda': widget.sdaId.toString()}, data: payload);

      final response = await _apiService.post<Map<String, dynamic>>(request);

      if (!mounted) return false;
      _ocultarCargando();

      // 3. Manejar respuesta usando el modelo
      if (response.isSuccess && response.data != null) {
        try {
          // Parsear respuesta usando el modelo
          final sessionSaveResponse = SessionSaveResponse.fromJson(response.data!);

          if (sessionSaveResponse.isSuccess) {
            setState(() {
              // Sincronizar IDs: Actualizamos nuestra lista local con los IDs que devuelve el servidor.
              // Esto es crucial para que la PRÓXIMA vez que se pulse guardar, sea un UPDATE.

              // Asegurar tamaño de lista
              if (_sessionDbIds.length < _numeroSesiones) {
                _sessionDbIds = List<int?>.filled(_numeroSesiones, null, growable: true);
              }

              // Mapear las sesiones guardadas por orden (el servidor devuelve en el mismo orden que se envió)
              for (int i = 0; i < sessionSaveResponse.data.length && i < _sessionDbIds.length; i++) {
                _sessionDbIds[i] = sessionSaveResponse.data[i].idSesion;
              }
            });

            _mostrarExito(sessionSaveResponse.message.isNotEmpty ? sessionSaveResponse.message : 'Sesiones guardadas correctamente');
            return true; // ÉXITO
          } else {
            _mostrarError('Error del servidor: ${sessionSaveResponse.message}');
            return false; // FALLO API
          }
        } catch (e) {
          _mostrarError('Error al procesar respuesta del servidor: $e');
          return false; // FALLO PARSING
        }
      } else {
        _mostrarError(response.message ?? 'Error al guardar sesiones');
        return false; // FALLO API
      }
    } catch (e) {
      if (!mounted) return false;
      _ocultarCargando();
      _mostrarError('Error de conexión: $e');
      return false; // FALLO EXCEPCIÓN
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // Utilidades básicas
  void _copiarTexto(String t) => Clipboard.setData(ClipboardData(text: t));
  void _mostrarError(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), backgroundColor: Colors.red));
  void _mostrarExito(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), backgroundColor: Colors.green));
  void _mostrarCargando(String m) => showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );
  void _ocultarCargando() => Navigator.pop(context);

  void _mostrarDescripcionPopup() => _fullScreen(_descripcionController, 'Descripción SdA');
  void _mostrarSesionFullScreen(int i) => _fullScreen(_sessionControllers[i], 'Sesión ${i + 1}');
  void _mostrarObjetivosFullScreen(int i) => _fullScreen(_sessionObjectivesControllers[i], 'Objetivos ${i + 1}');

  void _fullScreen(TextEditingController ctrl, String title) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(
            title: Text(title),
            leading: IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(controller: ctrl, maxLines: null, expands: true),
          ),
        ),
      ),
    );
  }

  void _contenidoSession(int i) => Navigator.push(context, MaterialPageRoute(builder: (_) => const ContenidoPage()));

  Future<void> _activitiesSession(int sessionIndex) async {
    // 1. GUARDAR PRIMERO
    // Asegura que la sesión tenga ID en base de datos antes de añadir actividades.
    bool guardadoExitoso = await _guardarSesiones();

    // Si falló el guardado, no navegamos
    if (!guardadoExitoso) return;

    if (!mounted) return;

    // 2. Verificación de seguridad post-guardado
    if (sessionIndex >= _sessionDbIds.length || _sessionDbIds[sessionIndex] == null) {
      _mostrarError('Error: No se pudo recuperar el ID de la sesión tras guardar.');
      return;
    }

    final sessionId = _sessionDbIds[sessionIndex]!;

    // 3. NAVEGAR
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            SdAActivitiesPage(sessionIndex: sessionIndex, sessionId: sessionId, sessionDescription: _sessionControllers[sessionIndex].text, generalDescription: widget.descripcionSdA, sessionSelections: _sessionSelections[sessionIndex]),
      ),
    );
  }

  /// Muestra diálogo para que el usuario añada indicaciones opcionales para la mejora
Future<String?> _mostrarDialogoIndicacionesMejora(BuildContext context) async {
  _mejoraIndicacionesController.clear();
  
  return showDialog<String>(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.6,
          constraints: BoxConstraints(
            maxWidth: 600,
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header (fijo)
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
                    Icon(Icons.psychology, color: AppTheme.primaryColor, size: 28),
                    const SizedBox(width: AppTheme.spacingS),
                    Expanded(
                      child: Text(
                        'Mejorar Sesión con IA',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Body (scrolleable)
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTheme.spacingL),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'La IA mejorará el título, objetivos y descripción de la sesión basándose en los elementos curriculares marcados.',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      const SizedBox(height: AppTheme.spacingL),
                      
                      const Text(
                        'Indicaciones adicionales (opcional):',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: AppTheme.spacingS),
                      TextField(
                        controller: _mejoraIndicacionesController,
                        decoration: InputDecoration(
                          hintText: 'Ej: Enfócate en metodologías activas, Usa lenguaje técnico, Incluye ejemplos prácticos...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                        maxLines: 4,
                        autofocus: true,
                      ),
                      const SizedBox(height: AppTheme.spacingS),
                      const Text(
                        'Tip: Puedes dejar este campo vacío para una mejora estándar.',
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingL),
                      
                      // Botones
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(null),
                            child: const Text('Cancelar'),
                          ),
                          const SizedBox(width: AppTheme.spacingS),
                          ElevatedButton.icon(
                            onPressed: () {
                              final indicaciones = _mejoraIndicacionesController.text.trim();
                              Navigator.of(context).pop(indicaciones);
                            },
                            icon: const Icon(Icons.send, size: 18),
                            label: const Text('Enviar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
}
