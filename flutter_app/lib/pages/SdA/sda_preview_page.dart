import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/services/api/api_service.dart';
import 'package:thinkeducation/services/api/api_models.dart';
import 'package:thinkeducation/services/api/endpoints.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';

class SdAPreviewPage extends StatefulWidget {
  final Map<String, dynamic>? sdaData;
  final Map<String, dynamic> moduleData;
  final Map<String, dynamic> cycleData;

  const SdAPreviewPage({super.key, this.sdaData, required this.moduleData, required this.cycleData});

  @override
  State<SdAPreviewPage> createState() => _SdAPreviewPageState();
}

class _SdAPreviewPageState extends State<SdAPreviewPage> {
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
      debugPrint('[SdAPreviewPage] Cargando SdA...');
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // 1) Sacar el id_sda de forma segura
      final dynamic rawSdaId = widget.sdaData?['id_sda'];
      if (rawSdaId == null) {
        throw Exception('No se ha proporcionado id_sda en widget.sdaData');
      }

      final String idSda = rawSdaId.toString();
      debugPrint('[SdAPreviewPage] id_sda = $idSda');

      // 2) Construir endpoint SOLO con id_sda
      final endpoint = ApiEndpoints.replacePathParams(ApiEndpoints.sdaDetailCompleted, {'id_sda': idSda});
      debugPrint('[SdAPreviewPage] endpoint = $endpoint');

      final request = ApiRequest(endpoint: endpoint);

      // 3) Llamar API
      final response = await _apiService.get<Map<String, dynamic>>(request);

      debugPrint('[SdAPreviewPage] isSuccess=${response.isSuccess}');
      debugPrint('[SdAPreviewPage] raw data: ${response.data}');

      if (!response.isSuccess || response.data == null) {
        throw Exception(response.message ?? 'Error al cargar los datos de la SdA');
      }

      // 4) Adaptar la forma del JSON:
      //  - Puede venir como { status, data: {...} }
      //  - O directamente como { id_modulo, modulo_titulo, situacion_aprendizaje: {...} }
      final Map<String, dynamic> raw = response.data!;

      Map<String, dynamic> normalized;

      if (raw.containsKey('situacion_aprendizaje') || raw.containsKey('id_modulo')) {
        // Ya estamos dentro del "data" que tú pegaste en el mensaje
        normalized = raw;
        debugPrint('[SdAPreviewPage] Usando raw como data normalizada');
      } else if (raw.containsKey('data') && raw['data'] is Map<String, dynamic>) {
        // Caso: la ApiService NO desenvuelve y data está anidado
        normalized = raw['data'] as Map<String, dynamic>;
        debugPrint('[SdAPreviewPage] Usando raw["data"] como data normalizada');
      } else {
        // Forma inesperada
        throw Exception('Formato de respuesta no esperado en SdAPreviewPage');
      }

      setState(() {
        _sdaDetailData = normalized;
        _isLoading = false;
      });

