import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:thinkeducation/pages/SdA/sda_preview_page.dart';
import 'package:thinkeducation/pages/main/account_singleton.dart';
import 'package:thinkeducation/services/api/api_models.dart';
import 'package:thinkeducation/services/api/api_service.dart';
import 'package:thinkeducation/services/api/endpoints.dart';
import 'package:thinkeducation/services/api_chat_gpt_library.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import '../../models/sda_detail_completed.dart';
import 'curricular_manager_singleton.dart';

class SdAResumePage extends StatefulWidget {
  final int sdaId;
  final String moduleId;
  final String cycleId;
  final String descripcionSdA;
  final Map<String, dynamic> moduleData;
  final Map<String, bool> selectedOrientaciones;
  final Map<String, bool> selectedProspectiva;
  final Map<String, bool> selectedRA;
  final Map<String, bool> selectedCE;
  final Map<String, bool> selectedBloques;
  final Map<String, bool> selectedElementos;
  final Map<String, bool> selectedObjetivos;
  final Map<String, bool> selectedCompetencias;
  final Map<String, bool> selectedMetodologias;
  final Map<String, bool> selectedSoftskills;
  final Map<String, bool> selectedODS;
  final Map<String, bool> selectedMetas;
  final Map<String, bool> selectedRetos;

  const SdAResumePage({
    super.key,
    required this.sdaId,
    required this.moduleId,
    required this.cycleId,
    required this.descripcionSdA,
    required this.moduleData,
    required this.selectedOrientaciones,
    required this.selectedProspectiva,
    required this.selectedRA,
    required this.selectedCE,
    required this.selectedBloques,
    required this.selectedElementos,
    required this.selectedObjetivos,
    required this.selectedCompetencias,
    required this.selectedMetodologias,
    required this.selectedSoftskills,
    required this.selectedODS,
    required this.selectedMetas,
    required this.selectedRetos,
  });

  @override
  State<SdAResumePage> createState() => _SdAResumePageState();
}

class _SdAResumePageState extends State<SdAResumePage> {
  final ApiService _apiService = ApiService();
  final CurricularManager _curricularManager = CurricularManager();
  Map<String, dynamic>? _sdaDetailData;
  SdADetailCompleted? _sdaDetailCompleted;
  bool _isLoading = true;
  String? _error;

  AccountSingleton _accountSingleton = AccountSingleton();

  // Controladores para los nuevos campos
  final TextEditingController _objetivosSdAController = TextEditingController();
  final TextEditingController _justificacionController = TextEditingController();
  final TextEditingController _contextoVidaCotidianaController = TextEditingController();
  final TextEditingController _centroInteresController = TextEditingController();
  final TextEditingController _retoDesafioController = TextEditingController();
  final TextEditingController _productoFinalController = TextEditingController();
  final TextEditingController _sdaNumeroController = TextEditingController();
  String _trimestreSeleccionado = '1º';
  final List<String> _opcionesTrimestre = const ['1º', '2º', '3º'];

  // Controlador para descripción SdA
  final TextEditingController _descripcionController = TextEditingController();

  // Estados locales para funcionalidad ON/OFF
  final Map<String, bool> _includeInSessions = {
    'orientaciones': true,
    'prospectiva': true,
    'ra_ce': true,
    'contenidos': true,
    'objetivos': true,
    'competencias': true,
    'metodologias': true,
    'softskills': true,
    'ods': true,
    'retos': true,
    'sesiones': true,
  };

  final Map<String, bool> _camposParaIA = {'objetivos_sda': true, 'justificacion': true, 'contexto_vida': true, 'centro_interes': true, 'reto_desafio': true, 'producto_final': true};
  final TextEditingController _mejoraIndicacionesController = TextEditingController();
  // Variables para selections de categorías (necesarias para _hasSelections)
  late Map<String, bool> _selectedOrientaciones;
  late Map<String, bool> _selectedProspectiva;
  late Map<String, bool> _selectedRA;
  late Map<String, bool> _selectedCE;
  late Map<String, bool> _selectedBloques;
  late Map<String, bool> _selectedElementos;
  late Map<String, bool> _selectedObjetivos;
  late Map<String, bool> _selectedCompetencias;
  late Map<String, bool> _selectedMetodologias;
  late Map<String, bool> _selectedSoftskills;
  late Map<String, bool> _selectedODS;
  late Map<String, bool> _selectedMetas;
  late Map<String, bool> _selectedRetos;

  @override
  void initState() {
    super.initState();
    _inicializarSelecciones();
    _apiService.initialize(environment: 'development');
    _sdaNumeroController.text = '';
    _trimestreSeleccionado = '1º';

    // Programar la sincronización después del primer build para evitar el error de setState durante build
    Future.microtask(() {
      if (mounted) {
        _syncWithCurricularManager();
      }
    });

    _loadSdADetail();
  }

  void _inicializarSelecciones() {
    // Inicializar con los datos recibidos por parámetros desde sda_sessions_page
    _selectedOrientaciones = Map.from(widget.selectedOrientaciones);
    _selectedProspectiva = Map.from(widget.selectedProspectiva);
    _selectedRA = Map.from(widget.selectedRA);
    _selectedCE = Map.from(widget.selectedCE);
    _selectedBloques = Map.from(widget.selectedBloques);
    _selectedElementos = Map.from(widget.selectedElementos);
    _selectedObjetivos = Map.from(widget.selectedObjetivos);
    _selectedCompetencias = Map.from(widget.selectedCompetencias);
    _selectedMetodologias = Map.from(widget.selectedMetodologias);
    _selectedSoftskills = Map.from(widget.selectedSoftskills);
    _selectedODS = Map.from(widget.selectedODS);
    _selectedMetas = Map.from(widget.selectedMetas);
    _selectedRetos = Map.from(widget.selectedRetos);
  }

  void _syncWithCurricularManager() {
    try {
      // Verificar que el widget siga montado antes de proceder
      if (!mounted) return;

      // Primero configurar el curricular manager con los datos del módulo
      _curricularManager.setModuleData(widget.moduleData);

      // Luego sincronizar las selecciones actuales
      _curricularManager.selectedOrientaciones.clear();
      _curricularManager.selectedOrientaciones.addAll(_selectedOrientaciones);

      _curricularManager.selectedProspectiva.clear();
      _curricularManager.selectedProspectiva.addAll(_selectedProspectiva);

      _curricularManager.selectedRA.clear();
      _curricularManager.selectedRA.addAll(_selectedRA);

      _curricularManager.selectedCE.clear();
      _curricularManager.selectedCE.addAll(_selectedCE);

      _curricularManager.selectedBloques.clear();
      _curricularManager.selectedBloques.addAll(_selectedBloques);

      _curricularManager.selectedElementos.clear();
      _curricularManager.selectedElementos.addAll(_selectedElementos);

      _curricularManager.selectedObjetivos.clear();
      _curricularManager.selectedObjetivos.addAll(_selectedObjetivos);

      _curricularManager.selectedCompetencias.clear();
      _curricularManager.selectedCompetencias.addAll(_selectedCompetencias);

      _curricularManager.selectedMetodologias.clear();
      _curricularManager.selectedMetodologias.addAll(_selectedMetodologias);

      _curricularManager.selectedSoftskills.clear();
      _curricularManager.selectedSoftskills.addAll(_selectedSoftskills);

      _curricularManager.selectedODS.clear();
      _curricularManager.selectedODS.addAll(_selectedODS);

      _curricularManager.selectedMetas.clear();
      _curricularManager.selectedMetas.addAll(_selectedMetas);

      _curricularManager.selectedRetos.clear();
      _curricularManager.selectedRetos.addAll(_selectedRetos);

      // Configurar los estados de inclusión para sesiones
      for (String category in _includeInSessions.keys) {
        _curricularManager.includeInVincular[category] = _includeInSessions[category] ?? false;
      }
    } catch (e) {
      print('Error en sincronización con CurricularManager: $e');
    }
  }

  @override
  void dispose() {
    _mejoraIndicacionesController.dispose();
    _objetivosSdAController.dispose();
    _justificacionController.dispose();
    _contextoVidaCotidianaController.dispose();
    _centroInteresController.dispose();
    _retoDesafioController.dispose();
    _productoFinalController.dispose();
    _descripcionController.dispose();
    _sdaNumeroController.dispose();
    super.dispose();
  }

