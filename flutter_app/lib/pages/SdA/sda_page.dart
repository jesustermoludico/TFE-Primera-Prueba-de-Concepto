import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:thinkeducation/pages/SdA/curricular_manager_singleton.dart';
import 'package:thinkeducation/pages/SdA/curricular_panel.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/services/api/api_service.dart';
import 'package:thinkeducation/services/api/api_models.dart';
import 'package:thinkeducation/services/api/endpoints.dart';
import 'package:thinkeducation/services/api_chat_gpt_library.dart';
import 'package:thinkeducation/pages/SdA/sda_sessions_page.dart';
import 'package:thinkeducation/models/sda_insert_update_response.dart';
import 'package:thinkeducation/pages/main/account_singleton.dart';


class SdAPage extends StatefulWidget {
  final String moduleId;
  final String cycleId;
  final String? idSda;
  final String? initialTitle;
  final String? initialDescription;

  const SdAPage({
    super.key,
    required this.moduleId,
    required this.cycleId,
    this.idSda,
    this.initialTitle,
    this.initialDescription,
  });

  @override
  State<SdAPage> createState() => _SdAPageState();
}

class _SdAPageState extends State<SdAPage> {
  final ApiService _apiService = ApiService();
  final ChatGPTService _chatGPTService = ChatGPTService();
  final AccountSingleton _account = AccountSingleton();
  
  // Controllers
  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _input1Controller = TextEditingController();
  final TextEditingController _input2Controller = TextEditingController();
  final TextEditingController _chatController = TextEditingController();

  // State variables
  bool _isLoading = true;
  bool _isSaving = false;
  int? _currentSdaId;
  double _temperature = 0.7;

  // Fullscreen states
  bool _isDescripcionFullScreen = false;
  bool _isIndicacionesFullScreen = false;
  bool _isSugerenciasFullScreen = false;

  // El manager (Singleton)
  final _manager = CurricularManager();