      debugPrint('[SdAPreviewPage] _sdaDetailData = $_sdaDetailData');
      debugPrint('[SdAPreviewPage] _currentSda = $_currentSda');
    } catch (e) {
      debugPrint('[SdAPreviewPage] Error: $e');
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    print("--------------------------");
    print(widget.moduleData);
    print("--------------------------");
    print(widget.cycleData);
    print("--------------------------");
    print(widget.sdaData);
    print("--------------------------");
    return Scaffold(
      appBar: AppBar(
        title: Text('Vista Previa - SdA ${_currentSda?['sda_numero'] ?? 'N/A'}'),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        actions: [
          IconButton(onPressed: _printDocument, icon: const Icon(Icons.print), tooltip: 'Imprimir'),
          IconButton(onPressed: _generateAndSharePDF, icon: const Icon(Icons.picture_as_pdf), tooltip: 'Generar PDF'),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _buildErrorView()
          : _sdaDetailData == null
          ? const Center(child: Text('No se encontraron datos de la SdA'))
          : _buildPreviewContent(),
    );
  }

  Widget _buildErrorView() {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
          const SizedBox(height: AppTheme.spacingM),
          Text('Error al cargar la SdA', style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.error)),
          const SizedBox(height: AppTheme.spacingS),
          Text(_error!, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
          const SizedBox(height: AppTheme.spacingM),
          ElevatedButton(onPressed: _loadSdADetail, child: const Text('Reintentar')),
        ],
      ),
    );
  }

  Widget _buildPreviewContent() {
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: AppTheme.spacingL),
            _buildContextualizationSection(),
            const SizedBox(height: AppTheme.spacingL),
            _buildChallengeSection(),
            const SizedBox(height: AppTheme.spacingL),
            _buildCurricularElementsSection(),
            const SizedBox(height: AppTheme.spacingL),
            _buildEvaluationSection(),
            const SizedBox(height: AppTheme.spacingL),
            _buildSoftSkillsSection(),
            const SizedBox(height: AppTheme.spacingL),
            _buildMethodologySection(),
            const SizedBox(height: AppTheme.spacingL),
            _buildDidacticSequenceSection(),
            const SizedBox(height: AppTheme.spacingL),
            _buildSessionStructureSection(),
          ],
        ),
      ),
    );
  }

  //Map<String, dynamic>? get _currentSda {
  //  if (_sdaDetailData == null || _sdaDetailData!['situaciones_aprendizaje'] == null) {
  //    return null;
  //  }
  //
  //  final sdas = _sdaDetailData!['situaciones_aprendizaje'] as List;
  //  if (sdas.isEmpty) return null;
  //
  //  if (widget.sdaData != null) {
  //    final targetId = widget.sdaData!['id_sda'];
  //    return sdas.firstWhere((sda) => sda['id_sda'] == targetId, orElse: () => sdas.first);
  //  }
  //
  //  return sdas.first;
  //}

  Map<String, dynamic>? get _currentSda {
    if (_sdaDetailData == null) return null;

    // NUEVO JSON: detalle de UNA sola SdA
    if (_sdaDetailData!['situacion_aprendizaje'] != null) {
      final sda = _sdaDetailData!['situacion_aprendizaje'];
      if (sda is Map<String, dynamic>) {
        return sda;
      }
    }

    // FORMATO ANTIGUO: lista "situaciones_aprendizaje"
    if (_sdaDetailData!['situaciones_aprendizaje'] != null) {
      final sdas = _sdaDetailData!['situaciones_aprendizaje'] as List;
      if (sdas.isEmpty) return null;

      if (widget.sdaData != null) {
        final targetId = widget.sdaData!['id_sda'];
        return sdas.firstWhere((sda) => sda['id_sda'] == targetId, orElse: () => sdas.first);
      }
      return sdas.first;
    }

    return null;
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
      return [
        ['Sin datos', 'Sin datos', 'Sin datos'],
      ];
    }

    final Map<String, Map<String, dynamic>> rasMap = {};
    final Map<String, Set<String>> cesMap = {};
    final Map<String, Set<String>> contenidosMap = {};

    final sesiones = _currentSda!['sesiones'] as List;

    for (final sesion in sesiones) {
      if (sesion['actividades'] != null) {
        final actividades = sesion['actividades'] as List;
        for (final actividad in actividades) {
          if (actividad['evaluaciones'] != null) {
            final evaluaciones = actividad['evaluaciones'] as List;
            for (final evaluacion in evaluaciones) {
              if (evaluacion['vinculaciones_ce'] != null && evaluacion['vinculaciones_ce']['resultados_aprendizaje'] != null) {
                final ras = evaluacion['vinculaciones_ce']['resultados_aprendizaje'] as List;
                for (final ra in ras) {
                  final raId = ra['id_ra'].toString();
                  rasMap[raId] = {'descripcion': ra['ra_descripcion'], 'orden': ra['ra_orden']};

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
    final rasList = rasMap.entries.toList()..sort((a, b) => (a.value['orden'] ?? 0).compareTo(b.value['orden'] ?? 0));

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

      rows.add([raData['descripcion'] ?? '', cesList.isEmpty ? 'Sin criterios' : cesList.join('\n'), contenidosText]);
    }

    return rows.isEmpty
        ? [
            ['Sin datos', 'Sin datos', 'Sin datos'],
          ]
        : rows;
  }

  List<Map<String, dynamic>> _getEvaluacionDataGrouped() {
  if (_currentSda == null || _currentSda!['sesiones'] == null) {
    return [
      {
        'ra': 'Sin datos',
        'rows': [
          ['', 'Sin datos', 'Sin datos', 'Sin datos'],
        ],
      },
    ];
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
            if (evaluacion['vinculaciones_ce'] != null && evaluacion['vinculaciones_ce']['resultados_aprendizaje'] != null) {
              final ras = evaluacion['vinculaciones_ce']['resultados_aprendizaje'] as List;
              for (final ra in ras) {
                final raId = ra['id_ra'].toString();
                rasMap[raId] = {'descripcion': ra['ra_descripcion'], 'orden': ra['ra_orden']};

                if (ra['criterios'] != null) {
                  cesMap[raId] ??= [];
                  final criterios = ra['criterios'] as List;
                  for (final ce in criterios) {
                    cesMap[raId]!.add({'descripcion': ce['ce_descripcion'], 'orden': ce['ce_orden'], 'tipo': evaluacion['evaluacion_tipo'], 'evaluador': evaluacion['evaluacion_evaluador']});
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
  final rasList = rasMap.entries.toList()..sort((a, b) => (a.value['orden'] ?? 0).compareTo(b.value['orden'] ?? 0));

  for (final raEntry in rasList) {
    final raId = raEntry.key;
    final raData = raEntry.value;
    final ces = cesMap[raId] ?? [];

    String raTextoCompleto = raData['descripcion'] ?? '';
    
    if (raTextoCompleto.isNotEmpty) {
      final puntoIndex = raTextoCompleto.indexOf('.');
      if (puntoIndex > 0 && puntoIndex <= 2) {
        final raNumero = raTextoCompleto.substring(0, puntoIndex).trim();
        final restoTexto = raTextoCompleto.substring(puntoIndex + 1).trim(); // 👈 +1 para saltar el punto
        // Formato: RA{num}. {resto del texto sin el número original}
        raTextoCompleto = 'RA$raNumero. $restoTexto';
      } else {
        // Fallback: añadir "RA" al principio
        raTextoCompleto = 'RA $raTextoCompleto';
      }
    }

    if (ces.isEmpty) {
      groupedData.add({
        'ra': raTextoCompleto,
        'rows': [
          ['', 'Sin criterios', 'Sin método', 'Sin evaluador'],
        ],
      });
    } else {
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

        final metodos = ceList.map((ce) => ce['tipo'] ?? '').toSet().toList();
        final evaluadores = ceList.map((ce) => ce['evaluador'] ?? '').toSet().toList();

        rows.add(['', ceDesc, metodos.join('\n'), evaluadores.join('\n')]);
      }
      groupedData.add({'ra': raTextoCompleto, 'rows': rows});
    }
  }

  return groupedData.isEmpty
      ? [
          {
            'ra': 'Sin datos',
            'rows': [
              ['', 'Sin datos', 'Sin datos', 'Sin datos'],
            ],
          },
        ]
      : groupedData;
}



  List<List<String>> _getSoftSkillsData() {
    if (_currentSda == null || _currentSda!['sesiones'] == null) {
      return [
        ['Sin datos', 'Sin datos', 'Sin datos'],
      ];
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
                      skillsMap[skillId] = {'titulo': item['sk_item_titulo'], 'tipo': evaluacion['evaluacion_tipo'], 'evaluador': evaluacion['evaluacion_evaluador']};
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
    final skillsList = skillsMap.values.toList()..sort((a, b) => (a['titulo'] ?? '').compareTo(b['titulo'] ?? ''));

    for (final skill in skillsList) {
      rows.add([skill['titulo'] ?? '', skill['tipo'] ?? '', skill['evaluador'] ?? '']);
    }

    return rows.isEmpty
        ? [
            ['Sin datos', 'Sin datos', 'Sin datos'],
          ]
        : rows;
  }

  List<List<String>> _getMetodologiaData() {
    if (_currentSda == null || _currentSda!['sesiones'] == null) {
      return [
        ['Sin datos', 'Sin datos', 'Sin datos'],
      ];
    }

    final Map<String, Map<String, dynamic>> metodologiasMap = {};
    final sesiones = _currentSda!['sesiones'] as List;

    for (final sesion in sesiones) {
      if (sesion['metodologias'] != null) {
        final metodologias = sesion['metodologias'] as List;
        for (final metodologia in metodologias) {
          final metId = metodologia['id_metodologia'].toString();
          metodologiasMap[metId] = {'titulo': metodologia['metodologia_titulo'], 'descripcion': metodologia['metodologia_descripcion'], 'sugerencias': metodologia['metodologia_sugerencias_implementacion']};
        }
      }
    }

    final rows = <List<String>>[];

    for (final metodologia in metodologiasMap.values) {
      rows.add([metodologia['titulo'] ?? '', metodologia['descripcion'] ?? '', metodologia['sugerencias'] ?? '']);
    }

    return rows.isEmpty
        ? [
            ['Sin datos', 'Sin datos', 'Sin datos'],
          ]
        : rows;
  }

  List<List<String>> _getSecuenciacionDidacticaData() {
    if (_currentSda == null || _currentSda!['sesiones'] == null) {
      return [
        ['Sin datos', 'Sin datos', 'Sin datos', 'Sin datos'],
      ];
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

          actividades.add({'orden': actividad['actividad_orden'] ?? 0, 'titulo': actividad['actividad_titulo'] ?? '', 'tipos': tiposEvaluacion.join('\n'), 'evaluadores': evaluadores.join('\n')});
        }
      }
    }

    actividades.sort((a, b) => (a['orden'] as int).compareTo(b['orden'] as int));

    final rows = <List<String>>[];
    for (int i = 0; i < actividades.length; i++) {
      final actividad = actividades[i];
      rows.add([(i + 1).toString(), actividad['titulo'], actividad['tipos'].isNotEmpty ? actividad['tipos'] : 'Individual', actividad['evaluadores']]);
    }

    return rows.isEmpty
        ? [
            ['Sin datos', 'Sin datos', 'Sin datos', 'Sin datos'],
          ]
        : rows;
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
            if (evaluacion['vinculaciones_ce'] != null && evaluacion['vinculaciones_ce']['resultados_aprendizaje'] != null) {
              final ras = evaluacion['vinculaciones_ce']['resultados_aprendizaje'] as List;
              for (final ra in ras) {
                final raId = ra['id_ra'].toString();
                rasMap[raId] = {'descripcion': ra['ra_descripcion'], 'orden': ra['ra_orden']};

                if (ra['criterios'] != null) {
                  cesMap[raId] ??= [];
                  final criterios = ra['criterios'] as List;
                  for (final ce in criterios) {
                    cesMap[raId]!.add({'descripcion': ce['ce_descripcion'], 'orden': ce['ce_orden'], 'tipo': evaluacion['evaluacion_tipo'], 'evaluador': evaluacion['evaluacion_evaluador']});
                  }
                }
              }
            }
          }
        }
      }
    }

    final groupedData = <Map<String, dynamic>>[];
    final rasList = rasMap.entries.toList()..sort((a, b) => (a.value['orden'] ?? 0).compareTo(b.value['orden'] ?? 0));

    for (final raEntry in rasList) {
      final raId = raEntry.key;
      final raData = raEntry.value;
      final ces = cesMap[raId] ?? [];

      if (ces.isEmpty) {
        groupedData.add({
          'ra': raData['descripcion'] ?? '',
          'rows': [
            ['', 'Sin criterios', 'Sin método', 'Sin evaluador'],
          ],
        });
      } else {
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

          final metodos = ceList.map((ce) => ce['tipo'] ?? '').toSet().toList();
          final evaluadores = ceList.map((ce) => ce['evaluador'] ?? '').toSet().toList();

          rows.add(['', ceDesc, metodos.join('\n'), evaluadores.join('\n')]);
        }
        groupedData.add({'ra': raData['descripcion'] ?? '', 'rows': rows});
      }
    }

    return groupedData.isEmpty
        ? [
            {
              'ra': 'Sin datos',
              'rows': [
                ['', 'Sin datos', 'Sin datos', 'Sin datos'],
              ],
            },
          ]
        : groupedData;
  }

  /// Devuelve, para una sesión concreta, las actividades en formato tabla:
  /// [ #, Título actividad, Descripción, Título evaluación, Ítems que evalúa (CE / Soft Skills), Tipo evaluación, Agente ]
 List<List<String>> _getSesionActividadesData(Map<String, dynamic> sesion) {
  if (sesion['actividades'] == null) {
    return [
      ['-', 'Sin actividades', 'Sin descripción', 'Sin evaluación', 'Sin ítems', 'Sin tipo', 'Sin agente'],
    ];
  }

  final actividades = sesion['actividades'] as List;
  if (actividades.isEmpty) {
    return [
      ['-', 'Sin actividades', 'Sin descripción', 'Sin evaluación', 'Sin ítems', 'Sin tipo', 'Sin agente'],
    ];
  }

  final List<List<String>> rows = [];

  for (var i = 0; i < actividades.length; i++) {
    final actividad = actividades[i] as Map<String, dynamic>;

    final String numeroActividad = (actividad['actividad_orden'] ?? (i + 1)).toString();
    final String tituloActividad = (actividad['actividad_titulo'] ?? 'Sin título').toString().trim();
    final String descripcionActividad = (actividad['actividad_descripcion'] ?? 'Sin descripción').toString().trim();

    final evaluaciones = actividad['evaluaciones'] as List? ?? [];

    final Set<String> titulosEvaluacion = {};
    final Set<String> itemsEvaluados = {};
    final Set<String> tiposEvaluacion = {};
    final Set<String> agentes = {};

    for (final ev in evaluaciones) {
      final evaluacion = ev as Map<String, dynamic>;

      final String tituloEv = (evaluacion['evaluacion_titulo'] ?? evaluacion['evaluacion_descripcion'] ?? '').toString().trim();
      if (tituloEv.isNotEmpty) {
        titulosEvaluacion.add(tituloEv);
      }

      // Tipo de evaluación
      final String tipoRaw = (evaluacion['evaluacion_tipo'] ?? '').toString().trim();
      if (tipoRaw.isNotEmpty) {
        String tipoLegible;
        switch (tipoRaw) {
          case 'lista_control':
            tipoLegible = 'Lista de control';
            break;
          case 'lista_valoracion':
            tipoLegible = 'Lista de valoración';
            break;
          default:
            tipoLegible = tipoRaw;
        }
        tiposEvaluacion.add(tipoLegible);
      }

      // Agente evaluador
      final String evaluador = (evaluacion['evaluacion_evaluador'] ?? '').toString().trim();
      if (evaluador.isNotEmpty) {
        agentes.add(evaluador);
      }

      
      if (evaluacion['vinculaciones_ce'] != null && 
          evaluacion['vinculaciones_ce']['resultados_aprendizaje'] != null) {
        final ras = evaluacion['vinculaciones_ce']['resultados_aprendizaje'] as List;
        for (final ra in ras) {
          final raMap = ra as Map<String, dynamic>;
          final raDesc = (raMap['ra_descripcion'] ?? '').toString().trim();
          
          // Extraer número del RA (primeros caracteres hasta el punto)
          String raNumero = '';
          if (raDesc.isNotEmpty) {
            final puntoIndex = raDesc.indexOf('.');
            if (puntoIndex > 0 && puntoIndex <= 2) {
              raNumero = raDesc.substring(0, puntoIndex).trim();
            } else if (raDesc.length >= 2) {
              // Si no hay punto, tomar los primeros 2 caracteres
              raNumero = raDesc.substring(0, 2).trim();
            }
          }
          
          final criterios = raMap['criterios'] as List? ?? [];
          for (final ce in criterios) {
            final ceMap = ce as Map<String, dynamic>;
            final ceDesc = (ceMap['ce_descripcion'] ?? '').toString().trim();
            
            if (ceDesc.isNotEmpty && raNumero.isNotEmpty) {
              // Formato: RA{num}.{descripción completa del CE}
              itemsEvaluados.add('RA$raNumero.$ceDesc');
            } else {
              // Fallback si no se puede parsear el RA
              itemsEvaluados.add('CE: $ceDesc');
            }
          }
        }
      }

      // Soft Skills que evalúa (sin cambios)
      if (evaluacion['vinculaciones_skills'] != null) {
        final skillsCategories = evaluacion['vinculaciones_skills'] as List;
        for (final categoria in skillsCategories) {
          final catMap = categoria as Map<String, dynamic>;
          final items = catMap['items'] as List? ?? [];
          for (final item in items) {
            final itemMap = item as Map<String, dynamic>;
            final tituloItem = (itemMap['sk_item_titulo'] ?? '').toString().trim();
            if (tituloItem.isNotEmpty) {
              itemsEvaluados.add('Soft Skill: $tituloItem');
            }
          }
        }
      }
    }

    rows.add([
      numeroActividad,
      tituloActividad,
      descripcionActividad,
      titulosEvaluacion.isEmpty ? 'Sin evaluación' : titulosEvaluacion.join('\n'),
      itemsEvaluados.isEmpty ? 'Sin ítems vinculados' : itemsEvaluados.join('\n'),
      tiposEvaluacion.isEmpty ? 'Sin tipo definido' : tiposEvaluacion.join('\n'),
      agentes.isEmpty ? 'Sin agente definido' : agentes.join('\n'),
    ]);
  }

  return rows;
}



  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM, vertical: AppTheme.spacingS),
                decoration: BoxDecoration(color: AppTheme.primaryColor, borderRadius: BorderRadius.circular(AppTheme.radiusS)),
                child: Text(
                  'SdA ${_currentSda?['sda_numero'] ?? 'N/A'}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM, vertical: AppTheme.spacingS),
                decoration: BoxDecoration(color: AppTheme.accentColor.withOpacity(0.2), borderRadius: BorderRadius.circular(AppTheme.radiusS)),
                child: Text(
                  _currentSda?['sda_temporalizacion'] ?? 'Sin temporalización',
                  style: TextStyle(color: AppTheme.accentColor, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingL),
          Text(
            _currentSda?['sda_titulo'] ?? 'Sin título',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: AppTheme.spacingM),
          const Text('Objetivos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: AppTheme.spacingS),
          Text(_currentSda?['sda_objetivos'] ?? 'Sin objetivos', style: const TextStyle(fontSize: 14), textAlign: TextAlign.justify),
          //Text(_getObjetivosGenerales(), style: const TextStyle(fontSize: 14), textAlign: TextAlign.justify),
          const SizedBox(height: AppTheme.spacingM),
          const Text('Descripción', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: AppTheme.spacingS),
          Text(_currentSda?['sda_descripcion'] ?? 'Sin descripción', style: const TextStyle(fontSize: 14), textAlign: TextAlign.justify),
        ],
      ),
    );
  }

  Widget _buildContextualizationSection() {
    return _buildSection('Contextualización', [
      _buildThreeColumnRow([
        _buildInfoCard('Justificación', _currentSda?['sda_contexto_justificacion'] ?? 'Sin justificación'),
        _buildInfoCard('Contexto vida cotidiana', _currentSda?['sda_contexto_vida_cotidiana'] ?? 'Sin contexto'),
        _buildInfoCard('Centro de interés', _currentSda?['sda_centro_interes'] ?? 'Sin centro de interés'),
      ]),
      const SizedBox(height: AppTheme.spacingM),
      _buildTwoColumnRow([_buildInfoCard('ODS', _getODSDescription()), _buildInfoCard('Retos del XXI', _getODSDescription())]),
      const SizedBox(height: AppTheme.spacingM),
      _buildTwoColumnRow([_buildInfoCard('Objetivos Generales', _getObjetivosGenerales()), _buildInfoCard('Competencias Profesionales, Personales y Sociales', _getCompetenciasProfesionales())]),
    ]);
  }

  Widget _buildChallengeSection() {
    return _buildSection('Desafío y Producto final', [
      _buildTwoColumnRow([_buildInfoCard('Reto/Desafío', _currentSda?['sda_reto_desafio'] ?? 'Sin reto definido'), _buildInfoCard('Producto final', _currentSda?['sda_producto_final'] ?? 'Sin producto final')]),
    ]);
  }

  Widget _buildCurricularElementsSection() {
    return _buildSection('Elementos curriculares', [
      _buildTable(['RA', 'CE', 'Contenidos'], _getElementosCurriculares()),
    ]);
  }

  Widget _buildEvaluationSection() {
    return _buildSection('Evaluación', [
      _buildTableWithRowspan(['RA', 'CE', 'Método', 'Evaluador'], _getEvaluacionDataGrouped()),
    ]);
  }

  Widget _buildSoftSkillsSection() {
    return _buildSection('Soft Skills', [
      _buildTable(['Título', 'Método', 'Agente'], _getSoftSkillsData()),
    ]);
  }

  Widget _buildMethodologySection() {
    return _buildSection('Metodología', [
      _buildTable(['Metodologías activas', 'Descripción', 'Sugerencias'], _getMetodologiaData()),
    ]);
  }

  Widget _buildDidacticSequenceSection() {
    return _buildSection('Secuenciación didáctica', [
      _buildTable(['#', 'Actividades', 'Agrupamiento', 'Agente'], _getSecuenciacionDidacticaData()),
    ]);
  }

  Widget _buildSessionStructureSection() {
    if (_currentSda == null || _currentSda!['sesiones'] == null) {
      return _buildSection('Estructura de sesiones', [const Text('No hay sesiones disponibles')]);
    }

    final sesiones = _currentSda!['sesiones'] as List;
    final List<Widget> children = [];

    for (final sesion in sesiones) {
      // Cabecera de la sesión
      children.add(
        Container(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppTheme.radiusS),
            border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Text(
                'Sesión ${sesion['sesion_numero_sesion'] ?? 'N/A'}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: Text(sesion['sesion_titulo'] ?? 'Sin título', style: const TextStyle(color: Colors.black87)),
              ),
            ],
          ),
        ),
      );

      children.add(const SizedBox(height: AppTheme.spacingM));

      // Tabla objetivos / descripción
      children.add(
        _buildTable(
          ['Objetivos de la sesión', 'Descripción de la sesión'],
          [
            [sesion['sesion_objetivos'] ?? 'Sin objetivos', sesion['sesion_descripcion'] ?? 'Sin descripción'],
          ],
        ),
      );

      children.add(const SizedBox(height: AppTheme.spacingM));

      // Tabla RA / CE / Método / Agente (evaluación por sesión)
      children.add(_buildTableWithRowspan(['RA', 'CE', 'Método de evaluación', 'Agente'], _getSesionEvaluacionDataGrouped(sesion)));

      children.add(const SizedBox(height: AppTheme.spacingM));

      // NUEVA TABLA: Actividades de la sesión
      children.add(
        _buildTable([
          '#', // número de actividad
          'Título actividad',
          'Descripción actividad',
          'Título evaluación',
          'Ítems que evalúa (CE / Soft Skills)',
          'Tipo de evaluación',
          'Agente',
        ], _getSesionActividadesData(sesion as Map<String, dynamic>)),
      );

      if (sesiones.indexOf(sesion) < sesiones.length - 1) {
        children.add(const SizedBox(height: AppTheme.spacingXL));
      }
    }

    return _buildSection('Estructura de sesiones', children);
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(AppTheme.radiusM), topRight: Radius.circular(AppTheme.radiusM)),
              border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String content) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(AppTheme.radiusS),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: AppTheme.spacingS),
            Text(content, style: const TextStyle(fontSize: 12), textAlign: TextAlign.justify),
          ],
        ),
      ),
    );
  }

  Widget _buildThreeColumnRow(List<Widget> children) {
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

  Widget _buildTwoColumnRow(List<Widget> children) {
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

  Widget _buildTableWithRowspan(List<String> headers, List<Map<String, dynamic>> groupedData) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[400]!),
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
      ),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(AppTheme.radiusS), topRight: Radius.circular(AppTheme.radiusS)),
            ),
            child: Row(
              children: headers
                  .map(
                    (header) => Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(AppTheme.spacingS),
                        child: Text(
                          header,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          ...groupedData.map((group) {
            final raText = group['ra'] as String;
            final subRows = group['rows'] as List<List<String>>;

            return Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey[400]!)),
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(AppTheme.spacingS),
                        decoration: BoxDecoration(
                          border: Border(right: BorderSide(color: Colors.grey[400]!)),
                        ),
                        child: Center(
                          child: Text(raText, style: const TextStyle(fontSize: 11), textAlign: TextAlign.left),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: headers.length - 1,
                      child: Column(
                        children: subRows.asMap().entries.map((rowEntry) {
                          final rowIndex = rowEntry.key;
                          final row = rowEntry.value;

                          return Container(
                            decoration: BoxDecoration(
                              border: Border(top: rowIndex > 0 ? BorderSide(color: Colors.grey[400]!) : BorderSide.none),
                            ),
                            child: Row(
                              children: row.skip(1).toList().asMap().entries.map((cellEntry) {
                                final cellIndex = cellEntry.key;
                                final cell = cellEntry.value;

                                return Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(AppTheme.spacingS),
                                    decoration: BoxDecoration(
                                      border: cellIndex < row.length - 2 ? Border(right: BorderSide(color: Colors.grey[400]!)) : null,
                                    ),
                                    child: Text(cell, style: const TextStyle(fontSize: 11), textAlign: cellIndex == 0 ? TextAlign.justify : TextAlign.center),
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

  Widget _buildTable(List<String> headers, List<List<String>> rows) {
    // Detectamos si es la tabla de actividades de sesión
    final bool isSesionActividadesTable = headers.length == 7 && headers.contains('Título actividad');

    // Flex por columna
    List<int> columnFlex;
    if (isSesionActividadesTable) {
      // 0: # (estrecha)
      // 1: Título actividad (ancha)
      // 2: Descripción actividad (muy ancha)
      // 3: Título evaluación (ancha)
      // 4: Ítems que evalúa (muy ancha)
      // 5: Tipo de evaluación (estrecha)
      // 6: Agente (estrecha)
      columnFlex = [1, 3, 4, 3, 4, 2, 2];
    } else {
      columnFlex = List.filled(headers.length, 1);
    }

    TextAlign _resolveTextAlign(int index) {
      if (isSesionActividadesTable) {
        // Ajuste fino para la tabla de actividades
        switch (index) {
          case 0: // #
          case 5: // Tipo
          case 6: // Agente
            return TextAlign.center;
          case 2: // Descripción actividad
          case 4: // Ítems que evalúa
            return TextAlign.justify;
          default: // 1: título actividad, 3: título evaluación
            return TextAlign.left;
        }
      }

      // Comportamiento original para el resto de tablas
      return headers.length == 3
          ? (index == 2 ? TextAlign.justify : TextAlign.left)
          : headers.contains('Objetivos de la sesión')
          ? TextAlign.justify
          : headers.contains('Actividades') && headers.length == 4
          ? (index == 1 ? TextAlign.justify : TextAlign.center)
          : TextAlign.center;
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[400]!),
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
      ),
      child: Column(
        children: [
          // Cabecera
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(AppTheme.radiusS), topRight: Radius.circular(AppTheme.radiusS)),
            ),
            child: Row(
              children: headers.asMap().entries.map((entry) {
                final index = entry.key;
                final header = entry.value;

                return Expanded(
                  flex: columnFlex[index],
                  child: Container(
                    padding: const EdgeInsets.all(AppTheme.spacingS),
                    child: Text(
                      header,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          // Filas
          ...rows.map(
            (row) => Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey[400]!)),
              ),
              child: Row(
                children: row.asMap().entries.map((entry) {
                  final index = entry.key;
                  final cell = entry.value;

                  return Expanded(
                    flex: columnFlex[index],
                    child: Container(
                      padding: const EdgeInsets.all(AppTheme.spacingS),
                      child: Text(cell, style: const TextStyle(fontSize: 11), textAlign: _resolveTextAlign(index), softWrap: true),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Función para imprimir
  Future<void> _printDocument() async {
    try {
      final pdfData = await _generatePDF();
      await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdfData);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al imprimir: $e')));
      }
    }
  }

  // Función para generar y compartir PDF
  Future<void> _generateAndSharePDF() async {
    try {
      final pdfData = await _generatePDF();

      // Obtener directorio temporal
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/SdA_${_currentSda?['sda_numero'] ?? 'N-A'}_${_currentSda?['sda_titulo']?.replaceAll(RegExp(r'[^\w\s]'), '') ?? 'Sin_titulo'}.pdf');

      // Escribir el PDF al archivo
      await file.writeAsBytes(pdfData);

      // Compartir el archivo
      await Share.shareXFiles([XFile(file.path)], text: 'SdA ${_currentSda?['sda_numero'] ?? 'N/A'} - ${_currentSda?['sda_titulo'] ?? 'Sin título'}');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al generar PDF: $e')));
      }
    }
  }

  // Función para generar el PDF
  Future<Uint8List> _generatePDF() async {
    final pdf = pw.Document();

    if (_currentSda == null) {
      throw Exception('No hay datos de SdA disponibles');
    }

    // Información básica de la SdA
    final sdaNumero = _currentSda!['sda_numero'] ?? 'N/A';
    final sdaTitulo = _currentSda!['sda_titulo'] ?? 'Sin título';
    final sdaDescripcion = _currentSda!['sda_descripcion'] ?? 'Sin descripción';
    final moduloTitulo = widget.moduleData['title'] ?? 'Módulo';
    final cicloTitulo = widget.cycleData['ciclo_nombre'] ?? 'Ciclo';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(20),
        build: (pw.Context context) {
          return [
            // Encabezado
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(color: PdfColors.blue50, borderRadius: pw.BorderRadius.circular(5)),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    children: [
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: pw.BoxDecoration(color: PdfColors.blue, borderRadius: pw.BorderRadius.circular(3)),
                        child: pw.Text(
                          'SdA $sdaNumero',
                          style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold),
                        ),
                      ),
                      pw.Spacer(),
                      pw.Text(_currentSda!['sda_temporalizacion'] ?? 'Sin temporalización', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                  pw.SizedBox(height: 10),
                  pw.Text(sdaTitulo, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 5),
                  pw.Text('Módulo: $moduloTitulo'),
                  pw.Text('Ciclo: $cicloTitulo'),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Descripción
            pw.Text('Descripción', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Text(sdaDescripcion, textAlign: pw.TextAlign.justify),
            pw.SizedBox(height: 20),

            // Contextualización
            pw.Text('Contextualización', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            _buildPDFInfoSection('Justificación', _currentSda!['sda_contexto_justificacion'] ?? 'Sin justificación'),
            _buildPDFInfoSection('Contexto vida cotidiana', _currentSda!['sda_contexto_vida_cotidiana'] ?? 'Sin contexto'),
            _buildPDFInfoSection('Centro de interés', _currentSda!['sda_centro_interes'] ?? 'Sin centro de interés'),
            pw.SizedBox(height: 15),

            // Objetivos y ODS
            pw.Text('Objetivos Generales y ODS', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            _buildPDFInfoSection('Objetivos generales', _getObjetivosGenerales()),
            _buildPDFInfoSection('ODS', _getODSDescription()),
            pw.SizedBox(height: 15),

            // Competencias
            pw.Text('Competencias Profesionales, Personales y Sociales', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Text(_getCompetenciasProfesionales(), textAlign: pw.TextAlign.justify),
            pw.SizedBox(height: 15),

            // Desafío y Producto
            pw.Text('Reto y Producto Final', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            _buildPDFInfoSection('Reto/Desafío', _currentSda!['sda_reto_desafio'] ?? 'Sin reto definido'),
            _buildPDFInfoSection('Producto final', _currentSda!['sda_producto_final'] ?? 'Sin producto final'),
            pw.SizedBox(height: 20),

            // Elementos curriculares (tabla simplificada)
            pw.Text('Elementos Curriculares', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            _buildPDFTable(['RA', 'CE', 'Contenidos'], _getElementosCurriculares()),
            pw.SizedBox(height: 20),

            // Evaluación
            pw.Text('Evaluación', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            _buildPDFTableGrouped(_getEvaluacionDataGrouped()),
            pw.SizedBox(height: 20),

            // Soft Skills
            pw.Text('Soft Skills', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            _buildPDFTable(['Categoría', 'Soft Skills', 'Método de evaluación'], _getSoftSkillsData()),
            pw.SizedBox(height: 20),

            // Metodologías
            pw.Text('Metodologías', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            _buildPDFTable(['Metodología', 'Descripción', 'Categoría'], _getMetodologiaData()),
            pw.SizedBox(height: 20),

            // Secuenciación Didáctica
            pw.Text('Secuenciación Didáctica', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            _buildPDFTable(['#', 'Actividades', 'Agrupamiento', 'Agente'], _getSecuenciacionDidacticaData()),
            pw.SizedBox(height: 20),

            // Estructura de Sesiones
            _buildPDFSessionStructure(),

            // Nota al pie
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text('Generado desde ThinkEducation', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }

  // Helper para crear secciones de información en PDF
  pw.Widget _buildPDFInfoSection(String title, String content) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
          pw.SizedBox(height: 3),
          pw.Text(content, style: const pw.TextStyle(fontSize: 11), textAlign: pw.TextAlign.justify),
        ],
      ),
    );
  }

  // Helper para crear tablas en PDF
  pw.Widget _buildPDFTable(List<String> headers, List<List<String>> rows) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400),
      children: [
        // Header
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.blue50),
          children: headers
              .map(
                (header) => pw.Padding(
                  padding: const pw.EdgeInsets.all(8),
                  child: pw.Text(
                    header,
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
                    textAlign: pw.TextAlign.center,
                  ),
                ),
              )
              .toList(),
        ),
        // Rows (limitamos a las primeras 15 para evitar sobrecarga)
        ...rows
            .take(15)
            .map(
              (row) => pw.TableRow(
                children: row
                    .map(
                      (cell) => pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(cell.length > 300 ? '${cell.substring(0, 300)}...' : cell, style: const pw.TextStyle(fontSize: 9), textAlign: pw.TextAlign.left),
                      ),
                    )
                    .toList(),
              ),
            ),
      ],
    );
  }

  // Helper para crear tablas agrupadas en PDF (para evaluación)
  pw.Widget _buildPDFTableGrouped(List<Map<String, dynamic>> groupedData) {
    final List<pw.Widget> widgets = [];

    for (final group in groupedData.take(10)) {
      final String raText = group['ra'] ?? '';
      final List<List<String>> rows = List<List<String>>.from(group['rows'] ?? []);

      // Título del RA
      if (raText.isNotEmpty) {
        widgets.add(
          pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 5),
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(color: PdfColors.blue100, borderRadius: pw.BorderRadius.circular(3)),
            child: pw.Text(raText, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
          ),
        );
      }

      // Tabla de criterios
      if (rows.isNotEmpty) {
        widgets.add(
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey400),
            children: [
              // Header
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                children: ['CE', 'Método', 'Evaluador']
                    .map(
                      (header) => pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(
                          header,
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                          textAlign: pw.TextAlign.center,
                        ),
                      ),
                    )
                    .toList(),
              ),
              // Rows
              ...rows
                  .take(8)
                  .map(
                    (row) => pw.TableRow(
                      children: row
                          .skip(1)
                          .map(
                            (cell) => pw.Padding(
                              padding: const pw.EdgeInsets.all(4),
                              child: pw.Text(cell.length > 150 ? '${cell.substring(0, 150)}...' : cell, style: const pw.TextStyle(fontSize: 8), textAlign: pw.TextAlign.left),
                            ),
                          )
                          .toList(),
                    ),
                  ),
            ],
          ),
        );
      }

      widgets.add(pw.SizedBox(height: 10));
    }

    return pw.Column(children: widgets);
  }

  // Helper para crear estructura de sesiones en PDF
  pw.Widget _buildPDFSessionStructure() {
    if (_currentSda == null || _currentSda!['sesiones'] == null) {
      return pw.Text('No hay sesiones disponibles');
    }

    final sesiones = _currentSda!['sesiones'] as List;
    final List<pw.Widget> widgets = [];

    widgets.add(pw.Text('Estructura de Sesiones', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)));
    widgets.add(pw.SizedBox(height: 10));

    for (final sesion in sesiones.take(5)) {
      // Limitamos a 5 sesiones
      // Header de sesión
      widgets.add(
        pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 8),
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(color: PdfColors.blue50, borderRadius: pw.BorderRadius.circular(3)),
          child: pw.Text('Sesión ${sesion['sesion_numero_sesion'] ?? 'N/A'} - ${sesion['sesion_titulo'] ?? 'Sin título'}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
        ),
      );

      // Tabla de objetivos y descripción
      final objetivosData = [
        ['Objetivos de la sesión', sesion['sesion_objetivos'] ?? 'Sin objetivos'],
        ['Descripción', sesion['sesion_descripcion'] ?? 'Sin descripción'],
      ];

      widgets.add(
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey400),
          children: objetivosData
              .map(
                (row) => pw.TableRow(
                  children: row
                      .map(
                        (cell) => pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text(cell.length > 200 ? '${cell.substring(0, 200)}...' : cell, style: const pw.TextStyle(fontSize: 9), textAlign: pw.TextAlign.left),
                        ),
                      )
                      .toList(),
                ),
              )
              .toList(),
        ),
      );

      widgets.add(pw.SizedBox(height: 15));
    }

    return pw.Column(children: widgets);
  }
}