  Future<void> _loadSdADetail() async {
    try {
      if (mounted) {
        setState(() {
          _isLoading = true;
          _error = null;
        });
      }

      // Usar el endpoint correcto para obtener detalles completos de la SdA
      final endpoint = ApiEndpoints.replacePathParams(ApiEndpoints.sdaDetailCompleted, {'id_sda': widget.sdaId.toString()});

      final request = ApiRequest(endpoint: endpoint);

      final response = await _apiService.get<Map<String, dynamic>>(request);

      if (response.isSuccess && response.data != null) {
        // Parsear respuesta usando el modelo SdADetailCompleted
        _sdaDetailCompleted = SdADetailCompleted.fromJson(response.data!);

        if (mounted) {
          setState(() {
            _sdaDetailData = response.data;
            _isLoading = false;
          });

          _populateFieldsFromExistingData();
        }
      } else {
        throw Exception(response.message ?? 'Error al cargar los datos de la SdA');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _populateFieldsFromExistingData() {
    if (_sdaDetailCompleted == null) return;

    final situacion = _sdaDetailCompleted!.data.situacionAprendizaje;

    // Poblar Número de SdA
    if (situacion.sdaNumero != null && situacion.sdaNumero! > 0) {
      _sdaNumeroController.text = situacion.sdaNumero.toString();
    }

    // Poblar Temporalización/Trimestre
    if (situacion.sdaTemporalizacion != null && situacion.sdaTemporalizacion!.isNotEmpty) {
      // Extraer el número del trimestre (ej: "1º trimestre" → "1º")
      final temp = situacion.sdaTemporalizacion!.toLowerCase();
      if (temp.contains('1')) {
        _trimestreSeleccionado = '1º';
      } else if (temp.contains('2')) {
        _trimestreSeleccionado = '2º';
      } else if (temp.contains('3')) {
        _trimestreSeleccionado = '3º';
      }
    }

    // Poblar Objetivos de la SdA
    if (situacion.sdaObjetivos != null && situacion.sdaObjetivos!.isNotEmpty) {
      _objetivosSdAController.text = situacion.sdaObjetivos!;
    }

    // Poblar Justificación
    if (situacion.sdaContextoJustificacion != null && situacion.sdaContextoJustificacion!.isNotEmpty) {
      _justificacionController.text = situacion.sdaContextoJustificacion!;
    }

    // Poblar Contexto de Vida Cotidiana
    if (situacion.sdaContextoVidaCotidiana != null && situacion.sdaContextoVidaCotidiana!.isNotEmpty) {
      _contextoVidaCotidianaController.text = situacion.sdaContextoVidaCotidiana!;
    }

    // Poblar Centro de Interés
    if (situacion.sdaCentroInteres != null && situacion.sdaCentroInteres!.isNotEmpty) {
      _centroInteresController.text = situacion.sdaCentroInteres!;
    }

    // Poblar Reto/Desafío
    if (situacion.sdaRetoDesafio != null && situacion.sdaRetoDesafio!.isNotEmpty) {
      _retoDesafioController.text = situacion.sdaRetoDesafio!;
    }

    // Poblar Producto Final
    if (situacion.sdaProductoFinal != null && situacion.sdaProductoFinal!.isNotEmpty) {
      _productoFinalController.text = situacion.sdaProductoFinal!;
    }

    // Actualizar UI
    if (mounted) {
      setState(() {});
    }

    print('✅ Campos poblados desde datos existentes de la SdA');
  }

  void _mostrarError(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje), backgroundColor: Colors.red));
  }

