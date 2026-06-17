import 'package:flutter/material.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/services/api/api_service.dart';
import 'package:thinkeducation/services/api/api_models.dart';
import 'package:thinkeducation/services/api/endpoints.dart';
import 'package:thinkeducation/pages/SdA/sda_preview_page.dart';

class SdAInfoPage extends StatefulWidget {
  final Map<String, dynamic>? sdaData;
  final Map<String, dynamic> moduleData;
  final Map<String, dynamic> cycleData;
  final bool isFullscreen;

  const SdAInfoPage({
    super.key,
    this.sdaData,
    required this.moduleData,
    required this.cycleData,
    this.isFullscreen = false,
  });

  @override
  State<SdAInfoPage> createState() => _SdAInfoPageState();
}

class _SdAInfoPageState extends State<SdAInfoPage> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _sdaDetailData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _apiService.initialize(environment: 'development');
    _loadSdADetail();
  }

  Future<void> _loadSdADetail() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final moduleId = widget.moduleData['id_modulo'] ?? widget.moduleData['id'];
      if (moduleId == null) {
        throw Exception('No se encontró el ID del módulo');
      }

      // Si tenemos una SdA específica seleccionada, cargar solo esa SdA
      // De lo contrario, cargar todas las SdAs del módulo
      final endpoint = ApiEndpoints.replacePathParams(
        ApiEndpoints.sdas,
        {'id': moduleId}
      );

      final request = ApiRequest(
        endpoint: endpoint,
      );

      final response = await _apiService.get<Map<String, dynamic>>(request);

      if (response.isSuccess && response.data != null) {
        setState(() {
          _sdaDetailData = response.data;
          _isLoading = false;
        });
      } else {
        throw Exception(response.message ?? 'Error al cargar los datos de la SdA');
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: AppTheme.spacingM),
            Text(
              'Error al cargar la SdA',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
            const SizedBox(height: AppTheme.spacingS),
            Text(
              _error!,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spacingM),
            ElevatedButton(
              onPressed: _loadSdADetail,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (_sdaDetailData == null) {
      return Center(
        child: Text(
          'No se encontraron datos de la SdA',
          style: theme.textTheme.bodyLarge,
        ),
      );
    }

    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(theme),
                const SizedBox(height: AppTheme.spacingL),
                _buildContextualizationSection(theme),
                const SizedBox(height: AppTheme.spacingL),
                _buildChallengeSection(theme),
                const SizedBox(height: AppTheme.spacingL),
                _buildCurricularElementsSection(theme),
                const SizedBox(height: AppTheme.spacingL),
                _buildEvaluationSection(theme),
                const SizedBox(height: AppTheme.spacingL),
                _buildSoftSkillsSection(theme),
                const SizedBox(height: AppTheme.spacingL),
                _buildMethodologySection(theme),
                const SizedBox(height: AppTheme.spacingL),
                _buildDidacticSequenceSection(theme),
                const SizedBox(height: AppTheme.spacingL),
                _buildSessionStructureSection(theme),
              ],
            ),
          ),
        ),
        // Botones en la esquina superior derecha
        Positioned(
          top: AppTheme.spacingM,
          right: AppTheme.spacingM,
          child: Row(
            children: [
              // Botón de preview
              Container(
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusS),
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: IconButton(
                  onPressed: () => _openPreview(context),
                  icon: const Icon(Icons.preview),
                  tooltip: 'Vista previa para imprimir',
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: AppTheme.spacingS),
              // Botón fullscreen
              Container(
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusS),
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: IconButton(
                  onPressed: () => _toggleFullscreen(context),
                  icon: Icon(widget.isFullscreen ? Icons.fullscreen_exit : Icons.fullscreen),
                  tooltip: widget.isFullscreen ? 'Salir de pantalla completa' : 'Abrir en pantalla completa',
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Map<String, dynamic>? get _currentSda {
    if (_sdaDetailData == null || _sdaDetailData!['situaciones_aprendizaje'] == null) {
      return null;
    }

    final sdas = _sdaDetailData!['situaciones_aprendizaje'] as List;
    if (sdas.isEmpty) return null;

    // Si tenemos sdaData del widget, buscar la SdA específica, sino usar la primera
    if (widget.sdaData != null) {
      final targetId = widget.sdaData!['id_sda'];
      return sdas.firstWhere(
        (sda) => sda['id_sda'] == targetId,
        orElse: () => sdas.first,
      );
    }

    return sdas.first;
  }

  String _getObjetivosGenerales() {
    if (_currentSda == null || _currentSda!['sesiones'] == null) return 'Sin objetivos';

    final sesiones = _currentSda!['sesiones'] as List;
    final objetivos = <String>{};

    for (final sesion in sesiones) {
      if (sesion['objetivos_generales'] != null) {
        final objList = sesion['objetivos_generales'] as List;
        for (final obj in objList) {
          objetivos.add('${obj['og_descripcion']}');
        }
      }
    }

    return objetivos.isEmpty ? 'Sin objetivos' : '• ${objetivos.join('\n• ')}';
  }

  String _getODSDescription() {
    if (_currentSda == null || _currentSda!['sesiones'] == null) return 'Sin ODS definidos';

    final sesiones = _currentSda!['sesiones'] as List;
    final ods = <String>{};

    for (final sesion in sesiones) {
      if (sesion['retos_xxi'] != null) {
        final retos = sesion['retos_xxi'] as List;
        for (final reto in retos) {
          ods.add('${reto['reto_titulo']}: ${reto['reto_descripcion']}');
        }
      }
    }

    return ods.isEmpty ? 'Sin ODS definidos' : ods.join('\n');
  }

  String _getCompetenciasProfesionales() {
    if (_currentSda == null || _currentSda!['sesiones'] == null) return 'Sin competencias';

    final sesiones = _currentSda!['sesiones'] as List;
    final competencias = <String>{};

    for (final sesion in sesiones) {
      if (sesion['competencias'] != null) {
        final compList = sesion['competencias'] as List;
        for (final comp in compList) {
          competencias.add('${comp['ccps_letra']}) ${comp['ccps_descripcion']}');
        }
      }
    }

    return competencias.isEmpty ? 'Sin competencias' : competencias.join('\n');
  }

  List<List<String>> _getElementosCurriculares() {
    if (_currentSda == null || _currentSda!['sesiones'] == null) {
      return [['Sin datos', 'Sin datos', 'Sin datos']];
    }

    final Map<String, Map<String, dynamic>> rasMap = {};
    final Map<String, Set<String>> cesMap = {};
    final Map<String, Set<String>> contenidosMap = {};

    final sesiones = _currentSda!['sesiones'] as List;

    // Recopilar datos de todas las sesiones
    for (final sesion in sesiones) {
      // RAs y CEs de actividades
      if (sesion['actividades'] != null) {
        final actividades = sesion['actividades'] as List;
        for (final actividad in actividades) {
          if (actividad['evaluaciones'] != null) {
            final evaluaciones = actividad['evaluaciones'] as List;
            for (final evaluacion in evaluaciones) {
              if (evaluacion['vinculaciones_ce'] != null &&
                  evaluacion['vinculaciones_ce']['resultados_aprendizaje'] != null) {
                final ras = evaluacion['vinculaciones_ce']['resultados_aprendizaje'] as List;
                for (final ra in ras) {
                  final raId = ra['id_ra'].toString();
                  rasMap[raId] = {
                    'descripcion': ra['ra_descripcion'],
                    'orden': ra['ra_orden']
                  };

                  if (ra['criterios'] != null) {
                    cesMap[raId] ??= <String>{};
                    final criterios = ra['criterios'] as List;
                    for (final ce in criterios) {
                      cesMap[raId]!.add(ce['ce_descripcion']);
                    }
                  }
                }
              }
            }
          }
        }
      }

      // Contenidos de sesión
      if (sesion['contenidos'] != null) {
        final contenidos = sesion['contenidos'] as List;
        for (final bloque in contenidos) {
          final bloqueDesc = bloque['contenido_titulo'] ?? '';
          if (bloqueDesc.isNotEmpty) {
            contenidosMap[bloqueDesc] ??= <String>{};

            if (bloque['elementos'] != null) {
              final elementos = bloque['elementos'] as List;
              for (final elemento in elementos) {
                final elementoDesc = elemento['elemento_contenidos_descripcion'] ?? '';
                if (elementoDesc.isNotEmpty) {
                  contenidosMap[bloqueDesc]!.add(elementoDesc);
                }
              }
            }
          }
        }
      }
    }

    final rows = <List<String>>[];
    final rasList = rasMap.entries.toList()
      ..sort((a, b) => (a.value['orden'] ?? 0).compareTo(b.value['orden'] ?? 0));

    // Construir texto de contenidos con estructura jerárquica
    final contenidosTextList = <String>[];
    final sortedTitulos = contenidosMap.keys.toList()..sort();

    for (final titulo in sortedTitulos) {
      contenidosTextList.add(titulo);
      final elementos = contenidosMap[titulo]!.toList()..sort();
      for (final elemento in elementos) {
        contenidosTextList.add('    • $elemento');
      }
    }

    final contenidosText = contenidosTextList.isEmpty ? 'Sin contenidos' : contenidosTextList.join('\n');

    for (final raEntry in rasList) {
      final raId = raEntry.key;
      final raData = raEntry.value;
      final ces = cesMap[raId] ?? <String>{};
      final cesList = ces.toList()..sort();

      rows.add([
        raData['descripcion'] ?? '',
        cesList.isEmpty ? 'Sin criterios' : cesList.join('\n'),
        contenidosText,
      ]);
    }

    return rows.isEmpty ? [['Sin datos', 'Sin datos', 'Sin datos']] : rows;
  }

  List<List<String>> _getEvaluacionData() {
    if (_currentSda == null || _currentSda!['sesiones'] == null) {
      return [['Sin datos', 'Sin datos', 'Sin datos', 'Sin datos']];
    }

    final Map<String, Map<String, dynamic>> rasMap = {};
    final Map<String, List<Map<String, dynamic>>> cesMap = {};
    final sesiones = _currentSda!['sesiones'] as List;

    for (final sesion in sesiones) {
      if (sesion['actividades'] != null) {
        final actividades = sesion['actividades'] as List;
        for (final actividad in actividades) {
          if (actividad['evaluaciones'] != null) {
            final evaluaciones = actividad['evaluaciones'] as List;
            for (final evaluacion in evaluaciones) {
              if (evaluacion['vinculaciones_ce'] != null &&
                  evaluacion['vinculaciones_ce']['resultados_aprendizaje'] != null) {
                final ras = evaluacion['vinculaciones_ce']['resultados_aprendizaje'] as List;
                for (final ra in ras) {
                  final raId = ra['id_ra'].toString();
                  rasMap[raId] = {
                    'descripcion': ra['ra_descripcion'],
                    'orden': ra['ra_orden']
                  };

                  if (ra['criterios'] != null) {
                    cesMap[raId] ??= [];
                    final criterios = ra['criterios'] as List;
                    for (final ce in criterios) {
                      cesMap[raId]!.add({
                        'descripcion': ce['ce_descripcion'],
                        'orden': ce['ce_orden'],
                        'tipo': evaluacion['evaluacion_tipo'],
                        'evaluador': evaluacion['evaluacion_evaluador'],
                      });
                    }
                  }
                }
              }
            }
          }
        }
      }
    }

    final rows = <List<String>>[];
    final rasList = rasMap.entries.toList()
      ..sort((a, b) => (a.value['orden'] ?? 0).compareTo(b.value['orden'] ?? 0));

    for (final raEntry in rasList) {
      final raId = raEntry.key;
      final raData = raEntry.value;
      final ces = cesMap[raId] ?? [];

      if (ces.isEmpty) {
        // Si no hay CEs, mostrar solo el RA
        rows.add([
          raData['descripcion'] ?? '',
          'Sin criterios',
          'Sin método',
          'Sin evaluador',
        ]);
      } else {
        // Mostrar el RA en la primera fila, después solo los CEs
        for (int i = 0; i < ces.length; i++) {
          final ce = ces[i];
          rows.add([
            i == 0 ? raData['descripcion'] ?? '' : '', // Solo mostrar RA en la primera fila
            (ce['descripcion'] as String).length > 3
              ? (ce['descripcion'] as String).substring(0, 3)
              : ce['descripcion'],
            ce['tipo'] ?? '',
            ce['evaluador'] ?? '',
          ]);
        }
      }
    }

    return rows.isEmpty ? [['Sin datos', 'Sin datos', 'Sin datos', 'Sin datos']] : rows;
  }

  List<Map<String, dynamic>> _getEvaluacionDataGrouped() {
    if (_currentSda == null || _currentSda!['sesiones'] == null) {
      return [{'ra': 'Sin datos', 'rows': [['', 'Sin datos', 'Sin datos', 'Sin datos']]}];
    }

    final Map<String, Map<String, dynamic>> rasMap = {};
    final Map<String, List<Map<String, dynamic>>> cesMap = {};
    final sesiones = _currentSda!['sesiones'] as List;

    for (final sesion in sesiones) {
      if (sesion['actividades'] != null) {
        final actividades = sesion['actividades'] as List;
        for (final actividad in actividades) {
          if (actividad['evaluaciones'] != null) {
            final evaluaciones = actividad['evaluaciones'] as List;
            for (final evaluacion in evaluaciones) {
              if (evaluacion['vinculaciones_ce'] != null &&
                  evaluacion['vinculaciones_ce']['resultados_aprendizaje'] != null) {
                final ras = evaluacion['vinculaciones_ce']['resultados_aprendizaje'] as List;
                for (final ra in ras) {
                  final raId = ra['id_ra'].toString();
                  rasMap[raId] = {
                    'descripcion': ra['ra_descripcion'],
                    'orden': ra['ra_orden']
                  };

                  if (ra['criterios'] != null) {
                    cesMap[raId] ??= [];
                    final criterios = ra['criterios'] as List;
                    for (final ce in criterios) {
                      cesMap[raId]!.add({
                        'descripcion': ce['ce_descripcion'],
                        'orden': ce['ce_orden'],
                        'tipo': evaluacion['evaluacion_tipo'],
                        'evaluador': evaluacion['evaluacion_evaluador'],
                      });
                    }
                  }
                }
              }
            }
          }
        }
      }
    }

    final groupedData = <Map<String, dynamic>>[];
    final rasList = rasMap.entries.toList()
      ..sort((a, b) => (a.value['orden'] ?? 0).compareTo(b.value['orden'] ?? 0));

    for (final raEntry in rasList) {
      final raId = raEntry.key;
      final raData = raEntry.value;
      final ces = cesMap[raId] ?? [];

      if (ces.isEmpty) {
        groupedData.add({
          'ra': raData['descripcion'] ?? '',
          'rows': [['', 'Sin criterios', 'Sin método', 'Sin evaluador']]
        });
      } else {
        // Agrupar CE repetidos
        final Map<String, List<Map<String, dynamic>>> groupedCEs = {};
        for (final ce in ces) {
          final ceDesc = ce['descripcion'] ?? '';
          groupedCEs[ceDesc] ??= [];
          groupedCEs[ceDesc]!.add(ce);
        }

        final rows = <List<String>>[];
        for (final entry in groupedCEs.entries) {
          final ceDesc = entry.key;
          final ceList = entry.value;

          // Agrupar métodos y evaluadores
          final metodos = ceList.map((ce) => ce['tipo'] ?? '').toSet().toList();
          final evaluadores = ceList.map((ce) => ce['evaluador'] ?? '').toSet().toList();

          rows.add([
            '', // El RA se muestra por separado
            ceDesc, // Descripción completa del CE
            metodos.join('\n'), // Múltiples métodos en líneas separadas
            evaluadores.join('\n'), // Múltiples evaluadores en líneas separadas
          ]);
        }
        groupedData.add({
          'ra': raData['descripcion'] ?? '',
          'rows': rows
        });
      }
    }

    return groupedData.isEmpty ? [{'ra': 'Sin datos', 'rows': [['', 'Sin datos', 'Sin datos', 'Sin datos']]}] : groupedData;
  }

  List<List<String>> _getSoftSkillsData() {
    if (_currentSda == null || _currentSda!['sesiones'] == null) {
      return [['Sin datos', 'Sin datos', 'Sin datos']];
    }

    final Map<String, Map<String, dynamic>> skillsMap = {};
    final sesiones = _currentSda!['sesiones'] as List;

    for (final sesion in sesiones) {
      if (sesion['actividades'] != null) {
        final actividades = sesion['actividades'] as List;
        for (final actividad in actividades) {
          if (actividad['evaluaciones'] != null) {
            final evaluaciones = actividad['evaluaciones'] as List;
            for (final evaluacion in evaluaciones) {
              if (evaluacion['vinculaciones_skills'] != null) {
                final skillsCategories = evaluacion['vinculaciones_skills'] as List;
                for (final categoria in skillsCategories) {
                  if (categoria['items'] != null) {
                    final items = categoria['items'] as List;
                    for (final item in items) {
                      final skillId = item['id_softskills_items'].toString();
                      skillsMap[skillId] = {
                        'titulo': item['sk_item_titulo'],
                        'tipo': evaluacion['evaluacion_tipo'],
                        'evaluador': evaluacion['evaluacion_evaluador'],
                      };
                    }
                  }
                }
              }
            }
          }
        }
      }
    }

    final rows = <List<String>>[];
    final skillsList = skillsMap.values.toList()
      ..sort((a, b) => (a['titulo'] ?? '').compareTo(b['titulo'] ?? ''));

    for (final skill in skillsList) {
      rows.add([
        skill['titulo'] ?? '',
        skill['tipo'] ?? '',
        skill['evaluador'] ?? '',
      ]);
    }

    return rows.isEmpty ? [['Sin datos', 'Sin datos', 'Sin datos']] : rows;
  }

  List<List<String>> _getMetodologiaData() {
    if (_currentSda == null || _currentSda!['sesiones'] == null) {
      return [['Sin datos', 'Sin datos', 'Sin datos']];
    }

    final Map<String, Map<String, dynamic>> metodologiasMap = {};
    final sesiones = _currentSda!['sesiones'] as List;

    for (final sesion in sesiones) {
      if (sesion['metodologias'] != null) {
        final metodologias = sesion['metodologias'] as List;
        for (final metodologia in metodologias) {
          final metId = metodologia['id_metodologia'].toString();
          metodologiasMap[metId] = {
            'titulo': metodologia['metodologia_titulo'],
            'descripcion': metodologia['metodologia_descripcion'],
            'sugerencias': metodologia['metodologia_sugerencias_implementacion'],
          };
        }
      }
    }

    final rows = <List<String>>[];

    for (final metodologia in metodologiasMap.values) {
      rows.add([
        metodologia['titulo'] ?? '',
        metodologia['descripcion'] ?? '',
        metodologia['sugerencias'] ?? '',
      ]);
    }

    return rows.isEmpty ? [['Sin datos', 'Sin datos', 'Sin datos']] : rows;
  }

  List<List<String>> _getSecuenciacionDidacticaData() {
    if (_currentSda == null || _currentSda!['sesiones'] == null) {
      return [['Sin datos', 'Sin datos', 'Sin datos', 'Sin datos']];
    }

    final List<Map<String, dynamic>> actividades = [];
    final sesiones = _currentSda!['sesiones'] as List;

    for (final sesion in sesiones) {
      if (sesion['actividades'] != null) {
        final actList = sesion['actividades'] as List;
        for (final actividad in actList) {
          final evaluaciones = actividad['evaluaciones'] as List? ?? [];
          final tiposEvaluacion = evaluaciones.map((e) => e['evaluacion_tipo'] ?? '').where((t) => t.isNotEmpty).toSet();
          final evaluadores = evaluaciones.map((e) => e['evaluacion_evaluador'] ?? '').where((e) => e.isNotEmpty).toSet();

          actividades.add({
            'orden': actividad['actividad_orden'] ?? 0,
            'titulo': actividad['actividad_titulo'] ?? '',
            'tipos': tiposEvaluacion.join('\n'),
            'evaluadores': evaluadores.join('\n'),
          });
        }
      }
    }

    // Ordenar por orden de actividad
    actividades.sort((a, b) => (a['orden'] as int).compareTo(b['orden'] as int));

    final rows = <List<String>>[];
    for (int i = 0; i < actividades.length; i++) {
      final actividad = actividades[i];
      rows.add([
        (i + 1).toString(),
        actividad['titulo'],
        actividad['tipos'].isNotEmpty ? actividad['tipos'] : 'Individual',
        actividad['evaluadores'],
      ]);
    }

    return rows.isEmpty ? [['Sin datos', 'Sin datos', 'Sin datos', 'Sin datos']] : rows;
  }

  Widget _buildHeader(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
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
          // Número y temporalización
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacingM,
                  vertical: AppTheme.spacingS,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusS),
                ),
                child: Text(
                  'SdA ${_currentSda?['sda_numero'] ?? 'N/A'}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacingM,
                  vertical: AppTheme.spacingS,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppTheme.radiusS),
                ),
                child: Text(
                  _currentSda?['sda_temporalizacion'] ?? 'Sin temporalización',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppTheme.accentColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingL),

          // Título
          Text(
            _currentSda?['sda_titulo'] ?? 'Sin título',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),

          // Objetivos
          Text(
            'Objetivos',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            _getObjetivosGenerales(),
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.justify,
          ),
          const SizedBox(height: AppTheme.spacingM),

          // Descripción
          Text(
            'Descripción',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            _currentSda?['sda_descripcion'] ?? 'Sin descripción',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.justify,
          ),
        ],
      ),
    );
  }

  Widget _buildContextualizationSection(ThemeData theme) {
    return _buildSection(
      theme,
      'Contextualización',
      Icons.public,
      [
        _buildThreeColumnRow(theme, [
          _buildInfoCard(theme, 'Justificación', _currentSda?['sda_contexto_justificacion'] ?? 'Sin justificación'),
          _buildInfoCard(theme, 'Contexto vida cotidiana', _currentSda?['sda_contexto_vida_cotidiana'] ?? 'Sin contexto'),
          _buildInfoCard(theme, 'Centro de interés', _currentSda?['sda_centro_interes'] ?? 'Sin centro de interés'),
        ]),
        const SizedBox(height: AppTheme.spacingM),
        _buildTwoColumnRow(theme, [
          _buildInfoCard(theme, 'ODS', _getODSDescription()),
          _buildInfoCard(theme, 'Retos del XXI', _getODSDescription()),
        ]),
        const SizedBox(height: AppTheme.spacingM),
        _buildTwoColumnRow(theme, [
          _buildInfoCard(theme, 'Objetivos Generales', _getObjetivosGenerales()),
          _buildInfoCard(theme, 'Competencias Profesionales, Personales y Sociales', _getCompetenciasProfesionales()),
        ]),
      ],
    );
  }

  Widget _buildChallengeSection(ThemeData theme) {
    return _buildSection(
      theme,
      'Desafío y Producto final',
      Icons.flag,
      [
        _buildTwoColumnRow(theme, [
          _buildInfoCard(theme, 'Reto/Desafío', _currentSda?['sda_reto_desafio'] ?? 'Sin reto definido'),
          _buildInfoCard(theme, 'Producto final', _currentSda?['sda_producto_final'] ?? 'Sin producto final'),
        ]),
      ],
    );
  }

  Widget _buildCurricularElementsSection(ThemeData theme) {
    return _buildSection(
      theme,
      'Elementos curriculares',
      Icons.library_books,
      [
        _buildTable(
          theme,
          ['RA', 'CE', 'Contenidos'],
          _getElementosCurriculares(),
        ),
      ],
    );
  }

  Widget _buildEvaluationSection(ThemeData theme) {
    return _buildSection(
      theme,
      'Evaluación',
      Icons.assessment,
      [
        _buildTableWithRowspan(
          theme,
          ['RA', 'CE', 'Método', 'Evaluador'],
          _getEvaluacionDataGrouped(),
        ),
      ],
    );
  }

  Widget _buildSoftSkillsSection(ThemeData theme) {
    return _buildSection(
      theme,
      'Soft Skills',
      Icons.psychology,
      [
        _buildTable(
          theme,
          ['Título', 'Método', 'Agente'],
          _getSoftSkillsData(),
        ),
      ],
    );
  }

  Widget _buildMethodologySection(ThemeData theme) {
    return _buildSection(
      theme,
      'Metodología',
      Icons.school,
      [
        _buildTable(
          theme,
          ['Metodologías activas', 'Descripción', 'Sugerencias'],
          _getMetodologiaData(),
        ),
      ],
    );
  }

  Widget _buildDidacticSequenceSection(ThemeData theme) {
    return _buildSection(
      theme,
      'Secuenciación didáctica',
      Icons.timeline,
      [
        _buildTable(
          theme,
          ['#', 'Actividades', 'Agrupamiento', 'Agente'],
          _getSecuenciacionDidacticaData(),
        ),
      ],
    );
  }

  Widget _buildSessionStructureSection(ThemeData theme) {
    if (_currentSda == null || _currentSda!['sesiones'] == null) {
      return _buildSection(
        theme,
        'Estructura de sesiones',
        Icons.schedule,
        [
          Text(
            'No hay sesiones disponibles',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      );
    }

    final sesiones = _currentSda!['sesiones'] as List;
    final List<Widget> children = [];

    for (final sesion in sesiones) {
      // Header de sesión
      children.add(
        Container(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppTheme.radiusS),
          ),
          child: Row(
            children: [
              Text(
                'Sesión ${sesion['sesion_numero_sesion'] ?? 'N/A'}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: Text(
                  sesion['sesion_titulo'] ?? 'Sin título',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      children.add(const SizedBox(height: AppTheme.spacingM));

      // Tabla de objetivos y descripción
      children.add(
        _buildTable(
          theme,
          ['Objetivos de la sesión', 'Descripción de la sesión'],
          [
            [
              sesion['sesion_objetivos'] ?? 'Sin objetivos',
              sesion['sesion_descripcion'] ?? 'Sin descripción',
            ],
          ],
        ),
      );
      children.add(const SizedBox(height: AppTheme.spacingM));

      // Tabla de elementos curriculares de la sesión
      children.add(
        _buildTableWithRowspan(
          theme,
          ['RA', 'CE', 'Método de evaluación', 'Agente'],
          _getSesionEvaluacionDataGrouped(sesion),
        ),
      );

      // Agregar espacio entre sesiones si no es la última
      if (sesiones.indexOf(sesion) < sesiones.length - 1) {
        children.add(const SizedBox(height: AppTheme.spacingXL));
      }
    }

    return _buildSection(
      theme,
      'Estructura de sesiones',
      Icons.schedule,
      children,
    );
  }

  List<List<String>> _getSesionEvaluacionData(Map<String, dynamic> sesion) {
    final Map<String, Map<String, dynamic>> rasMap = {};
    final Map<String, List<Map<String, dynamic>>> cesMap = {};

    if (sesion['actividades'] != null) {
      final actividades = sesion['actividades'] as List;
      for (final actividad in actividades) {
        if (actividad['evaluaciones'] != null) {
          final evaluaciones = actividad['evaluaciones'] as List;
          for (final evaluacion in evaluaciones) {
            if (evaluacion['vinculaciones_ce'] != null &&
                evaluacion['vinculaciones_ce']['resultados_aprendizaje'] != null) {
              final ras = evaluacion['vinculaciones_ce']['resultados_aprendizaje'] as List;
              for (final ra in ras) {
                final raId = ra['id_ra'].toString();
                rasMap[raId] = {
                  'descripcion': ra['ra_descripcion'],
                  'orden': ra['ra_orden']
                };

                if (ra['criterios'] != null) {
                  cesMap[raId] ??= [];
                  final criterios = ra['criterios'] as List;
                  for (final ce in criterios) {
                    cesMap[raId]!.add({
                      'descripcion': ce['ce_descripcion'],
                      'orden': ce['ce_orden'],
                      'tipo': evaluacion['evaluacion_tipo'],
                      'evaluador': evaluacion['evaluacion_evaluador'],
                    });
                  }
                }
              }
            }
          }
        }
      }
    }

    final rows = <List<String>>[];
    final rasList = rasMap.entries.toList()
      ..sort((a, b) => (a.value['orden'] ?? 0).compareTo(b.value['orden'] ?? 0));

    for (final raEntry in rasList) {
      final raId = raEntry.key;
      final raData = raEntry.value;
      final ces = cesMap[raId] ?? [];

      if (ces.isEmpty) {
        // Si no hay CEs, mostrar solo el RA
        rows.add([
          raData['descripcion'] ?? '',
          'Sin criterios',
          'Sin método',
          'Sin evaluador',
        ]);
      } else {
        // Mostrar el RA en la primera fila, después solo los CEs
        for (int i = 0; i < ces.length; i++) {
          final ce = ces[i];
          rows.add([
            i == 0 ? raData['descripcion'] ?? '' : '', // Solo mostrar RA en la primera fila
            ce['descripcion'] ?? '',
            ce['tipo'] ?? '',
            ce['evaluador'] ?? '',
          ]);
        }
      }
    }

    return rows.isEmpty ? [['Sin datos', 'Sin datos', 'Sin datos', 'Sin datos']] : rows;
  }

  List<Map<String, dynamic>> _getSesionEvaluacionDataGrouped(Map<String, dynamic> sesion) {
    final Map<String, Map<String, dynamic>> rasMap = {};
    final Map<String, List<Map<String, dynamic>>> cesMap = {};

    if (sesion['actividades'] != null) {
      final actividades = sesion['actividades'] as List;
      for (final actividad in actividades) {
        if (actividad['evaluaciones'] != null) {
          final evaluaciones = actividad['evaluaciones'] as List;
          for (final evaluacion in evaluaciones) {
            if (evaluacion['vinculaciones_ce'] != null &&
                evaluacion['vinculaciones_ce']['resultados_aprendizaje'] != null) {
              final ras = evaluacion['vinculaciones_ce']['resultados_aprendizaje'] as List;
              for (final ra in ras) {
                final raId = ra['id_ra'].toString();
                rasMap[raId] = {
                  'descripcion': ra['ra_descripcion'],
                  'orden': ra['ra_orden']
                };

                if (ra['criterios'] != null) {
                  cesMap[raId] ??= [];
                  final criterios = ra['criterios'] as List;
                  for (final ce in criterios) {
                    cesMap[raId]!.add({
                      'descripcion': ce['ce_descripcion'],
                      'orden': ce['ce_orden'],
                      'tipo': evaluacion['evaluacion_tipo'],
                      'evaluador': evaluacion['evaluacion_evaluador'],
                    });
                  }
                }
              }
            }
          }
        }
      }
    }

    final groupedData = <Map<String, dynamic>>[];
    final rasList = rasMap.entries.toList()
      ..sort((a, b) => (a.value['orden'] ?? 0).compareTo(b.value['orden'] ?? 0));

    for (final raEntry in rasList) {
      final raId = raEntry.key;
      final raData = raEntry.value;
      final ces = cesMap[raId] ?? [];

      if (ces.isEmpty) {
        groupedData.add({
          'ra': raData['descripcion'] ?? '',
          'rows': [['', 'Sin criterios', 'Sin método', 'Sin evaluador']]
        });
      } else {
        // Agrupar CE repetidos
        final Map<String, List<Map<String, dynamic>>> groupedCEs = {};
        for (final ce in ces) {
          final ceDesc = ce['descripcion'] ?? '';
          groupedCEs[ceDesc] ??= [];
          groupedCEs[ceDesc]!.add(ce);
        }

        final rows = <List<String>>[];
        for (final entry in groupedCEs.entries) {
          final ceDesc = entry.key;
          final ceList = entry.value;

          // Agrupar métodos y evaluadores
          final metodos = ceList.map((ce) => ce['tipo'] ?? '').toSet().toList();
          final evaluadores = ceList.map((ce) => ce['evaluador'] ?? '').toSet().toList();

          rows.add([
            '', // El RA se muestra por separado
            ceDesc, // Descripción completa del CE
            metodos.join('\n'), // Múltiples métodos en líneas separadas
            evaluadores.join('\n'), // Múltiples evaluadores en líneas separadas
          ]);
        }
        groupedData.add({
          'ra': raData['descripcion'] ?? '',
          'rows': rows
        });
      }
    }

    return groupedData.isEmpty ? [{'ra': 'Sin datos', 'rows': [['', 'Sin datos', 'Sin datos', 'Sin datos']]}] : groupedData;
  }

  Widget _buildSection(ThemeData theme, String title, IconData icon, List<Widget> children) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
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
          // Header
          Container(
            width: double.infinity,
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
                Icon(icon, color: AppTheme.primaryColor),
                const SizedBox(width: AppTheme.spacingS),
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(ThemeData theme, String title, String content) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        decoration: BoxDecoration(
          color: theme.brightness == Brightness.dark
              ? Colors.grey[800]
              : Colors.grey[50],
          borderRadius: BorderRadius.circular(AppTheme.radiusS),
          border: Border.all(
            color: theme.dividerColor,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: AppTheme.spacingS),
            Text(
              content,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.justify,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThreeColumnRow(ThemeData theme, List<Widget> children) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          children[0],
          const SizedBox(width: AppTheme.spacingS),
          children[1],
          const SizedBox(width: AppTheme.spacingS),
          children[2],
        ],
      ),
    );
  }

  Widget _buildTwoColumnRow(ThemeData theme, List<Widget> children) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          children[0],
          const SizedBox(width: AppTheme.spacingS),
          children[1],
        ],
      ),
    );
  }

  Widget _buildTableWithRowspan(ThemeData theme, List<String> headers, List<Map<String, dynamic>> groupedData) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
      ),
      child: Column(
        children: [
          // Header
          Container(
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppTheme.radiusS),
                topRight: Radius.circular(AppTheme.radiusS),
              ),
            ),
            child: Row(
              children: headers.map((header) => Expanded(
                child: Container(
                  padding: const EdgeInsets.all(AppTheme.spacingS),
                  child: Text(
                    header,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              )).toList(),
            ),
          ),
          // Grouped rows with rowspan effect
          ...groupedData.map((group) {
            final raText = group['ra'] as String;
            final subRows = group['rows'] as List<List<String>>;

            return Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: theme.dividerColor),
                ),
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // RA column with full height and continuous right border
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(AppTheme.spacingS),
                        decoration: BoxDecoration(
                          border: Border(
                            right: BorderSide(color: theme.dividerColor),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            raText,
                            style: theme.textTheme.bodySmall,
                            textAlign: TextAlign.left,
                          ),
                        ),
                      ),
                    ),
                    // Right side with all CE rows
                    Expanded(
                      flex: headers.length - 1,
                      child: Column(
                        children: subRows.asMap().entries.map((rowEntry) {
                          final rowIndex = rowEntry.key;
                          final row = rowEntry.value;

                          return Container(
                            decoration: BoxDecoration(
                              border: Border(
                                top: rowIndex > 0 ? BorderSide(color: theme.dividerColor) : BorderSide.none,
                              ),
                            ),
                            child: Row(
                              children: row.skip(1).toList().asMap().entries.map((cellEntry) {
                                final cellIndex = cellEntry.key;
                                final cell = cellEntry.value;

                                return Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(AppTheme.spacingS),
                                    decoration: BoxDecoration(
                                      border: cellIndex < row.length - 2
                                        ? Border(right: BorderSide(color: theme.dividerColor))
                                        : null,
                                    ),
                                    child: Text(
                                      cell,
                                      style: theme.textTheme.bodySmall,
                                      textAlign: cellIndex == 0 ? TextAlign.justify : TextAlign.center,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildTable(ThemeData theme, List<String> headers, List<List<String>> rows) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
      ),
      child: Column(
        children: [
          // Header
          Container(
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppTheme.radiusS),
                topRight: Radius.circular(AppTheme.radiusS),
              ),
            ),
            child: Row(
              children: headers.map((header) => Expanded(
                child: Container(
                  padding: const EdgeInsets.all(AppTheme.spacingS),
                  child: Text(
                    header,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              )).toList(),
            ),
          ),
          // Rows
          ...rows.map((row) => Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: theme.dividerColor),
              ),
            ),
            child: Row(
              children: row.asMap().entries.map((entry) {
                final index = entry.key;
                final cell = entry.value;

                return Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(AppTheme.spacingS),
                    child: Text(
                      cell,
                      style: theme.textTheme.bodySmall,
                      // Para la tabla de elementos curriculares (3 columnas):
                      // - Columna 0 (RA): izquierda
                      // - Columna 1 (CE): izquierda
                      // - Columna 2 (Contenidos): justificado
                      // Para la tabla de objetivos y descripción (2 columnas): justificado
                      // Para la tabla de secuenciación didáctica (4 columnas):
                      // - Columna 0 (#): centrado
                      // - Columna 1 (Actividades): justificado
                      // - Columna 2 (Agrupamiento): centrado
                      // - Columna 3 (Evaluación): centrado
                      textAlign: headers.length == 3
                        ? (index == 2 ? TextAlign.justify : TextAlign.left)
                        : headers.contains('Objetivos de la sesión')
                          ? TextAlign.justify
                          : headers.contains('Actividades') && headers.length == 4
                            ? (index == 1 ? TextAlign.justify : TextAlign.center)
                            : TextAlign.center,
                    ),
                  ),
                );
              }).toList(),
            ),
          )),
        ],
      ),
    );
  }

  void _toggleFullscreen(BuildContext context) {
    if (widget.isFullscreen) {
      Navigator.pop(context);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => Scaffold(
            appBar: AppBar(
              title: Text('SdA ${_currentSda?['sda_numero'] ?? 'N/A'} - ${_currentSda?['sda_titulo'] ?? 'Sin título'}'),
              backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
            ),
            body: SdAInfoPage(
              sdaData: widget.sdaData,
              moduleData: widget.moduleData,
              cycleData: widget.cycleData,
              isFullscreen: true,
            ),
          ),
        ),
      );
    }
  }

  void _openPreview(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SdAPreviewPage(
          sdaData: widget.sdaData,
          moduleData: widget.moduleData,
          cycleData: widget.cycleData,
        ),
      ),
    );
  }
}