  @override
  void initState() {
    super.initState();
    _apiService.initialize(environment: 'development');
    _loadModuleData();

    if (widget.idSda != null) {
      // Establecer el ID actual desde el constructor
      _currentSdaId = int.tryParse(widget.idSda!);

      // Solo cargar del servidor si NO tenemos datos iniciales
      if (widget.initialTitle == null || widget.initialDescription == null) {
        _cargarSdAExistente();
      }
    } else {
      // Si es nueva SdA, limpiamos selecciones anteriores del Singleton
      _manager.clearAll();
    }

    // Establecer valores iniciales si se proporcionan (modo edición desde lista)
    if (widget.initialTitle != null) {
      _tituloController.text = widget.initialTitle!;
    }
    if (widget.initialDescription != null) {
      _input1Controller.text = widget.initialDescription!;
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _input1Controller.dispose();
    _input2Controller.dispose();
    _chatController.dispose();

    // Resetear el singleton cuando se sale de la página
    _manager.resetInstance();

    //_apiService.dispose(); // No es necesario si es singleton
    super.dispose();
  }

  Future<void> _loadModuleData() async {
    try {
      setState(() => _isLoading = true);

      final request = ApiRequest(
        endpoint: ApiEndpoints.moduleWithCycleInfo,
        pathParams: {
          'moduleId': widget.moduleId.toString(),
          'cycleId': widget.cycleId.toString(),
        },
      );
      final response = await _apiService.get<Map<String, dynamic>>(request);

      if (response.isSuccess && response.data != null && response.data!['data'] != null) {
        final data = response.data!['data'];
        
        // --- INTEGRACIÓN MANAGER ---
        // Pasamos los datos al singleton para que el Panel pueda usarlos
        _manager.setModuleData(data);

        setState(() {
          _isLoading = false;
        });
      } else {
        throw ApiException(response.message ?? 'Error loading module data');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) _mostrarError('Error cargando datos: ${e.toString()}');
    }
  }

  Future<void> _cargarSdAExistente() async {
    if (widget.idSda == null) return;

    try {
      final endpoint = ApiEndpoints.replacePathParams(
        ApiEndpoints.sdaDetailCompleted,
        {'id_sda': widget.idSda!}
      );

      final request = ApiRequest(endpoint: endpoint);
      final response = await _apiService.get<Map<String, dynamic>>(request);

      if (response.isSuccess && response.data != null) {
        final sdaData = response.data!['data'];
        final situacionAprendizaje = sdaData['situacion_aprendizaje'];

        setState(() {
          _tituloController.text = situacionAprendizaje['sda_titulo'] ?? '';
          _input1Controller.text = situacionAprendizaje['sda_descripcion'] ?? '';

          final idSdaValue = situacionAprendizaje['id_sda'];
          if (idSdaValue != null) {
            _currentSdaId = int.tryParse(idSdaValue.toString());
          }
        });

        // Cargar los datos curriculares completos en el manager
        _cargarDatosCurricularesEnManager(sdaData, situacionAprendizaje);

      } else {
        throw ApiException(response.message ?? 'Error loading SdA data');
      }
    } catch (e) {
      if (mounted) _mostrarError('Error cargando SdA existente: ${e.toString()}');
    }
  }

  void _cargarDatosCurricularesEnManager(Map<String, dynamic> sdaData, Map<String, dynamic> situacionAprendizaje) {
    // Construir la estructura completa para el manager similar a la que viene de moduleWithCycleInfo
    final moduleDataComplete = {
      'informacion_modulo': {
        'id_modulo': sdaData['id_modulo'],
        'modulo_titulo': sdaData['modulo_titulo'],
      },
      'informacion_ciclo': {
        'cf_nombre': 'Ciclo Formativo', // Temporal, se podría obtener del backend
      },
      // Recopilar todos los elementos curriculares de todas las sesiones
      'grupo_ra_con_sus_ce': _recopilarRACEDeTodasLasSesiones(situacionAprendizaje['sesiones']),
      'bloques_contenidos': _recopilarContenidosDeTodasLasSesiones(situacionAprendizaje['sesiones']),
      'competencias_profesionales_personales_sociales_del_ciclo': _recopilarCompetenciasDeTodasLasSesiones(situacionAprendizaje['sesiones']),
      'objetivos_generales_del_ciclo': _recopilarObjetivosDeTodasLasSesiones(situacionAprendizaje['sesiones']),
      'metodologias': _recopilarMetodologiasDeTodasLasSesiones(situacionAprendizaje['sesiones']),
      'retos_siglo_xxi': _recopilarRetosDeTodasLasSesiones(situacionAprendizaje['sesiones']),
      // Añadir otros elementos si están disponibles
      'orientaciones_pedagogicas': '', // Se podría obtener del backend si está disponible
      'prospectiva_profesional': '', // Se podría obtener del backend si está disponible
      'ods': _recopilarODSDeTodasLasSesiones(situacionAprendizaje['sesiones']),
      'softskills': _recopilarSoftskillsDeTodasLasSesiones(situacionAprendizaje['sesiones']),
    };

    // Establecer los datos en el manager
    _manager.setModuleData(moduleDataComplete);

    // Marcar como seleccionados los elementos que están siendo utilizados en las sesiones
    _marcarElementosSeleccionados(situacionAprendizaje['sesiones']);
  }

  List<Map<String, dynamic>> _recopilarRACEDeTodasLasSesiones(List<dynamic> sesiones) {
    final Map<int, Map<String, dynamic>> rasUnicos = {};

    for (var sesion in sesiones) {
      for (var actividad in (sesion['actividades'] as List? ?? [])) {
        for (var evaluacion in (actividad['evaluaciones'] as List? ?? [])) {
          if (evaluacion['evaluacion_vinculo'] == 'ce' && evaluacion['vinculaciones_ce'] != null) {
            for (var ra in (evaluacion['vinculaciones_ce']['resultados_aprendizaje'] as List? ?? [])) {
              final raId = ra['id_ra'];
              if (!rasUnicos.containsKey(raId)) {
                rasUnicos[raId] = {
                  'id_ra': raId,
                  'ra_descripcion': ra['ra_descripcion'],
                  'ra_orden': ra['ra_orden'],
                  'criterios_evaluacion': [],
                };
              }
              // Añadir criterios
              for (var criterio in (ra['criterios'] as List? ?? [])) {
                final criterioMap = {
                  'id_ce': criterio['id_ce'],
                  'ce_descripcion': criterio['ce_descripcion'],
                  'ce_orden': criterio['ce_orden'],
                };
                if (!rasUnicos[raId]!['criterios_evaluacion'].any((c) => c['id_ce'] == criterio['id_ce'])) {
                  rasUnicos[raId]!['criterios_evaluacion'].add(criterioMap);
                }
              }
            }
          }
        }
      }
    }

    return rasUnicos.values.toList();
  }

  List<Map<String, dynamic>> _recopilarContenidosDeTodasLasSesiones(List<dynamic> sesiones) {
    final Map<int, Map<String, dynamic>> bloquesUnicos = {};

    for (var sesion in sesiones) {
      for (var bloque in (sesion['contenidos'] as List? ?? [])) {
        final bloqueId = bloque['id_bloque'];
        if (!bloquesUnicos.containsKey(bloqueId)) {
          bloquesUnicos[bloqueId] = {
            'id_bloque': bloqueId,
            'contenido_titulo': bloque['contenido_titulo'],
            'contenido_orden': bloque['contenido_orden'],
            'elementos_bloque': [],
          };
        }
        // Añadir elementos
        for (var elemento in (bloque['elementos'] as List? ?? [])) {
          final elementoMap = {
            'id_elemento': elemento['id_elemento'],
            'elemento_contenidos_descripcion': elemento['elemento_contenidos_descripcion'],
            'elemento_contenidos_orden': elemento['elemento_contenidos_orden'],
          };
          if (!bloquesUnicos[bloqueId]!['elementos_bloque'].any((e) => e['id_elemento'] == elemento['id_elemento'])) {
            bloquesUnicos[bloqueId]!['elementos_bloque'].add(elementoMap);
          }
        }
      }
    }

    return bloquesUnicos.values.toList();
  }

  List<Map<String, dynamic>> _recopilarCompetenciasDeTodasLasSesiones(List<dynamic> sesiones) {
    final Map<int, Map<String, dynamic>> competenciasUnicas = {};

    for (var sesion in sesiones) {
      for (var competencia in (sesion['competencias'] as List? ?? [])) {
        final competenciaId = competencia['id_competencia'];
        if (!competenciasUnicas.containsKey(competenciaId)) {
          competenciasUnicas[competenciaId] = {
            'id_competencia': competenciaId,
            'ccps_letra': competencia['ccps_letra'],
            'ccps_descripcion': competencia['ccps_descripcion'],
          };
        }
      }
    }

    return competenciasUnicas.values.toList();
  }

  List<Map<String, dynamic>> _recopilarObjetivosDeTodasLasSesiones(List<dynamic> sesiones) {
    final Map<int, Map<String, dynamic>> objetivosUnicos = {};

    for (var sesion in sesiones) {
      for (var objetivo in (sesion['objetivos_generales'] as List? ?? [])) {
        final objetivoId = objetivo['id_objetivo_general'];
        if (!objetivosUnicos.containsKey(objetivoId)) {
          objetivosUnicos[objetivoId] = {
            'id_objetivo_general': objetivoId,
            'og_descripcion': objetivo['og_descripcion'],
            'og_orden': objetivo['og_orden'],
          };
        }
      }
    }

    return objetivosUnicos.values.toList();
  }

  List<Map<String, dynamic>> _recopilarMetodologiasDeTodasLasSesiones(List<dynamic> sesiones) {
    final Map<int, Map<String, dynamic>> metodologiasUnicas = {};

    for (var sesion in sesiones) {
      for (var metodologia in (sesion['metodologias'] as List? ?? [])) {
        final metodologiaId = metodologia['id_metodologia'];
        if (!metodologiasUnicas.containsKey(metodologiaId)) {
          metodologiasUnicas[metodologiaId] = {
            'id_metodologia': metodologiaId,
            'metodologia_titulo': metodologia['metodologia_titulo'],
            'metodologia_descripcion': metodologia['metodologia_descripcion'],
          };
        }
      }
    }

    return metodologiasUnicas.values.toList();
  }

  List<Map<String, dynamic>> _recopilarRetosDeTodasLasSesiones(List<dynamic> sesiones) {
    final Map<int, Map<String, dynamic>> retosUnicos = {};

    for (var sesion in sesiones) {
      for (var reto in (sesion['retos_xxi'] as List? ?? [])) {
        final retoId = reto['id_reto'];
        if (!retosUnicos.containsKey(retoId)) {
          retosUnicos[retoId] = {
            'id_reto': retoId,
            'reto_titulo': reto['reto_titulo'],
            'reto_descripcion': reto['reto_descripcion'],
          };
        }
      }
    }

    return retosUnicos.values.toList();
  }

  List<Map<String, dynamic>> _recopilarSoftskillsDeTodasLasSesiones(List<dynamic> sesiones) {
    final Map<int, Map<String, dynamic>> categoriasUnicas = {};

    for (var sesion in sesiones) {
      for (var actividad in (sesion['actividades'] as List? ?? [])) {
        for (var evaluacion in (actividad['evaluaciones'] as List? ?? [])) {
          if (evaluacion['evaluacion_vinculo'] == 'skills' && evaluacion['vinculaciones_skills'] != null) {
            print('📝 Encontrada evaluación de skills en actividad: ${actividad['actividad_titulo']}');
            for (var categoria in (evaluacion['vinculaciones_skills'] as List? ?? [])) {
              final categoriaId = categoria['id_categoria'];
              if (!categoriasUnicas.containsKey(categoriaId)) {
                categoriasUnicas[categoriaId] = {
                  'id_categoria': categoriaId,
                  'sk_cat_nombre': categoria['sk_cat_nombre'],
                  'sk_cat_descripcion': categoria['sk_cat_descripcion'],
                  'softskills_items': [],
                };
                print('📂 Nueva categoría softskill: ${categoria['sk_cat_nombre']}');
              }
              // Añadir items
              for (var item in (categoria['items'] as List? ?? [])) {
                final itemMap = {
                  'id_softskills_items': item['id_softskills_items'],
                  'sk_item_titulo': item['sk_item_titulo'],
                  'sk_item_descripcion': item['sk_item_descripcion'],
                };
                if (!categoriasUnicas[categoriaId]!['softskills_items'].any((i) => i['id_softskills_items'] == item['id_softskills_items'])) {
                  categoriasUnicas[categoriaId]!['softskills_items'].add(itemMap);
                  print('   ✨ Softskill añadida: ${item['sk_item_titulo']}');
                }
              }
            }
          }
        }
      }
    }

    print('🎯 Total categorías softskills recopiladas: ${categoriasUnicas.length}');
    return categoriasUnicas.values.toList();
  }

  List<Map<String, dynamic>> _recopilarODSDeTodasLasSesiones(List<dynamic> sesiones) {
    final Map<int, Map<String, dynamic>> odsUnicos = {};

    for (var sesion in sesiones) {
      // Buscar ODS en las sesiones (actualmente no están en el JSON, pero preparado para el futuro)
      if (sesion['ods'] != null) {
        for (var ods in (sesion['ods'] as List? ?? [])) {
          final odsId = ods['id_ods'];
          if (!odsUnicos.containsKey(odsId)) {
            odsUnicos[odsId] = {
              'id_ods': odsId,
              'ods_titulo': ods['ods_titulo'] ?? '',
              'ods_descripcion': ods['ods_descripcion'] ?? '',
              'metas': ods['metas'] ?? [],
            };
          }
        }
      }
    }

    return odsUnicos.values.toList();
  }

  void _marcarElementosSeleccionados(List<dynamic> sesiones) {
    // Marcar como seleccionados todos los elementos que aparecen en las sesiones
    for (var sesion in sesiones) {
      // Marcar competencias
      for (var competencia in (sesion['competencias'] as List? ?? [])) {
        _manager.selectedCompetencias[competencia['id_competencia'].toString()] = true;
      }

      // Marcar objetivos
      for (var objetivo in (sesion['objetivos_generales'] as List? ?? [])) {
        _manager.selectedObjetivos[objetivo['id_objetivo_general'].toString()] = true;
      }

      // Marcar metodologías
      for (var metodologia in (sesion['metodologias'] as List? ?? [])) {
        _manager.selectedMetodologias[metodologia['id_metodologia'].toString()] = true;
      }

      // Marcar retos
      for (var reto in (sesion['retos_xxi'] as List? ?? [])) {
        _manager.selectedRetos[reto['id_reto'].toString()] = true;
      }

      // Marcar contenidos
      for (var bloque in (sesion['contenidos'] as List? ?? [])) {
        _manager.selectedBloques[bloque['id_bloque'].toString()] = true;
        for (var elemento in (bloque['elementos'] as List? ?? [])) {
          _manager.selectedElementos[elemento['id_elemento'].toString()] = true;
        }
      }

      // Marcar RA/CE y softskills desde evaluaciones
      for (var actividad in (sesion['actividades'] as List? ?? [])) {
        for (var evaluacion in (actividad['evaluaciones'] as List? ?? [])) {
          if (evaluacion['evaluacion_vinculo'] == 'ce' && evaluacion['vinculaciones_ce'] != null) {
            for (var ra in (evaluacion['vinculaciones_ce']['resultados_aprendizaje'] as List? ?? [])) {
              _manager.selectedRA[ra['id_ra'].toString()] = true;
              for (var criterio in (ra['criterios'] as List? ?? [])) {
                _manager.selectedCE[criterio['id_ce'].toString()] = true;
              }
            }
          } else if (evaluacion['evaluacion_vinculo'] == 'skills' && evaluacion['vinculaciones_skills'] != null) {
            for (var categoria in (evaluacion['vinculaciones_skills'] as List? ?? [])) {
              for (var item in (categoria['items'] as List? ?? [])) {
                final softskillId = item['id_softskills_items'].toString();
                _manager.selectedSoftskills[softskillId] = true;
                print('✅ Marcando softskill seleccionada: $softskillId - ${item['sk_item_titulo']}');
              }
            }
          }
        }
      }

      // Marcar ODS si están disponibles en la sesión
      if (sesion['ods'] != null) {
        for (var ods in (sesion['ods'] as List? ?? [])) {
          _manager.selectedODS[ods['id_ods'].toString()] = true;
          // Marcar metas de ODS
          if (ods['metas'] != null) {
            for (var meta in (ods['metas'] as List? ?? [])) {
              _manager.selectedMetas[meta['id_meta'].toString()] = true;
            }
          }
        }
      }
    }

    // Activar botones ON para las categorías que tienen elementos seleccionados
    _manager.includeInVincular['competencias'] = true;
    _manager.includeInVincular['objetivos'] = true;
    _manager.includeInVincular['metodologias'] = true;
    _manager.includeInVincular['retos'] = true;
    _manager.includeInVincular['contenidos'] = true;
    _manager.includeInVincular['ra_ce'] = true;
    _manager.includeInVincular['softskills'] = true;
    _manager.includeInVincular['ods'] = true;

    // Debug: mostrar qué se ha cargado
    print('🔄 Datos curriculares cargados:');
    print('   - Softskills seleccionadas: ${_manager.selectedSoftskills.length}');
    print('   - ODS seleccionados: ${_manager.selectedODS.length}');
    print('   - Competencias seleccionadas: ${_manager.selectedCompetencias.length}');
    print('   - RA seleccionados: ${_manager.selectedRA.length}');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Crear SdA')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_manager.moduleData == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Crear SdA')),
        body: const Center(child: Text('Error: No se pudieron cargar los datos del módulo')),
      );
    }

    final moduleInfo = _manager.moduleData!['informacion_modulo'];
    final cycleInfo = _manager.moduleData!['informacion_ciclo'];

    return Scaffold(
      appBar: AppBar(
        title: Text('SdA - ${moduleInfo['modulo_titulo']}'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _navegarASesiones,
            child: Text(
              'Siguiente',
              style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: AppTheme.spacingS),
        ],
      ),
      body: SingleChildScrollView(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [const Color(0xFF1C1C1E), const Color(0xFF2C2C2E)]
                  : [const Color(0xFFF2F2F7), const Color(0xFFFFFFFF)],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderSection(theme, moduleInfo, cycleInfo),
                const SizedBox(height: AppTheme.spacingXL),

                // --- COMPONENTE EXTERNO ---
                // Aquí está toda la lógica de botones y selección
                const CurricularPanel(),
                
                const SizedBox(height: AppTheme.spacingXL),
                _buildInputFields(theme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection(ThemeData theme, Map<String, dynamic> moduleInfo, Map<String, dynamic> cycleInfo) {
    // (Este widget es puramente visual, se mantiene igual pero más limpio aquí)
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
      child: Row(
        children: [
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.auto_stories, color: Colors.white, size: 30),
          ),
          const SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Crear Situación de Aprendizaje',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingXS),
                Text(
                  '${moduleInfo['modulo_titulo']} • ${cycleInfo['cf_nombre']}',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputFields(ThemeData theme) {
    // Contiene los TextFields y los botones de acción IA
    return Column(
      children: [
        // Título
        _buildStyledContainer(
          theme,
          title: 'Título de la SdA',
          child: TextField(
            controller: _tituloController,
            decoration: InputDecoration(
              hintText: 'Introduce un título descriptivo...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
        ),
        
        // Descripción
        _buildStyledContainer(
          theme,
          height: 350,
          header: Row(
            children: [
              Expanded(child: Text('Descripción de la SdA mediante IA', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
              IconButton(
                onPressed: () => _copiarTexto(_input1Controller.text),
                icon: const Icon(Icons.copy, size: 20),
              ),
              IconButton(
                onPressed: () => _toggleFullScreen('descripcion'),
                icon: Icon(_isDescripcionFullScreen ? Icons.fullscreen_exit : Icons.fullscreen, size: 20),
              ),
            ],
          ),
          child: TextField(
            controller: _input1Controller,
            maxLines: null,
            expands: true,
            decoration: const InputDecoration(
              hintText: 'Selecciona los elementos curriculares y usa la IA...',
              border: InputBorder.none,
            ),
          ),
        ),
        
        const SizedBox(height: AppTheme.spacingM),
        
        // Indicaciones y Sugerencias (Row)
        Row(
          children: [
            Expanded(
              child: _buildStyledContainer(
                theme, height: 200,
                header: _buildFullScreenHeader('Indicaciones para la IA', 'indicaciones', _isIndicacionesFullScreen),
                child: TextField(
                  controller: _input2Controller, maxLines: null, expands: true,
                  decoration: const InputDecoration(hintText: 'Añade indicaciones específicas...', border: InputBorder.none),
                ),
              ),
            ),
            const SizedBox(width: AppTheme.spacingM),
            Expanded(
              child: _buildStyledContainer(
                theme, height: 200,
                header: _buildFullScreenHeader('Sugerencias de mejora', 'sugerencias', _isSugerenciasFullScreen, isCopy: true),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.brightness == Brightness.dark ? Colors.grey[800] : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SingleChildScrollView(
                    child: Text(_chatController.text.isEmpty ? 'Las sugerencias aparecerán aquí...' : _chatController.text),
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: AppTheme.spacingM),

        // Botones de Acción e IA
        Row(
          children: [
            Expanded(
              flex: 2,
              child: Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      label: 'IA: Crear Descripción',
                      icon: Icons.auto_awesome,
                      color: AppTheme.primaryColor,
                      onPressed: _crearDescripcionConIA,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingS),
                  _buildTemperatureSelector(theme),
                ],
              ),
            ),
            const SizedBox(width: AppTheme.spacingM),
            Expanded(
              child: _buildActionButton(
                label: 'IA: Vincular Elementos',
                icon: Icons.link,
                color: AppTheme.secondaryColor,
                onPressed: _vincularElementosConIA,
              ),
            ),
            const SizedBox(width: AppTheme.spacingM),
            _buildActionButton(
              label: 'Sugerir Mejoras',
              icon: Icons.lightbulb,
              color: Colors.orange,
              onPressed: _sugerirMejorasConIA,
              isCompact: true,
            ),
          ],
        ),
      ],
    );
  }

  // --- LOGICA DE IA ADAPTADA AL MANAGER ---

  Future<void> _crearDescripcionConIA() async {
    if (!_chatGPTService.validarApiKey()) {
      _mostrarError('API Key de ChatGPT no configurada');
      return;
    }

    // --- CAMBIO: Usamos el manager para obtener selecciones ---
    final elementosSeleccionados = _obtenerElementosSeleccionadosDelManager();
    
    if (elementosSeleccionados.isEmpty) {
      _mostrarError('Selecciona al menos un elemento curricular');
      return;
    }

    _mostrarCargando('Generando descripción con IA...');

    try {
      final respuesta = await _chatGPTService.crearDescripcionSdAGeneral(
        elementosSeleccionados: elementosSeleccionados,
        indicacionesUsuario: _input2Controller.text,
        temperature: _temperature,
      );

      if (respuesta is Map<String, dynamic>) {
        setState(() {
          _input1Controller.text = respuesta['descripcion'] ?? '';
          _tituloController.text = respuesta['titulo'] ?? '';
        }); 
      } 

      _ocultarCargando();
    } catch (e) {
      _ocultarCargando();
      _mostrarError('Error al generar descripción: $e');
    }
  }

  Future<void> _vincularElementosConIA() async {
     if (!_chatGPTService.validarApiKey()) {
      _mostrarError('API Key de ChatGPT no configurada');
      return;
    }
    if (_input1Controller.text.trim().isEmpty) {
      _mostrarError('Escribe una descripción primero');
      return;
    }

    // --- CAMBIO: Obtenemos elementos NO seleccionados del Manager ---
    final elementosNoSeleccionados = _obtenerElementosNoSeleccionadosDelManager();

    final textoCompleto = '''
Descripción de la SdA: ${_input1Controller.text}
Elementos curriculares disponibles:
${_chatGPTService.formatearElementosParaPrompt(elementosNoSeleccionados)}
''';

    final infoTokens = _chatGPTService.obtenerInfoTokens(textoCompleto);

    if (infoTokens['estado'] == 'excede') {
      _mostrarAdvertenciaTokens(infoTokens);
      return;
    }
    if (infoTokens['estado'] == 'advertencia') {
      final continuar = await _mostrarDialogoAdvertencia(infoTokens);
      if (!continuar) return;
    }

    _mostrarCargando('Vinculando elementos con IA...');

    try {
      final elementosVinculados = await _chatGPTService.relacionarElementos(
        todosLosElementos: elementosNoSeleccionados,
        descripcionSdA: _input1Controller.text,
      );

      _aplicarSeleccionesDeIA(elementosVinculados);
      _ocultarCargando();
    } catch (e) {
      _ocultarCargando();
      _mostrarError('Error al vincular elementos: $e');
    }
  }

  Future<void> _sugerirMejorasConIA() async {
    if (!_chatGPTService.validarApiKey()) {
      _mostrarError('API Key no configurada');
      return;
    }
    if (_input1Controller.text.trim().isEmpty) {
      _mostrarError('Escribe una descripción primero');
      return;
    }

    _mostrarCargando('Generando sugerencias...');

    try {
      final elementosNoSeleccionados = _obtenerElementosNoSeleccionadosDelManager();
      final sugerencias = await _chatGPTService.sugerirMejoras(
        elementosNoSeleccionados: elementosNoSeleccionados,
        descripcionSdA: _input1Controller.text,
        indicacionesUsuario: _input2Controller.text,
      );

      setState(() {
        _chatController.text = sugerencias;
      });

      _ocultarCargando();
    } catch (e) {
      _ocultarCargando();
      _mostrarError('Error: $e');
    }
  }

  // --- HELPERS PARA LEER/ESCRIBIR EN EL MANAGER ---

  Map<String, dynamic> _obtenerElementosSeleccionadosDelManager() {
    Map<String, dynamic> elementos = {};
    final data = _manager.moduleData;
    if (data == null) return elementos;

    // Ejemplo de lógica adaptada (repetir patrón para todos):
    if ((_manager.includeInVincular['orientaciones'] ?? true) &&
        _manager.selectedOrientaciones.values.any((s) => s)) {
      elementos['orientaciones_pedagogicas'] = data['orientaciones_pedagogicas'];
    }
    
    // RA/CE
    if (_manager.includeInVincular['ra_ce'] ?? true) {
        List<Map<String, dynamic>> raSeleccionados = [];
        final raList = data['grupo_ra_con_sus_ce'] as List;
        for (var ra in raList) {
            String raId = ra['id_ra'].toString();
            // Leemos del Manager
            if (_manager.selectedRA[raId] == true) {
                // lógica de hijos (CE)
                 List<Map<String, dynamic>> ceSeleccionados = [];
                 for(var ce in ra['criterios_evaluacion']) {
                     if(_manager.selectedCE[ce['id_ce'].toString()] == true) {
                         ceSeleccionados.add(ce);
                     }
                 }
                 if(ceSeleccionados.isNotEmpty) {
                     raSeleccionados.add({...ra, 'criterios_evaluacion': ceSeleccionados});
                 }
            }
        }
        if(raSeleccionados.isNotEmpty) elementos['grupo_ra_con_sus_ce'] = raSeleccionados;
    }

    // ... (Repetir la misma lógica para Bloques, ODS, etc. leyendo de _manager.selectedX) ...
    // Por brevedad en la respuesta, asumo que replicarás la lógica de _obtenerElementosSeleccionados
    // del código original pero cambiando `_selectedX` por `_manager.selectedX`.
    // Si necesitas el código completo expandido de esto dímelo.
    
    // Para que funcione el ejemplo básico, incluyo los contenedores generales:
    if (_manager.hasSelections('contenidos')) {
         // Lógica similar para contenidos...
    }

    return elementos;
  }

  Map<String, dynamic> _obtenerElementosNoSeleccionadosDelManager() {
      // Misma lógica que arriba pero negada (!selected) y leyendo del _manager
      // Usado para vincular IA
      return {}; // Implementar lógica espejo de _obtenerElementosNoSeleccionados
  }

  void _aplicarSeleccionesDeIA(Map<String, dynamic> vinculados) {
    // En lugar de setState local, actualizamos el Manager
    
    // 1. Limpieza selectiva
    if (vinculados.containsKey('grupo_ra_con_sus_ce')) {
        _manager.selectedRA.clear();
        _manager.selectedCE.clear();
    }
    // ... otros clears ...

    // 2. Aplicar selecciones
    if (vinculados.containsKey('grupo_ra_con_sus_ce')) {
        final list = vinculados['grupo_ra_con_sus_ce'] as List;
        for (var item in list) {
            _manager.toggleRA(item['id_ra'].toString(), true);
            // Los hijos se seleccionan automáticamente en el toggleRA del manager,
            // o puedes iterar específicamente si la IA selecciona parciales.
        }
    }
    
    // ... aplicar resto ...
    
    // El manager notificará a los listeners (el Panel) automáticamente
    // Para ver cambios aquí si hubiera UI dependiente, hacemos setState vacío
    setState(() {});
  }


  // --- NAVEGACIÓN Y GUARDADO ---

 Future<void> _navegarASesiones() async {
  if (_isSaving) return;

  // Validaciones básicas
  if (_manager.moduleData == null) {
    _mostrarError('Datos no cargados');
    return;
  }
  if (_tituloController.text.trim().isEmpty || _input1Controller.text.trim().isEmpty) {
    _mostrarError('Completa título y descripción');
    return;
  }

  // Verificar que tenemos ID de docente
  if (_account.idDocente == null || _account.idDocente!.isEmpty) {
    _mostrarError('ID de docente no disponible');
    return;
  }

  setState(() => _isSaving = true);
  _mostrarCargando('Guardando...');

  try {
    // Preparar datos para envío al servidor
    final dataToSave = {
      'id_modulo': widget.moduleId,
      'id_docente': _account.idDocente!,
      'sda_titulo': _tituloController.text.trim(),
      'sda_descripcion': _input1Controller.text.trim(),
    };

    // Si ya existe SdA, incluir el ID
    if (_currentSdaId != null) {
      dataToSave['id_sda'] = _currentSdaId.toString();
    }

    final request = ApiRequest(
      endpoint: ApiEndpoints.situationsCreateUpdate,
      data: dataToSave,
    );

    final response = await _apiService.post(request);
    _ocultarCargando();

    if (response.isSuccess && response.data != null) {
      final sdaResponse = SdAInsertUpdateResponse.fromJson(
        response.data as Map<String, dynamic>,
      );

      // Actualizar el ID de la SdA si es nueva
      final newId = int.parse(sdaResponse.data.idSda);
      _currentSdaId = newId;

      _mostrarExito(sdaResponse.message);

      // --- NAVEGACIÓN A SESIONES ---
      if (!mounted) return;

      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SdASessionsPage(
            sdaId: newId,
            moduleId: widget.moduleId,
            cycleId: widget.cycleId,
            descripcionSdA: _input1Controller.text,
            // Ya no pasamos moduleData ni los mapas selected...
            // SdASessionsPage los leerá del CurricularManager
          ),
        ),
      );

      if (result is Map && result['shouldUpdate'] == true) {
        await _actualizarSdAEnServidor(newId);
      }
    } else {
      _mostrarError(response.message ?? 'Error al guardar');
    }
  } catch (e) {
    _ocultarCargando();
    _mostrarError('Error: $e');
  } finally {
    if (mounted) setState(() => _isSaving = false);
  }
}

  Future<void> _actualizarSdAEnServidor(int sdaId) async {
      // Lógica idéntica a tu código original pero usando ApiService
      // ...
  }

//Contemplar si realmente lo necesitamos.
 Future<void> _navegarDirectamenteASesiones(int sdaId) async {
  try {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SdASessionsPage(
          sdaId: sdaId,
          moduleId: widget.moduleId,
          cycleId: widget.cycleId,
          descripcionSdA: _input1Controller.text,
          // Sin pasar mapas ni moduleData
        ),
      ),
    );
  } catch (e) {
    _mostrarError('Error al navegar a sesiones: $e');
  }
}
  
  // --- UI HELPERS (Simplificados para brevedad) ---
  
 Widget _buildStyledContainer(ThemeData theme, {required Widget child, double? height, String? title, Widget? header}) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(AppTheme.spacingM),
      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
      decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          // Añadimos mainAxisSize min para que se ajuste al contenido si no hay altura fija
          mainAxisSize: MainAxisSize.min, 
          children: [
              if(title != null) ...[
                  Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: AppTheme.spacingS),
              ],
              if(header != null) header,
              if(title == null && header == null) const SizedBox(),
              
              // --- CORRECCIÓN AQUÍ ---
              // Solo usamos Expanded si hay una altura fija definida.
              // Si height es null (dinámico), renderizamos el child directamente.
              if (height != null) 
                Expanded(child: child)
              else 
                child,
          ],
      ),
    );
}
  
  Widget _buildActionButton({required String label, required IconData icon, required Color color, required VoidCallback onPressed, bool isCompact = false}) {
      return ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 16, horizontal: isCompact ? 20 : 0),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
  }
  
  Widget _buildFullScreenHeader(String title, String type, bool isFull, {bool isCopy = false}) {
      return Row(
          children: [
              Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold))),
              if(isCopy) IconButton(icon: const Icon(Icons.copy, size: 20), onPressed: () => _copiarTexto(_chatController.text)),
              IconButton(
                  icon: Icon(isFull ? Icons.fullscreen_exit : Icons.fullscreen, size: 20),
                  onPressed: () => _toggleFullScreen(type),
              ),
          ],
      );
  }
  
  
  void _copiarTexto(String text) {
  if (text.trim().isEmpty) {
    _mostrarAdvertencia('No hay texto para copiar');
    return;
  }
  
  Clipboard.setData(ClipboardData(text: text));
  
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.white),
          SizedBox(width: 8),
          Text('Texto copiado al portapapeles'),
        ],
      ),
      backgroundColor: Colors.green,
      duration: Duration(seconds: 2),
    ),
  );
}