  void _mostrarExito(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje), backgroundColor: AppTheme.successColor));
  }

  void _mostrarCargando(String mensaje) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 20),
              Expanded(child: Text(mensaje)),
            ],
          ),
        );
      },
    );
  }

  void _ocultarCargando() {
    Navigator.of(context, rootNavigator: true).pop();
  }

  // Métodos para los botones (copiados de sda_sessions_page.dart)

  Widget _buildMenuButtonsGrid(ThemeData theme) {
    final buttons = [
      {'icon': Icons.view_agenda, 'label': 'Sesiones', 'category': 'sesiones'},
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
        final hasSelections = _hasSelections(button['category'] as String);

        return _buildMenuButton(context, button['icon'] as IconData, button['label'] as String, button['category'] as String, hasSelections ? AppTheme.successColor : Colors.grey);
      },
    );
  }

  Widget _buildMenuButton(BuildContext context, IconData icon, String label, String category, Color accentColor) {
    final theme = Theme.of(context);
    final isIncluded = _includeInSessions[category] ?? true;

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
                // Icono principal
                Icon(icon, size: 24, color: accentColor),
                const SizedBox(height: AppTheme.spacingXS),

                // Título del botón
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(color: accentColor, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),

                // Indicador de inclusión en sesiones
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _includeInSessions[category] = !isIncluded;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isIncluded ? Colors.green.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: isIncluded ? Colors.green : Colors.grey, width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(isIncluded ? Icons.link : Icons.link_off, size: 10, color: isIncluded ? Colors.green : Colors.grey),
                            const SizedBox(width: 2),
                            Text(
                              isIncluded ? 'ON' : 'OFF',
                              style: theme.textTheme.bodySmall?.copyWith(fontSize: 9, fontWeight: FontWeight.w600, color: isIncluded ? Colors.green : Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _hasSelections(String category) {
    switch (category) {
      case 'sesiones':
        return _sdaDetailCompleted?.data.situacionAprendizaje.sesiones.isNotEmpty ?? false;
      case 'orientaciones':
        return _selectedOrientaciones.values.any((selected) => selected);
      case 'prospectiva':
        return _selectedProspectiva.values.any((selected) => selected);
      case 'ra_ce':
        return _selectedRA.values.any((selected) => selected) || _selectedCE.values.any((selected) => selected);
      case 'contenidos':
        return _selectedBloques.values.any((selected) => selected) || _selectedElementos.values.any((selected) => selected);
      case 'objetivos':
        return _selectedObjetivos.values.any((selected) => selected);
      case 'competencias':
        return _selectedCompetencias.values.any((selected) => selected);
      case 'metodologias':
        return _selectedMetodologias.values.any((selected) => selected);
      case 'softskills':
        return _selectedSoftskills.values.any((selected) => selected);
      case 'ods':
        return _selectedODS.values.any((selected) => selected) || _selectedMetas.values.any((selected) => selected);
      case 'retos':
        return _selectedRetos.values.any((selected) => selected);
      default:
        return false;
    }
  }

  void _showCategoryDialog(String category, String title) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          height: MediaQuery.of(context).size.height * 0.8,
          constraints: const BoxConstraints(maxWidth: 1000, maxHeight: 700),
          child: StatefulBuilder(
            builder: (context, setDialogState) {
              return _buildCategoryContent(category, title, setDialogState);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryContent(String category, String title, StateSetter setDialogState) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Header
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
        // Content
        Expanded(
          child: Padding(padding: const EdgeInsets.all(AppTheme.spacingM), child: _buildCategoryItems(category, setDialogState)),
        ),
      ],
    );
  }

  Widget _buildCategoryItems(String category, StateSetter setDialogState) {
    switch (category) {
      case 'sesiones':
        return _buildSesionesItems(setDialogState);
      case 'orientaciones':
        return _buildOrientacionesItems(setDialogState);
      case 'prospectiva':
        return _buildProspectivaItems(setDialogState);
      case 'ra_ce':
        return _buildRACEItems(setDialogState);
      case 'contenidos':
        return _buildContenidosItems(setDialogState);
      case 'objetivos':
        return _buildObjetivosItems(setDialogState);
      case 'competencias':
        return _buildCompetenciasItems(setDialogState);
      case 'metodologias':
        return _buildMetodologiasItems(setDialogState);
      case 'softskills':
        return _buildSoftskillsItems(setDialogState);
      case 'ods':
        return _buildODSItems(setDialogState);
      case 'retos':
        return _buildRetosItems(setDialogState);
      default:
        return const Center(child: Text('Contenido no disponible'));
    }
  }
  
  // 2. Implementar el método _buildSesionesItems
  Widget _buildSesionesItems(StateSetter setDialogState) {
    // Obtener sesiones desde _sdaDetailCompleted
    final sesiones = _sdaDetailCompleted?.data.situacionAprendizaje.sesiones ?? [];

    if (sesiones.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.info_outline, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No hay sesiones disponibles', style: TextStyle(fontSize: 16, color: Colors.grey)),
            SizedBox(height: 8),
            Text('Las sesiones se generarán automáticamente', style: TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: sesiones.length,
      itemBuilder: (context, index) {
        final sesion = sesiones[index];
        final actividades = sesion.actividades;

        return Card(
          margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
          elevation: 2,
          child: ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.primaryColor,
              child: Text(
                '${index + 1}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(sesion.sesionTitulo ?? 'Sesión ${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                if (sesion.sesionObjetivos != null && sesion.sesionObjetivos!.isNotEmpty)
                  Text(
                    '🎯 ${sesion.sesionObjetivos}',
                    style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.schedule, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      '50 min', //sesion.sesionDuracion ?? '50 min',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(width: 12),
                    Icon(Icons.assignment, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text('${actividades.length} actividad${actividades.length != 1 ? 'es' : ''}', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  ],
                ),
              ],
            ),
            children: [
              // Descripción de la sesión
              if (sesion.sesionDescripcion != null && sesion.sesionDescripcion!.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppTheme.spacingM),
                  color: Colors.grey[100],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Descripción:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 4),
                      Text(sesion.sesionDescripcion!, style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                ),

              // Actividades de la sesión
              //if (actividades.isNotEmpty)
              //  Padding(
              //    padding: const EdgeInsets.all(AppTheme.spacingM),
              //    child: Column(
              //      crossAxisAlignment: CrossAxisAlignment.start,
              //      children: [
              //        const Text('Actividades:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              //        const SizedBox(height: AppTheme.spacingS),
              //        ...actividades.asMap().entries.map((entry) {
              //          final actIndex = entry.key;
              //          final actividad = entry.value;
//
              //          return _buildActividadCard(actividad, actIndex + 1);
              //        }).toList(),
              //      ],
              //    ),
              //  ),
            ],
          ),
        );
      },
    );
  }

  // 3. Método auxiliar para construir cada tarjeta de actividad
  Widget _buildActividadCard(dynamic actividad, int numero) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
      color: Colors.blue[50],
      child: ExpansionTile(
        leading: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(color: AppTheme.accentColor, borderRadius: BorderRadius.circular(6)),
          child: Center(
            child: Text(
              'A$numero',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ),
        title: Text(actividad.actividadTitulo ?? 'Actividad $numero', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        //subtitle: actividad.actividadDuracion != null
        //    ? Row(
        //        children: [
        //          Icon(Icons.timer, size: 12, color: Colors.grey[600]),
        //          const SizedBox(width: 4),
        //          Text(actividad.actividadDuracion!, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
        //        ],
        //      )
        //    : null,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Descripción
                if (actividad.actividadDescripcion != null && actividad.actividadDescripcion!.isNotEmpty) ...[
                  const Text('Descripción:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(actividad.actividadDescripcion!, style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: AppTheme.spacingS),
                ],

                // Desarrollo
                if (actividad.actividadDesarrollo != null && actividad.actividadDesarrollo!.isNotEmpty) ...[
                  const Text('Desarrollo:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(actividad.actividadDesarrollo!, style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: AppTheme.spacingS),
                ],

                // Espacio/Agrupamiento/Recursos en fila
                Row(
                  children: [
                    if (actividad.actividadEspacio != null) ...[
                      Icon(Icons.location_on, size: 14, color: Colors.grey[700]),
                      const SizedBox(width: 4),
                      Text(actividad.actividadEspacio!, style: TextStyle(fontSize: 11, color: Colors.grey[700])),
                      const SizedBox(width: 12),
                    ],
                    if (actividad.actividadAgrupamiento != null) ...[
                      Icon(Icons.group, size: 14, color: Colors.grey[700]),
                      const SizedBox(width: 4),
                      Text(actividad.actividadAgrupamiento!, style: TextStyle(fontSize: 11, color: Colors.grey[700])),
                      const SizedBox(width: 12),
                    ],
                    if (actividad.actividadRecursos != null) ...[
                      Icon(Icons.build, size: 14, color: Colors.grey[700]),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          actividad.actividadRecursos!,
                          style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),

                // Evaluaciones (si existen)
                if (actividad.evaluaciones != null && actividad.evaluaciones!.isNotEmpty) ...[
                  const SizedBox(height: AppTheme.spacingS),
                  const Divider(),
                  const Text('Evaluaciones:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 4),
                  ...actividad.evaluaciones!.map((eval) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 8, top: 4),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, size: 12, color: AppTheme.successColor),
                          const SizedBox(width: 6),
                          Expanded(child: Text('${eval.evaluacionTipo ?? 'Evaluación'} - ${eval.evaluacionEvaluador ?? ''}', style: const TextStyle(fontSize: 11))),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _updateSelectionInDialog(VoidCallback updateFunction, StateSetter setDialogState) {
    // Ejecutar la función una vez para ambos estados
    updateFunction();

    // Update main widget state for button colors
    if (mounted) {
      setState(() {});
    }

    // Update dialog state for checkbox visibility
    setDialogState(() {});
  }

  Widget _buildOrientacionesItems(StateSetter setDialogState) {
    final orientaciones = widget.moduleData['orientaciones_pedagogicas'] as String?;
    if (orientaciones == null || orientaciones.isEmpty) {
      return const Center(child: Text('No hay orientaciones pedagógicas disponibles'));
    }

    return CheckboxListTile(
      title: Text(orientaciones),
      value: _selectedOrientaciones['orientaciones'] ?? false,
      onChanged: (value) {
        _updateSelectionInDialog(() {
          _selectedOrientaciones['orientaciones'] = value ?? false;
        }, setDialogState);
      },
    );
  }

  Widget _buildProspectivaItems(StateSetter setDialogState) {
    final prospectiva = widget.moduleData['informacion_ciclo']['cf_prospectiva_descripcion'] as String?;
    if (prospectiva == null || prospectiva.isEmpty) {
      return const Center(child: Text('No hay información de prospectiva disponible'));
    }

    return CheckboxListTile(
      title: Text(prospectiva),
      value: _selectedProspectiva['prospectiva'] ?? false,
      onChanged: (value) {
        _updateSelectionInDialog(() {
          _selectedProspectiva['prospectiva'] = value ?? false;
        }, setDialogState);
      },
    );
  }

  Widget _buildRACEItems(StateSetter setDialogState) {
    final raList = widget.moduleData['grupo_ra_con_sus_ce'] as List?;
    if (raList == null || raList.isEmpty) {
      return const Center(child: Text('No hay RA/CE disponibles'));
    }

    return ListView.builder(
      itemCount: raList.length,
      itemBuilder: (context, index) {
        final ra = raList[index];
        final raId = ra['id_ra'].toString();
        final criterios = ra['criterios_evaluacion'] as List;

        return ExpansionTile(
          title: CheckboxListTile(
            title: Text(ra['ra_descripcion']),
            value: _selectedRA[raId] ?? false,
            onChanged: (value) {
              _updateSelectionInDialog(() {
                _selectedRA[raId] = value ?? false;
                // If RA is selected, select all CE
                if (value == true) {
                  for (var ce in criterios) {
                    _selectedCE[ce['id_ce'].toString()] = true;
                  }
                } else {
                  for (var ce in criterios) {
                    _selectedCE[ce['id_ce'].toString()] = false;
                  }
                }
              }, setDialogState);
            },
          ),
          children: criterios.map<Widget>((ce) {
            final ceId = ce['id_ce'].toString();
            return Padding(
              padding: const EdgeInsets.only(left: 32.0),
              child: CheckboxListTile(
                title: Text(ce['ce_descripcion']),
                value: _selectedCE[ceId] ?? false,
                onChanged: (value) {
                  _updateSelectionInDialog(() {
                    _selectedCE[ceId] = value ?? false;
                  }, setDialogState);
                },
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildContenidosItems(StateSetter setDialogState) {
    final bloquesList = widget.moduleData['bloques_contenidos'] as List?;
    if (bloquesList == null || bloquesList.isEmpty) {
      return const Center(child: Text('No hay bloques de contenidos disponibles'));
    }

    return ListView.builder(
      itemCount: bloquesList.length,
      itemBuilder: (context, index) {
        final bloque = bloquesList[index];
        final bloqueId = bloque['id_bloque'].toString();
        final elementos = bloque['elementos_bloque'] as List;

        return ExpansionTile(
          title: CheckboxListTile(
            title: Text(bloque['contenido_titulo']),
            value: _selectedBloques[bloqueId] ?? false,
            onChanged: (value) {
              _updateSelectionInDialog(() {
                _selectedBloques[bloqueId] = value ?? false;
                // If block is selected, select all elements
                if (value == true) {
                  for (var elemento in elementos) {
                    _selectedElementos[elemento['id_elemento'].toString()] = true;
                  }
                } else {
                  for (var elemento in elementos) {
                    _selectedElementos[elemento['id_elemento'].toString()] = false;
                  }
                }
              }, setDialogState);
            },
          ),
          children: elementos.map<Widget>((elemento) {
            final elementoId = elemento['id_elemento'].toString();
            return Padding(
              padding: const EdgeInsets.only(left: 32.0),
              child: CheckboxListTile(
                title: Text(elemento['elemento_contenidos_descripcion']),
                value: _selectedElementos[elementoId] ?? false,
                onChanged: (value) {
                  _updateSelectionInDialog(() {
                    _selectedElementos[elementoId] = value ?? false;
                  }, setDialogState);
                },
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildObjetivosItems(StateSetter setDialogState) {
    final objetivosList = widget.moduleData['objetivos_generales_del_ciclo'] as List?;
    if (objetivosList == null || objetivosList.isEmpty) {
      return const Center(child: Text('No hay objetivos generales disponibles'));
    }

    return ListView.builder(
      itemCount: objetivosList.length,
      itemBuilder: (context, index) {
        final objetivo = objetivosList[index];
        final objetivoId = objetivo['id_objetivo_general'].toString();

        return CheckboxListTile(
          title: Text(objetivo['og_descripcion']),
          value: _selectedObjetivos[objetivoId] ?? false,
          onChanged: (value) {
            _updateSelectionInDialog(() {
              _selectedObjetivos[objetivoId] = value ?? false;
            }, setDialogState);
          },
        );
      },
    );
  }

  Widget _buildCompetenciasItems(StateSetter setDialogState) {
    final competenciasList = widget.moduleData['competencias_profesionales_personales_sociales_del_ciclo'] as List?;
    if (competenciasList == null || competenciasList.isEmpty) {
      return const Center(child: Text('No hay competencias disponibles'));
    }

    return ListView.builder(
      itemCount: competenciasList.length,
      itemBuilder: (context, index) {
        final competencia = competenciasList[index];
        final competenciaId = competencia['id_competencia'].toString();

        return CheckboxListTile(
          title: Text('${competencia['ccps_letra']}) ${competencia['ccps_descripcion']}'),
          value: _selectedCompetencias[competenciaId] ?? false,
          onChanged: (value) {
            _updateSelectionInDialog(() {
              _selectedCompetencias[competenciaId] = value ?? false;
            }, setDialogState);
          },
        );
      },
    );
  }

  Widget _buildMetodologiasItems(StateSetter setDialogState) {
    final metodologiasList = widget.moduleData['metodologias'] as List?;
    if (metodologiasList == null || metodologiasList.isEmpty) {
      return const Center(child: Text('No hay metodologías disponibles'));
    }

    return ListView.builder(
      itemCount: metodologiasList.length,
      itemBuilder: (context, index) {
        final metodologia = metodologiasList[index];
        final metodologiaId = metodologia['id_metodologia'].toString();

        return CheckboxListTile(
          title: Text(metodologia['metodologia_titulo']),
          subtitle: Text(metodologia['metodologia_descripcion']),
          value: _selectedMetodologias[metodologiaId] ?? false,
          onChanged: (value) {
            _updateSelectionInDialog(() {
              _selectedMetodologias[metodologiaId] = value ?? false;
            }, setDialogState);
          },
        );
      },
    );
  }

  Widget _buildSoftskillsItems(StateSetter setDialogState) {
    final softskillsList = widget.moduleData['softskills'] as List?;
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
            return CheckboxListTile(
              title: Text(item['sk_item_titulo']),
              subtitle: Text(item['sk_item_descripcion']),
              value: _selectedSoftskills[itemId] ?? false,
              onChanged: (value) {
                _updateSelectionInDialog(() {
                  _selectedSoftskills[itemId] = value ?? false;
                }, setDialogState);
              },
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildODSItems(StateSetter setDialogState) {
    final odsList = widget.moduleData['ods'] as List?;
    if (odsList == null || odsList.isEmpty) {
      return const Center(child: Text('No hay ODS disponibles'));
    }

    return ListView.builder(
      itemCount: odsList.length,
      itemBuilder: (context, index) {
        final ods = odsList[index];
        final odsId = ods['id_ods'].toString();
        final metas = ods['metas'] as List;

        return ExpansionTile(
          title: CheckboxListTile(
            title: Text('${ods['ods_codigo']}. ${ods['ods_titulo']}'),
            subtitle: Text(ods['ods_descripcion']),
            value: _selectedODS[odsId] ?? false,
            onChanged: (value) {
              _updateSelectionInDialog(() {
                _selectedODS[odsId] = value ?? false;
                // If ODS is selected, select all metas
                if (value == true) {
                  for (var meta in metas) {
                    _selectedMetas[meta['id_meta'].toString()] = true;
                  }
                } else {
                  for (var meta in metas) {
                    _selectedMetas[meta['id_meta'].toString()] = false;
                  }
                }
              }, setDialogState);
            },
          ),
          children: metas.map<Widget>((meta) {
            final metaId = meta['id_meta'].toString();
            return Padding(
              padding: const EdgeInsets.only(left: 32.0),
              child: CheckboxListTile(
                title: Text('Meta ${meta['meta_codigo']}'),
                subtitle: Text(meta['meta_descripcion']),
                value: _selectedMetas[metaId] ?? false,
                onChanged: (value) {
                  _updateSelectionInDialog(() {
                    _selectedMetas[metaId] = value ?? false;
                  }, setDialogState);
                },
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildRetosItems(StateSetter setDialogState) {
    final retosList = widget.moduleData['retos_siglo_xxi'] as List?;
    if (retosList == null || retosList.isEmpty) {
      return const Center(child: Text('No hay retos del siglo XXI disponibles'));
    }

    return ListView.builder(
      itemCount: retosList.length,
      itemBuilder: (context, index) {
        final reto = retosList[index];
        final retoId = reto['id_reto'].toString();

        return CheckboxListTile(
          title: Text(reto['reto_titulo']),
          subtitle: Text(reto['reto_descripcion']),
          value: _selectedRetos[retoId] ?? false,
          onChanged: (value) {
            _updateSelectionInDialog(() {
              _selectedRetos[retoId] = value ?? false;
            }, setDialogState);
          },
        );
      },
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 3,
    String? campoKey, // 👈 NUEVO: clave para el checkbox
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header con título y checkbox
            Row(
              children: [
                // 👇 NUEVO: Checkbox
                if (campoKey != null)
                  Checkbox(
                    value: _camposParaIA[campoKey] ?? true,
                    onChanged: (value) {
                      setState(() {
                        _camposParaIA[campoKey] = value ?? true;
                      });
                    },
                    visualDensity: VisualDensity.compact,
                  ),

                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: campoKey != null && !(_camposParaIA[campoKey] ?? true) ? Colors.grey : AppTheme.primaryColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingS),
            TextField(
              controller: controller,
              maxLines: maxLines,
              decoration: InputDecoration(hintText: hint, border: const OutlineInputBorder(), contentPadding: const EdgeInsets.all(AppTheme.spacingM)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: Text('Resumen SdA: ${widget.descripcionSdA}'),
        backgroundColor: isDark ? const Color(0xFF1C1C1E) : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.preview), tooltip: 'Vista Previa', onPressed: _navegarAPreview),
          IconButton(icon: const Icon(Icons.save), tooltip: 'Guardar Resumen', onPressed: _guardarResumen),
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
                // Header section
                _buildHeaderSection(Theme.of(context), widget.moduleData['informacion_modulo'], widget.moduleData['informacion_ciclo']),
                const SizedBox(height: AppTheme.spacingL),

                // Botones de categorías (igual que en sda_sessions_page.dart)
                _buildMenuButtonsGrid(Theme.of(context)),

                const SizedBox(height: AppTheme.spacingXL),

                // Campos de entrada
                _buildMetaRow(),

                _buildInputField(controller: _objetivosSdAController, label: 'Objetivos de la SdA', hint: 'Los objetivos de aprendizaje se generarán automáticamente basándose en los RA/CE seleccionados...', maxLines: 9, campoKey: 'objetivos_sda'),

                _buildInputField(controller: _justificacionController, label: 'Justificación', hint: 'Describe por qué esta SdA es relevante y necesaria...', maxLines: 3, campoKey: 'justificacion'),

                _buildInputField(controller: _contextoVidaCotidianaController, label: 'Contexto de Vida Cotidiana', hint: 'Explica cómo se relaciona con la vida real del estudiante...', maxLines: 3, campoKey: 'contexto_vida'),

                _buildInputField(controller: _centroInteresController, label: 'Centro de Interés', hint: 'Identifica el tema o área principal que captará la atención...', maxLines: 3, campoKey: 'centro_interes'),

                _buildInputField(controller: _retoDesafioController, label: 'Reto/Desafío', hint: 'Define el problema o reto que los estudiantes deben resolver...', maxLines: 2, campoKey: 'reto_desafio'),

                _buildInputField(controller: _productoFinalController, label: 'Producto Final', hint: 'Describe qué producto o resultado esperado entregarán los estudiantes...', maxLines: 2, campoKey: 'producto_final'),

                const SizedBox(height: AppTheme.spacingXL),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetaRow() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Row(
          children: [
            // Nº de SdA
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nº de SdA',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryColor),
                  ),
                  const SizedBox(height: AppTheme.spacingS),
                  TextField(
                    controller: _sdaNumeroController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(hintText: 'Ej: 1', border: OutlineInputBorder(), contentPadding: EdgeInsets.all(AppTheme.spacingM)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTheme.spacingM),

            // Trimestre (select)
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Trimestre',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryColor),
                  ),
                  const SizedBox(height: AppTheme.spacingS),
                  DropdownButtonFormField<String>(
                    initialValue: _trimestreSeleccionado,
                    items: _opcionesTrimestre.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                    onChanged: (val) {
                      if (val == null) return;
                      setState(() => _trimestreSeleccionado = val);
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: AppTheme.spacingM, vertical: 14),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _guardarResumen() async {
    if (!_validarCamposObligatorios()) {
      return; // Bloquear guardado si hay errores
    }

    _mostrarCargando('Guardando resumen de la SdA...');

    try {
      // Preparar datos según el formato especificado exacto
      // Truncar el título si supera 300 caracteres
      String titulo = "Construcción de un sitio web para la formación de habilidades digitales"; // Aquí deberías obtener el título real de la SdA
      if (titulo.length > 300) {
        titulo = titulo.substring(0, 300);
      }

      final int? sdaNumero = int.tryParse(_sdaNumeroController.text.trim());

      print("ID USER: ${_accountSingleton.idDocente} - ${widget.sdaId}");

      final requestData = {
        'id_sda': widget.sdaId,
        'id_docente': int.parse(_accountSingleton.idDocente!), // o de donde lo tengas
        'id_modulo': int.parse(widget.moduleData['informacion_modulo']['id_modulo'].toString()),
        'sda_numero': sdaNumero ?? 0,
        'sda_temporalizacion': '$_trimestreSeleccionado trimestre',
        //'sda_titulo': titulo, // el título que ya tienes de la SdA
        'sda_objetivos': _objetivosSdAController.text.trim(),
        //'sda_descripcion': widget.descripcionSdA, // opcional, pero recomendable mantenerla
        'sda_contexto_justificacion': _justificacionController.text.trim(),
        'sda_contexto_vida_cotidiana': _contextoVidaCotidianaController.text.trim(),
        'sda_centro_interes': _centroInteresController.text.trim(),
        'sda_reto_desafio': _retoDesafioController.text.trim(),
        'sda_producto_final': _productoFinalController.text.trim(),
      };

      // Crear la petición API usando el endpoint correcto desde ApiEndpoints
      final request = ApiRequest(
        endpoint: ApiEndpoints.situationsCreateUpdate, // POST /api/situaciones
        data: requestData,
      );

      // Enviar al servidor
      final response = await _apiService.post<Map<String, dynamic>>(request);

      _ocultarCargando();

      if (response.isSuccess) {
        final mensaje = response.data?['message'] ?? 'Resumen de SdA guardado exitosamente';
        _mostrarExito(mensaje);
      } else {
        _mostrarError(response.message ?? 'Error al guardar el resumen');
      }
    } catch (e) {
      _ocultarCargando();
      _mostrarError('Error al guardar el resumen: $e');
    }
  }

  bool _validarCamposObligatorios() {
    final errores = <String>[];

    final numeroText = _sdaNumeroController.text.trim();
    final numero = int.tryParse(numeroText);

    if (numero == null || numero <= 0) {
      errores.add('Número de la SdA válido');
    }
    if (_trimestreSeleccionado.trim().isEmpty) {
      errores.add('Trimestre');
    }
    if (_objetivosSdAController.text.trim().isEmpty) {
      errores.add('Objetivos de la SdA');
    }
    if (_justificacionController.text.trim().isEmpty) {
      errores.add('Justificación');
    }
    if (_contextoVidaCotidianaController.text.trim().isEmpty) {
      errores.add('Contexto de Vida Cotidiana');
    }
    if (_centroInteresController.text.trim().isEmpty) {
      errores.add('Centro de Interés');
    }
    if (_retoDesafioController.text.trim().isEmpty) {
      errores.add('Reto/Desafío');
    }
    if (_productoFinalController.text.trim().isEmpty) {
      errores.add('Producto Final');
    }

    if (errores.isNotEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Faltan campos obligatorios'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: errores
                .map(
                  (e) => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• '),
                      Expanded(child: Text(e)),
                    ],
                  ),
                )
                .toList(),
          ),
          actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Entendido'))],
        ),
      );
      return false;
    }

    return true;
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
        crossAxisAlignment: CrossAxisAlignment.start,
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
                      'Terminando la SdA',
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: AppTheme.secondaryColor),
                    ),
                    const SizedBox(height: AppTheme.spacingXS),
                    Text('${moduleInfo['modulo_titulo']} • ${cycleInfo['cf_nombre']}', style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color)),
                    const SizedBox(height: AppTheme.spacingS),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: _conectarInfoGPT,
                          icon: const Icon(Icons.description, size: 18),
                          label: const Text('Completar con IA'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacingM),
                        ElevatedButton.icon(
                          onPressed: _mostrarInformacionCompleta,
                          icon: const Icon(Icons.info_outline, size: 18),
                          label: const Text('Ver Información'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accentColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
        ],
      ),
    );
  }

  void _navegarAPreview() {
    final sdaData = {
      'id_sda': widget.sdaId,
      'sda_titulo': widget.descripcionSdA,
      'sda_descripcion': _descripcionController.text.isNotEmpty ? _descripcionController.text : widget.descripcionSdA,
      'sda_contexto_justificacion': _justificacionController.text.trim(),
      'sda_contexto_vida_cotidiana': _contextoVidaCotidianaController.text.trim(),
      'sda_centro_interes': _centroInteresController.text.trim(),
      'sda_reto_desafio': _retoDesafioController.text.trim(),
      'sda_producto_final': _productoFinalController.text.trim(),
      'sda_numero_sesiones': _sdaDetailCompleted?.data.situacionAprendizaje.sesiones.length ?? 0,
      'sda_duracion_sesiones': '50 min',
      'sessions': _sdaDetailCompleted?.data.situacionAprendizaje.sesiones.map((s) => s.toJson()).toList() ?? [],
      'activities': _sdaDetailCompleted?.data.situacionAprendizaje.sesiones.expand((s) => s.actividades).map((a) => a.toJson()).toList() ?? [],
    };

    final cycleData = {'ciclo_nombre': widget.moduleData['informacion_ciclo']['cf_nombre'] ?? 'Ciclo Formativo', 'cf_nombre': widget.moduleData['informacion_ciclo']['cf_nombre'], 'id_ciclo': widget.moduleData['informacion_ciclo']['id_ciclo']};

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SdAPreviewPage(moduleData: widget.moduleData['informacion_modulo'], cycleData: cycleData, sdaData: sdaData),
      ),
    );
  }

  Future<void> _conectarInfoGPT() async {
    if (_sdaDetailCompleted == null && _sdaDetailData == null) {
      _mostrarError('No hay datos de la SdA disponibles. Espera a que terminen de cargar.');
      return;
    }

    final chatGptService = ChatGPTService();

    if (!chatGptService.validarApiKey()) {
      _mostrarError('API Key de ChatGPT no configurada');
      return;
    }

    // Verificar que hay al menos un campo marcado
    final hayAlgunCampoMarcado = _camposParaIA.values.any((marcado) => marcado);
    if (!hayAlgunCampoMarcado) {
      _mostrarError('Marca al menos un campo para generar con IA');
      return;
    }

    final String? indicacionesUsuario = await _mostrarDialogoIndicacionesIA(context);

    // Si el usuario cancela, salir
    if (indicacionesUsuario == null) {
      return;
    }

    final moduleTitle = widget.moduleData['informacion_modulo']?['modulo_titulo'] ?? widget.moduleData['modulo_titulo'] ?? '-';
    final cycleName = widget.moduleData['informacion_ciclo']?['cf_nombre'] ?? '-';

    // Contexto reducido
    final Map<String, dynamic> contextoReducido = {
      'sda_info': {'modulo': moduleTitle, 'ciclo': cycleName, 'descripcion': widget.descripcionSdA},
      'elementos_seleccionados': _getElementosSeleccionadosON(),
    };

    // Sesiones opcionales
    final bool incluirSesiones = _includeInSessions['sesiones'] ?? true;
    if (incluirSesiones && (_sdaDetailCompleted?.data.situacionAprendizaje.sesiones.isNotEmpty ?? false)) {
      contextoReducido['resumen_sesiones'] = _sdaDetailCompleted!.data.situacionAprendizaje.sesiones.map((s) => {'numero': s.idSesion, 'titulo': s.sesionTitulo, 'objetivos': s.sesionObjetivos}).toList();
    }

    // Construir prompt con indicaciones del usuario
    final String promptParaTokens = chatGptService.construirPromptCamposGeneralesSdA(elementosSeleccionados: contextoReducido, indicacionesExtra: indicacionesUsuario.isNotEmpty ? indicacionesUsuario : null);

    final infoTokens = chatGptService.obtenerInfoTokens(promptParaTokens);
    if (infoTokens['estado'] == 'excede') {
      _mostrarAdvertenciaTokens(infoTokens);
      return;
    }
    if (infoTokens['estado'] == 'advertencia') {
      final continuar = await _mostrarDialogoAdvertencia(infoTokens);
      if (!continuar) return;
    }

    _mostrarCargando('Generando contenido con IA...');

    try {
      final Map<String, dynamic> payload = await chatGptService.crearCamposGeneralesResumeSdA(elementosSeleccionados: contextoReducido, indicacionesExtra: indicacionesUsuario.isNotEmpty ? indicacionesUsuario : null);

      final hasAny =
          payload.containsKey('objetivos_sda') || payload.containsKey('justificacion') || payload.containsKey('contexto_vida') || payload.containsKey('centro_interes') || payload.containsKey('reto_desafio') || payload.containsKey('producto_final');

      if (!hasAny) {
        _mostrarError('La respuesta de IA no contiene los campos esperados.');
        return;
      }

      setState(() {
        if (_camposParaIA['objetivos_sda'] == true) {
          final obj = payload['objetivos_sda'];
          if (obj is String && obj.trim().isNotEmpty) {
            _objetivosSdAController.text = obj.trim();
          }
        }

        if (_camposParaIA['justificacion'] == true) {
          final j = payload['justificacion'];
          if (j is String && j.trim().isNotEmpty) {
            _justificacionController.text = j.trim();
          }
        }

        if (_camposParaIA['contexto_vida'] == true) {
          final c = payload['contexto_vida'];
          if (c is String && c.trim().isNotEmpty) {
            _contextoVidaCotidianaController.text = c.trim();
          }
        }

        if (_camposParaIA['centro_interes'] == true) {
          final ci = payload['centro_interes'];
          if (ci is String && ci.trim().isNotEmpty) {
            _centroInteresController.text = ci.trim();
          }
        }

        if (_camposParaIA['reto_desafio'] == true) {
          final r = payload['reto_desafio'];
          if (r is String && r.trim().isNotEmpty) {
            _retoDesafioController.text = r.trim();
          }
        }

        if (_camposParaIA['producto_final'] == true) {
          final p = payload['producto_final'];
          if (p is String && p.trim().isNotEmpty) {
            _productoFinalController.text = p.trim();
          }
        }
      });

      _mostrarExito('Contenido generado exitosamente con IA');
    } catch (e) {
      _mostrarError('Error al generar contenido con IA: $e');
    } finally {
      _ocultarCargando();
    }
  }

  /// Intenta “normalizar” la respuesta del servicio a un string con el contenido.
  /// Soporta varios formatos habituales.
  String? _extractContentString(dynamic raw) {
    if (raw == null) return null;

    // 1) Si ya es String, devuélvelo tal cual
    if (raw is String) return raw;

    // 2) Si es Map con los campos directamente, conviértelo a JSON o extrae message/content
    if (raw is Map<String, dynamic>) {
      // Caso: el servicio ya devuelve {justificacion, contexto_vida, ...}
      const keysDirect = ['justificacion', 'contexto_vida', 'centro_interes', 'reto_desafio', 'producto_final'];
      final hasDirect = keysDirect.any((k) => raw.containsKey(k));
      if (hasDirect) return jsonEncode(raw);

      // Caso: contenido en "descripcion", "content" o "message"
      for (final k in ['descripcion', 'content', 'message', 'texto', 'output']) {
        final v = raw[k];
        if (v is String && v.trim().isNotEmpty) return v;
      }

      // Caso estilo OpenAI: choices[0].message.content o choices[0].text
      final choices = raw['choices'];
      if (choices is List && choices.isNotEmpty) {
        final first = choices.first;
        if (first is Map) {
          // chat completions
          final msg = first['message'];
          if (msg is Map && msg['content'] is String) {
            return msg['content'] as String;
          }
          // text completions
          if (first['text'] is String) {
            return first['text'] as String;
          }
          // stream-like (delta)
          final delta = first['delta'];
          if (delta is Map && delta['content'] is String) {
            return delta['content'] as String;
          }
        }
      }

      // Último recurso: serializa el Map y que el extractor de JSON haga el resto
      return jsonEncode(raw);
    }

    // 3) Cualquier otro tipo: lo convertimos a string
    return raw.toString();
  }

  /// Obtiene solo los elementos que están SELECCIONADOS y marcados como ON
  /// Esto reduce significativamente los tokens enviados a ChatGPT
  Map<String, dynamic> _getElementosSeleccionadosON() {
    Map<String, dynamic> elementosON = {};

    try {
      // 1. Orientaciones - Solo si está EN ON Y hay elementos seleccionados
      if (_includeInSessions['orientaciones'] == true && _selectedOrientaciones.values.any((s) => s)) {
        final orientaciones = widget.moduleData['orientaciones_pedagogicas'] as String?;
        if (orientaciones != null && orientaciones.isNotEmpty) {
          elementosON['orientaciones'] = orientaciones;
        }
      }

      // 2. Prospectiva
      if (_includeInSessions['prospectiva'] == true && _selectedProspectiva.values.any((s) => s)) {
        final prospectiva = widget.moduleData['prospectiva_profesional'] as String?;
        if (prospectiva != null && prospectiva.isNotEmpty) {
          elementosON['prospectiva'] = prospectiva;
        }
      }

      // 3. RA y CE (Corrección clave: usar _selectedRA y _selectedCE locales)
      if (_includeInSessions['ra_ce'] == true) {
        List<Map<String, dynamic>> raceSeleccionados = [];
        final raList = widget.moduleData['grupo_ra_con_sus_ce'] as List? ?? [];

        for (var ra in raList) {
          final raId = ra['id_ra'].toString();
          // Verificamos contra el mapa local, no el Manager
          if (_selectedRA[raId] == true) {
            Map<String, dynamic> raData = Map.from(ra);
            raData['criterios_evaluacion'] = (ra['criterios_evaluacion'] as List? ?? [])
                .where((ce) => _selectedCE[ce['id_ce'].toString()] == true) // Local
                .toList();
            raceSeleccionados.add(raData);
          }
        }
        if (raceSeleccionados.isNotEmpty) {
          elementosON['ra_ce'] = raceSeleccionados;
        }
      }

      // 4. Contenidos (Bloques y Elementos)
      if (_includeInSessions['contenidos'] == true) {
        List<Map<String, dynamic>> contenidosSeleccionados = [];
        final bloquesList = widget.moduleData['bloques_contenidos'] as List? ?? [];

        for (var bloque in bloquesList) {
          final bloqueId = bloque['id_bloque'].toString();
          if (_selectedBloques[bloqueId] == true) {
            // Local
            Map<String, dynamic> bloqueData = Map.from(bloque);
            bloqueData['elementos_bloque'] = (bloque['elementos_bloque'] as List? ?? [])
                .where((el) => _selectedElementos[el['id_elemento'].toString()] == true) // Local
                .toList();

            // Solo añadimos el bloque si tiene elementos seleccionados o si queremos el bloque vacío
            if (bloqueData['elementos_bloque'].isNotEmpty) {
              contenidosSeleccionados.add(bloqueData);
            }
          }
        }
        if (contenidosSeleccionados.isNotEmpty) {
          elementosON['contenidos'] = contenidosSeleccionados;
        }
      }

      // 5. Objetivos
      if (_includeInSessions['objetivos'] == true) {
        final objetivosList = widget.moduleData['objetivos_generales_del_ciclo'] as List? ?? [];
        final seleccionados = objetivosList
            .where((o) => _selectedObjetivos[o['id_objetivo_general'].toString()] == true) // Local
            .toList();
        if (seleccionados.isNotEmpty) elementosON['objetivos'] = seleccionados;
      }

      // 6. Competencias
      if (_includeInSessions['competencias'] == true) {
        final competenciasList = widget.moduleData['competencias_profesionales_personales_sociales_del_ciclo'] as List? ?? [];
        final seleccionados = competenciasList
            .where((c) => _selectedCompetencias[c['id_competencia'].toString()] == true) // Local
            .toList();
        if (seleccionados.isNotEmpty) elementosON['competencias'] = seleccionados;
      }

      // 7. Metodologías
      if (_includeInSessions['metodologias'] == true) {
        final lista = widget.moduleData['metodologias'] as List? ?? [];
        final seleccionados = lista
            .where((m) => _selectedMetodologias[m['id_metodologia'].toString()] == true) // Local
            .toList();
        if (seleccionados.isNotEmpty) elementosON['metodologias'] = seleccionados;
      }

      // 8. Softskills
      if (_includeInSessions['softskills'] == true) {
        final lista = widget.moduleData['softskills'] as List? ?? [];
        // Aquí la estructura suele ser Categoría -> Items. Asumo que filtras items.
        // Si tu lógica original filtraba bien, mantén la estructura pero usa _selectedSoftskills
        List<Map<String, dynamic>> skSeleccionados = [];
        for (var cat in lista) {
          final items = (cat['softskills_items'] as List? ?? []).where((item) => _selectedSoftskills[item['id_softskills_items'].toString()] == true).toList();
          if (items.isNotEmpty) {
            Map<String, dynamic> catCopy = Map.from(cat);
            catCopy['softskills_items'] = items;
            skSeleccionados.add(catCopy);
          }
        }
        if (skSeleccionados.isNotEmpty) elementosON['softskills'] = skSeleccionados;
      }

      // 9. ODS
      if (_includeInSessions['ods'] == true) {
        List<Map<String, dynamic>> odsSeleccionados = [];
        final odsList = widget.moduleData['ods'] as List? ?? [];
        for (var ods in odsList) {
          final odsId = ods['id_ods'].toString();
          if (_selectedODS[odsId] == true) {
            // Local
            Map<String, dynamic> odsData = Map.from(ods);
            odsData['metas'] = (ods['metas'] as List? ?? [])
                .where((m) => _selectedMetas[m['id_meta'].toString()] == true) // Local
                .toList();
            odsSeleccionados.add(odsData);
          }
        }
        if (odsSeleccionados.isNotEmpty) elementosON['ods'] = odsSeleccionados;
      }

      // 10. Retos
      if (_includeInSessions['retos'] == true) {
        final lista = widget.moduleData['retos_siglo_xxi'] as List? ?? [];
        final seleccionados = lista
            .where((r) => _selectedRetos[r['id_reto'].toString()] == true) // Local
            .toList();
        if (seleccionados.isNotEmpty) elementosON['retos'] = seleccionados;
      }
    } catch (e) {
      print('Error filtrando elementos ON: $e');
    }

    return elementosON;
  }

  /// Extrae un objeto JSON válido limpiando bloques de código Markdown
  Map<String, dynamic>? _extractJsonObject(String input) {
    if (input.isEmpty) return null;

    String clean = input;

    // 1. Limpieza agresiva de bloques Markdown (```json ... ```)
    if (clean.contains('```')) {
      // Eliminar la primera ocurrencia de ```json o ```
      clean = clean.replaceAll(RegExp(r'```json\s*'), '');
      clean = clean.replaceAll(RegExp(r'```\s*'), '');
      // Intentar limpiar el cierre si queda alguno
      clean = clean.replaceAll('```', '');
    }

    // 2. Buscar el primer '{' y el último '}'
    final start = clean.indexOf('{');
    final end = clean.lastIndexOf('}');

    if (start == -1 || end == -1 || end <= start) {
      print("⚠️ No se encontraron llaves JSON en: $clean");
      return null;
    }

    // 3. Extraer solo el contenido entre llaves
    final jsonString = clean.substring(start, end + 1);

    // 4. Intentar decodificar
    try {
      final obj = jsonDecode(jsonString);
      if (obj is Map<String, dynamic>) return obj;
    } catch (e) {
      print("❌ Error parseando JSON: $e");
      print("Texto problemático: $jsonString");
    }

    return null;
  }

  /// Extrae el primer objeto JSON válido de un string, aunque esté rodeado de texto.
  /// Busca el primer '{' y el último '}' y prueba a parsear de fuera hacia dentro.
  //Map<String, dynamic>? _extractJsonObject(String input) {
  //  final s = input.trim();
  //
  //  // Si el string completo ya es JSON válido
  //  try {
  //    final obj = jsonDecode(s);
  //    if (obj is Map<String, dynamic>) return obj;
  //  } catch (_) {
  //    // seguimos
  //  }
  //
  //  // Si viene pegado con texto, intentamos localizar el primer bloque {...}
  //  final start = s.indexOf('{');
  //  final end = s.lastIndexOf('}');
  //  if (start == -1 || end == -1 || end <= start) return null;
  //
  //  // Estrategia: intentos decrecientes del extremo derecho
  //  for (int e = end; e >= start + 1; e--) {
  //    final candidate = s.substring(start, e + 1);
  //    try {
  //      final obj = jsonDecode(candidate);
  //      if (obj is Map<String, dynamic>) return obj;
  //    } catch (_) {
  //      // seguimos reduciendo
  //    }
  //  }
  //  return null;
  //}

  // MÉTODOS PARA VALIDACIÓN DE TOKENS (copiados desde sda_page.dart)
  void _mostrarAdvertenciaTokens(Map<String, dynamic> infoTokens) {
    final tokens = infoTokens['tokens'];
    final limite = infoTokens['limite'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            const SizedBox(width: 8),
            const Text('Texto demasiado largo'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('El texto que intentas enviar es demasiado largo para el modelo GPT-4o:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Tokens estimados:'),
                      Text(
                        '$tokens',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Límite del modelo:'),
                      Text('$limite', style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text('Por favor, reduce el contenido o selecciona menos elementos.'),
          ],
        ),
        actions: [ElevatedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Entendido'))],
      ),
    );
  }

  Future<bool> _mostrarDialogoAdvertencia(Map<String, dynamic> infoTokens) async {
    final tokens = infoTokens['tokens'];
    final limite = infoTokens['limite'];
    final porcentaje = infoTokens['porcentaje'];

    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                Icon(Icons.warning_amber, color: Colors.orange),
                const SizedBox(width: 8),
                const Text('Advertencia de tokens'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('El texto se acerca al límite del modelo GPT-4o:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Tokens estimados:'),
                          Text(
                            '$tokens',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Límite del modelo:'),
                          Text('$limite', style: TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Uso:'),
                          Text(
                            '$porcentaje%',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text('¿Deseas continuar de todos modos?'),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
                child: const Text('Continuar'),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _mostrarInformacionCompleta() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog.fullscreen(
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Información Completa de la SdA'),
              leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop()),
              actions: [
                IconButton(
                  icon: const Icon(Icons.copy),
                  tooltip: 'Copiar todo',
                  onPressed: () {
                    final infoCompleta = _construirInformacionCompleta();
                    Clipboard.setData(ClipboardData(text: infoCompleta));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Información copiada al portapapeles')));
                  },
                ),
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: SelectableText(_construirInformacionCompleta(), style: const TextStyle(fontSize: 14, fontFamily: 'monospace')),
            ),
          ),
        );
      },
    );
  }

  String _construirInformacionCompleta() {
    final buffer = StringBuffer();

    // Información básica de la SdA
    buffer.writeln('=== INFORMACIÓN COMPLETA DE LA SITUACIÓN DE APRENDIZAJE ===\n');

    buffer.writeln('📋 DATOS BÁSICOS:');
    buffer.writeln('  • ID SdA: ${widget.sdaId}');
    buffer.writeln('  • Módulo: ${widget.moduleId}');
    buffer.writeln('  • Ciclo: ${widget.cycleId}');
    buffer.writeln('  • Descripción: ${widget.descripcionSdA}');
    buffer.writeln('  • Número SdA: ${_sdaNumeroController.text}');
    buffer.writeln('  • Trimestre: $_trimestreSeleccionado');
    buffer.writeln();

    // Información del módulo y ciclo
    if (widget.moduleData.isNotEmpty) {
      final moduleInfo = widget.moduleData['informacion_modulo'] ?? {};
      final cycleInfo = widget.moduleData['informacion_ciclo'] ?? {};

      buffer.writeln('🎓 MÓDULO Y CICLO:');
      buffer.writeln('  • Módulo: ${moduleInfo['modulo_titulo'] ?? 'N/A'}');
      buffer.writeln('  • Código: ${moduleInfo['modulo_codigo'] ?? 'N/A'}');
      buffer.writeln('  • Ciclo: ${cycleInfo['cf_nombre'] ?? 'N/A'}');
      buffer.writeln();
    }

    // Campos específicos del resumen
    buffer.writeln('📝 CAMPOS DEL RESUMEN:');
    buffer.writeln('  • Objetivos de la SdA: ${_objetivosSdAController.text}');
    buffer.writeln('  • Justificación: ${_justificacionController.text}');
    buffer.writeln('  • Contexto vida cotidiana: ${_contextoVidaCotidianaController.text}');
    buffer.writeln('  • Centro de interés: ${_centroInteresController.text}');
    buffer.writeln('  • Reto/Desafío: ${_retoDesafioController.text}');
    buffer.writeln('  • Producto final: ${_productoFinalController.text}');
    buffer.writeln();

    // Sesiones
    final sesiones = _sdaDetailCompleted?.data.situacionAprendizaje.sesiones ?? [];
    buffer.writeln('📚 SESIONES (${sesiones.length}):');
    for (int i = 0; i < sesiones.length; i++) {
      final session = sesiones[i];
      buffer.writeln('  ➤ Sesión ${i + 1}: ${session.sesionTitulo}');
      buffer.writeln('    - Objetivos: ${session.sesionObjetivos}');
      buffer.writeln('    - Descripción: ${session.sesionDescripcion}');

      // Mostrar actividades de la sesión
      if (session.actividades.isNotEmpty) {
        buffer.writeln('    - Actividades (${session.actividades.length}):');
        for (var actividad in session.actividades) {
          buffer.writeln('      • ${actividad.actividadTitulo}');
        }
      }
      buffer.writeln();
    }

    // Elementos curriculares globales seleccionados
    buffer.writeln('🎯 ELEMENTOS CURRICULARES GLOBALES SELECCIONADOS:');

    // Orientaciones
    final orientacionesSeleccionadas = widget.selectedOrientaciones.entries.where((e) => e.value).map((e) => e.key).toList();
    if (orientacionesSeleccionadas.isNotEmpty) {
      buffer.writeln('  • Orientaciones Pedagógicas: ${orientacionesSeleccionadas.length}');
    }

    // Prospectiva
    final prospectivaSeleccionada = widget.selectedProspectiva.entries.where((e) => e.value).map((e) => e.key).toList();
    if (prospectivaSeleccionada.isNotEmpty) {
      buffer.writeln('  • Prospectiva: ${prospectivaSeleccionada.length}');
    }

    // RA/CE
    final raSeleccionados = widget.selectedRA.entries.where((e) => e.value).map((e) => e.key).toList();
    final ceSeleccionados = widget.selectedCE.entries.where((e) => e.value).map((e) => e.key).toList();
    if (raSeleccionados.isNotEmpty || ceSeleccionados.isNotEmpty) {
      buffer.writeln('  • Resultados de Aprendizaje: ${raSeleccionados.length}');
      buffer.writeln('  • Criterios de Evaluación: ${ceSeleccionados.length}');
    }

    // Contenidos
    final bloquesSeleccionados = widget.selectedBloques.entries.where((e) => e.value).map((e) => e.key).toList();
    final elementosSeleccionados = widget.selectedElementos.entries.where((e) => e.value).map((e) => e.key).toList();
    if (bloquesSeleccionados.isNotEmpty || elementosSeleccionados.isNotEmpty) {
      buffer.writeln('  • Bloques de Contenido: ${bloquesSeleccionados.length}');
      buffer.writeln('  • Elementos de Contenido: ${elementosSeleccionados.length}');
    }

    // Objetivos
    final objetivosSeleccionados = widget.selectedObjetivos.entries.where((e) => e.value).map((e) => e.key).toList();
    if (objetivosSeleccionados.isNotEmpty) {
      buffer.writeln('  • Objetivos Generales: ${objetivosSeleccionados.length}');
    }

    // Competencias
    final competenciasSeleccionadas = widget.selectedCompetencias.entries.where((e) => e.value).map((e) => e.key).toList();
    if (competenciasSeleccionadas.isNotEmpty) {
      buffer.writeln('  • Competencias Profesionales: ${competenciasSeleccionadas.length}');
    }

    // Metodologías
    final metodologiasSeleccionadas = widget.selectedMetodologias.entries.where((e) => e.value).map((e) => e.key).toList();
    if (metodologiasSeleccionadas.isNotEmpty) {
      buffer.writeln('  • Metodologías: ${metodologiasSeleccionadas.length}');
    }

    // Softskills
    final softskillsSeleccionadas = widget.selectedSoftskills.entries.where((e) => e.value).map((e) => e.key).toList();
    if (softskillsSeleccionadas.isNotEmpty) {
      buffer.writeln('  • Soft Skills: ${softskillsSeleccionadas.length}');
    }

    // ODS
    final odsSeleccionados = widget.selectedODS.entries.where((e) => e.value).map((e) => e.key).toList();
    final metasSeleccionadas = widget.selectedMetas.entries.where((e) => e.value).map((e) => e.key).toList();
    if (odsSeleccionados.isNotEmpty || metasSeleccionadas.isNotEmpty) {
      buffer.writeln('  • ODS: ${odsSeleccionados.length}');
      buffer.writeln('  • Metas ODS: ${metasSeleccionadas.length}');
    }

    // Retos del Siglo XXI
    final retosSeleccionados = widget.selectedRetos.entries.where((e) => e.value).map((e) => e.key).toList();
    if (retosSeleccionados.isNotEmpty) {
      buffer.writeln('  • Retos del Siglo XXI: ${retosSeleccionados.length}');
    }

    buffer.writeln();
    buffer.writeln('=== FIN DE LA INFORMACIÓN ===');

    return buffer.toString();
  }

  // Muestra diálogo para que el usuario añada indicaciones opcionales antes de generar con IA
  Future<String?> _mostrarDialogoIndicacionesIA(BuildContext context) async {
    return showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.6,
            constraints: BoxConstraints(maxWidth: 600, maxHeight: MediaQuery.of(context).size.height * 0.8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header (fijo, no scrolleable)
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacingM),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(AppTheme.radiusM), topRight: Radius.circular(AppTheme.radiusM)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.auto_awesome, color: AppTheme.primaryColor, size: 28),
                      const SizedBox(width: AppTheme.spacingS),
                      Expanded(
                        child: Text(
                          'Completar con IA',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                        ),
                      ),
                    ],
                  ),
                ),

                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppTheme.spacingL),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('La IA generará contenido para los campos marcados basándose en los elementos curriculares seleccionados.', style: TextStyle(fontSize: 14, color: Colors.grey)),
                        const SizedBox(height: AppTheme.spacingM),

                        // Mostrar qué campos se completarán
                        Container(
                          padding: const EdgeInsets.all(AppTheme.spacingS),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.2)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Campos que se generarán:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              const SizedBox(height: AppTheme.spacingXS),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: _camposParaIA.entries
                                    .where((e) => e.value)
                                    .map(
                                      (e) => Chip(
                                        label: Text(_getNombreCampo(e.key), style: const TextStyle(fontSize: 11)),
                                        backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                                        side: BorderSide.none,
                                        padding: EdgeInsets.zero,
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacingL),

                        const Text('Indicaciones adicionales (opcional):', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: AppTheme.spacingS),
                        TextField(
                          controller: _mejoraIndicacionesController,
                          decoration: InputDecoration(
                            hintText: 'Ej: Enfócate en metodologías activas, usa lenguaje motivador...',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            contentPadding: const EdgeInsets.all(12),
                          ),
                          maxLines: 4,
                          autofocus: true,
                        ),
                        const SizedBox(height: AppTheme.spacingS),
                        const Text(
                          'Tip: Puedes dejar este campo vacío para una generación estándar.',
                          style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey),
                        ),
                        const SizedBox(height: AppTheme.spacingL),

                        // Botones
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop(null); // Cancelar
                              },
                              child: const Text('Cancelar'),
                            ),
                            const SizedBox(width: AppTheme.spacingS),
                            ElevatedButton.icon(
                              onPressed: () {
                                final indicaciones = _mejoraIndicacionesController.text.trim(); // 👈 CORREGIDO: usar indicacionesController
                                Navigator.of(context).pop(indicaciones); // Retorna indicaciones
                              },
                              icon: const Icon(Icons.send, size: 18),
                              label: const Text('Generar'),
                              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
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

  // Helper para obtener nombres legibles de los campos
  String _getNombreCampo(String key) {
    const nombres = {'objetivos_sda': 'Objetivos', 'justificacion': 'Justificación', 'contexto_vida': 'Contexto', 'centro_interes': 'Centro de Interés', 'reto_desafio': 'Reto/Desafío', 'producto_final': 'Producto Final'};
    return nombres[key] ?? key;
  }
}