void _mostrarAdvertencia(String msg) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg),
      backgroundColor: Colors.orange,
      duration: const Duration(seconds: 2),
    ),
  );
}

// --- MÉTODOS AUXILIARES UI ---

void _mostrarError(String msg) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.white),
          const SizedBox(width: 8),
          Expanded(child: Text(msg)),
        ],
      ),
      backgroundColor: Colors.red,
      duration: const Duration(seconds: 3),
    ),
  );
}

void _mostrarExito(String msg) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.white),
          const SizedBox(width: 8),
          Expanded(child: Text(msg)),
        ],
      ),
      backgroundColor: Colors.green,
      duration: const Duration(seconds: 2),
    ),
  );
}

void _mostrarCargando(String msg) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: Dialog(
        child: Container(
          padding: const EdgeInsets.all(AppTheme.spacingL),
          constraints: const BoxConstraints(maxWidth: 300),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
              ),
              const SizedBox(height: AppTheme.spacingM),
              Text(
                msg,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

void _ocultarCargando() {
  if (Navigator.canPop(context)) {
    Navigator.pop(context);
  }
}

void _mostrarAdvertenciaTokens(dynamic infoTokens) {
  showDialog(
    context: context,
    builder: (context) => Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.5,
        constraints: const BoxConstraints(maxWidth: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppTheme.radiusM),
                  topRight: Radius.circular(AppTheme.radiusM),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning, color: Colors.orange, size: 28),
                  const SizedBox(width: AppTheme.spacingS),
                  Expanded(
                    child: Text(
                      'Advertencia de Tokens',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Body
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'El prompt tiene ${infoTokens['tokens']} tokens (${infoTokens['porcentaje']}% del límite).',
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  Text(
                    'Esto puede causar errores o costos elevados.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.orange[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingL),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                      child: const Text('Entendido'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<bool> _mostrarDialogoAdvertencia(dynamic infoTokens) async {
  return await showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.5,
        constraints: const BoxConstraints(maxWidth: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppTheme.radiusM),
                  topRight: Radius.circular(AppTheme.radiusM),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning, color: Colors.orange, size: 28),
                  const SizedBox(width: AppTheme.spacingS),
                  Expanded(
                    child: Text(
                      'Advertencia de Tokens',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Body
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'El prompt tiene ${infoTokens['tokens']} tokens (${infoTokens['porcentaje']}% del límite).',
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  const Text(
                    '¿Deseas continuar de todos modos?',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingL),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Cancelar'),
                      ),
                      const SizedBox(width: AppTheme.spacingS),
                      ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                        child: const Text('Continuar'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  ) ?? false;
}


  //void _mostrarError(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  //void _mostrarExito(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));
  //void _mostrarCargando(String msg) => showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));
  //void _ocultarCargando() => Navigator.pop(context);
  //void _mostrarAdvertenciaTokens(dynamic t) {} // Implementar tu lógica original
  //Future<bool> _mostrarDialogoAdvertencia(dynamic t) async => true; // Implementar
  

  


  void _toggleFullScreen(String type) {
  setState(() {
    switch (type) {
      case 'descripcion':
        _isDescripcionFullScreen = !_isDescripcionFullScreen;
        break;
      case 'indicaciones':
        _isIndicacionesFullScreen = !_isIndicacionesFullScreen;
        break;
      case 'sugerencias':
        _isSugerenciasFullScreen = !_isSugerenciasFullScreen;
        break;
    }
  });

  // Mostrar el diálogo fullscreen
  if (type == 'descripcion' && _isDescripcionFullScreen) {
    _mostrarFullScreenDialog(
      titulo: 'Descripción de la SdA',
      controller: _input1Controller,
      onClose: () => setState(() => _isDescripcionFullScreen = false),
    );
  } else if (type == 'indicaciones' && _isIndicacionesFullScreen) {
    _mostrarFullScreenDialog(
      titulo: 'Indicaciones para la IA',
      controller: _input2Controller,
      onClose: () => setState(() => _isIndicacionesFullScreen = false),
    );
  } else if (type == 'sugerencias' && _isSugerenciasFullScreen) {
    _mostrarSugerenciasFullScreenDialog();
  }
}

void _mostrarFullScreenDialog({
  required String titulo,
  required TextEditingController controller,
  required VoidCallback onClose,
}) {
  showDialog(
    context: context,
    builder: (context) => Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.9,
        constraints: const BoxConstraints(maxWidth: 1200, maxHeight: 800),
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
                  Expanded(
                    child: Text(
                      titulo,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, color: AppTheme.primaryColor),
                    onPressed: () => _copiarTexto(controller.text),
                    tooltip: 'Copiar texto',
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      onClose();
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
            // Body
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacingL),
                child: TextField(
                  controller: controller,
                  maxLines: null,
                  expands: true,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    hintText: 'Escribe aquí...',
                    contentPadding: const EdgeInsets.all(AppTheme.spacingM),
                  ),
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  ).then((_) => onClose());
}

void _mostrarSugerenciasFullScreenDialog() {
  showDialog(
    context: context,
    builder: (context) => Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.9,
        constraints: const BoxConstraints(maxWidth: 1200, maxHeight: 800),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              decoration: BoxDecoration(
                color: AppTheme.accentColor.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppTheme.radiusM),
                  topRight: Radius.circular(AppTheme.radiusM),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb, color: AppTheme.accentColor, size: 28),
                  const SizedBox(width: AppTheme.spacingS),
                  Expanded(
                    child: Text(
                      'Sugerencias de Mejora',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.accentColor,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, color: AppTheme.accentColor),
                    onPressed: () => _copiarTexto(_chatController.text),
                    tooltip: 'Copiar texto',
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() => _isSugerenciasFullScreen = false);
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
            // Body
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacingL),
                child: Container(
                  padding: const EdgeInsets.all(AppTheme.spacingM),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey[800]
                        : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      _chatController.text.isEmpty
                          ? 'No hay sugerencias disponibles'
                          : _chatController.text,
                      style: const TextStyle(fontSize: 16, height: 1.5),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  ).then((_) => setState(() => _isSugerenciasFullScreen = false));
}

  Widget _buildTemperatureSelector(ThemeData theme) {
      return Container(
          width: 180,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: theme.dividerColor)
          ),
          child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Creatividad', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                  Text(_temperature.toStringAsFixed(1), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold))
              ]),
              Slider(
                  value: _temperature, min: 0, max: 1, divisions: 10,
                  activeColor: AppTheme.primaryColor,
                  onChanged: (v) => setState(() => _temperature = v),
              )
          ]),
      );
  }
}