import 'package:flutter/material.dart';

class CurricularManager extends ChangeNotifier {
  // --- SINGLETON ---
  static final CurricularManager _instance = CurricularManager._internal();
  factory CurricularManager() => _instance;
  CurricularManager._internal();

  // --- DATOS DEL MÓDULO ---
  Map<String, dynamic>? _moduleData;

  // --- ESTADOS DE SELECCIÓN (Checkboxes) ---
  final Map<String, bool> selectedOrientaciones = {};
  final Map<String, bool> selectedProspectiva = {};
  final Map<String, bool> selectedRA = {};
  final Map<String, bool> selectedCE = {};
  final Map<String, bool> selectedBloques = {};
  final Map<String, bool> selectedElementos = {};
  final Map<String, bool> selectedObjetivos = {};
  final Map<String, bool> selectedCompetencias = {};
  final Map<String, bool> selectedMetodologias = {};
  final Map<String, bool> selectedSoftskills = {};
  final Map<String, bool> selectedODS = {};
  final Map<String, bool> selectedMetas = {};
  final Map<String, bool> selectedRetos = {};

  // --- ESTADOS DE INCLUSIÓN (ON/OFF para IA) ---
  final Map<String, bool> includeInVincular = {'orientaciones': false, 'prospectiva': false, 'ra_ce': false, 'contenidos': false, 'objetivos': false, 'competencias': false, 'metodologias': false, 'softskills': false, 'ods': false, 'retos': false};

  // --- GETTERS Y SETTERS ---
  Map<String, dynamic>? get moduleData => _moduleData;

  void setModuleData(Map<String, dynamic> data) {
    _moduleData = data;
    configurarValoresPorDefecto();
    notifyListeners();
  }

  // --- LÓGICA VISUAL (Color de botones) ---
  bool hasSelections(String category) {
    switch (category) {
      case 'orientaciones':
        return selectedOrientaciones.containsValue(true);
      case 'prospectiva':
        return selectedProspectiva.containsValue(true);
      case 'ra_ce':
        return selectedRA.containsValue(true) || selectedCE.containsValue(true);
      case 'contenidos':
        return selectedBloques.containsValue(true) || selectedElementos.containsValue(true);
      case 'objetivos':
        return selectedObjetivos.containsValue(true);
      case 'competencias':
        return selectedCompetencias.containsValue(true);
      case 'metodologias':
        return selectedMetodologias.containsValue(true);
      case 'softskills':
        return selectedSoftskills.containsValue(true);
      case 'ods':
        return selectedODS.containsValue(true) || selectedMetas.containsValue(true);
      case 'retos':
        return selectedRetos.containsValue(true);
      default:
        return false;
    }
  }

  // --- ACCIONES ---

  void toggleIncludeInVincular(String category) {
    includeInVincular[category] = !(includeInVincular[category] ?? false);
    notifyListeners();
  }

  // 1. Selección Simple (Objetivos, Retos, Metodologías, Prospectiva, Orientaciones, Items sueltos)
  void toggleSelection(Map<String, bool> map, String id, bool value) {
    map[id] = value;
    notifyListeners();
  }

  // 2. Selección RA -> Criterios (Padre -> Hijos)
  void toggleRA(String raId, bool value) {
    selectedRA[raId] = value;
    if (_moduleData != null) {
      final raList = _moduleData!['grupo_ra_con_sus_ce'] as List? ?? [];
      final raFound = raList.firstWhere((r) => r['id_ra'].toString() == raId, orElse: () => null);

      if (raFound != null) {
        for (var ce in raFound['criterios_evaluacion']) {
          selectedCE[ce['id_ce'].toString()] = value;
        }
      }
    }
    notifyListeners();
  }

  // 3. Selección Bloque -> Elementos (Padre -> Hijos)
  void toggleBloque(String bloqueId, bool value) {
    selectedBloques[bloqueId] = value;
    if (_moduleData != null) {
      final bloquesList = _moduleData!['bloques_contenidos'] as List? ?? [];
      final bloqueFound = bloquesList.firstWhere((b) => b['id_bloque'].toString() == bloqueId, orElse: () => null);

      if (bloqueFound != null) {
        for (var el in bloqueFound['elementos_bloque']) {
          selectedElementos[el['id_elemento'].toString()] = value;
        }
      }
    }
    notifyListeners();
  }

  // 4. Selección ODS -> Metas (Padre -> Hijos)
  void toggleODS(String odsId, bool value) {
    selectedODS[odsId] = value;
    if (_moduleData != null) {
      final odsList = _moduleData!['ods'] as List? ?? [];
      final odsFound = odsList.firstWhere((o) => o['id_ods'].toString() == odsId, orElse: () => null);

      if (odsFound != null) {
        for (var meta in odsFound['metas']) {
          selectedMetas[meta['id_meta'].toString()] = value;
        }
      }
    }
    notifyListeners();
  }

  // 5. Aplicar selecciones automáticas basadas en respuesta de ChatGPT
  void aplicarSeleccionesAutomaticas(Map<String, dynamic> relacionesChatGPT) {
    try {
      bool contenidosActualizados = false;
      bool objetivosActualizados = false;
      bool competenciasActualizadas = false;

      // Aplicar contenidos relacionados
      if (relacionesChatGPT.containsKey('contenidos_relacionados')) {
        final contenidosIds = List<String>.from(relacionesChatGPT['contenidos_relacionados'].map((id) => id.toString()));
        if (contenidosIds.isNotEmpty) {
          for (String id in contenidosIds) {
            selectedElementos[id] = true;
          }
          contenidosActualizados = true;
        }
      }

      // Aplicar objetivos relacionados
      if (relacionesChatGPT.containsKey('objetivos_relacionados')) {
        final objetivosIds = List<String>.from(relacionesChatGPT['objetivos_relacionados'].map((id) => id.toString()));
        if (objetivosIds.isNotEmpty) {
          for (String id in objetivosIds) {
            selectedObjetivos[id] = true;
          }
          objetivosActualizados = true;
        }
      }

      // Aplicar competencias relacionadas
      if (relacionesChatGPT.containsKey('competencias_relacionadas')) {
        final competenciasIds = List<String>.from(relacionesChatGPT['competencias_relacionadas'].map((id) => id.toString()));
        if (competenciasIds.isNotEmpty) {
          for (String id in competenciasIds) {
            selectedCompetencias[id] = true;
          }
          competenciasActualizadas = true;
        }
      }

      // Activar botones ON/OFF para categorías que fueron actualizadas
      if (contenidosActualizados) {
        includeInVincular['contenidos'] = true;
      }
      if (objetivosActualizados) {
        includeInVincular['objetivos'] = true;
      }
      if (competenciasActualizadas) {
        includeInVincular['competencias'] = true;
      }

      // Activar botón ON/OFF para RA/CE también
      includeInVincular['ra_ce'] = true;

      notifyListeners();
    } catch (e) {
      print('Error aplicando selecciones automáticas: $e');
    }
  }

  // 6. Obtener elementos seleccionados en formato para ChatGPT
  Map<String, dynamic> obtenerElementosSeleccionados() {
    if (_moduleData == null) return {};

    Map<String, dynamic> elementos = {};

    // RA/CE seleccionados
    List<Map<String, dynamic>> raceSeleccionados = [];
    final raList = _moduleData!['grupo_ra_con_sus_ce'] as List? ?? [];
    for (var ra in raList) {
      final raId = ra['id_ra'].toString();
      if (selectedRA[raId] == true) {
        Map<String, dynamic> raData = Map.from(ra);
        raData['criterios_evaluacion'] = (ra['criterios_evaluacion'] as List? ?? []).where((ce) => selectedCE[ce['id_ce'].toString()] == true).toList();
        raceSeleccionados.add(raData);
      }
    }
    if (raceSeleccionados.isNotEmpty) elementos['ra_ce'] = raceSeleccionados;

    return elementos;
  }

  // 7. Obtener todos los elementos disponibles para ChatGPT
  Map<String, dynamic> obtenerTodosLosElementos() {
    if (_moduleData == null) return {};

    Map<String, dynamic> elementos = {};

    // Contenidos (elementos de bloques)
    List<Map<String, dynamic>> contenidos = [];
    final bloques = _moduleData!['bloques_contenidos'] as List? ?? [];
    for (var bloque in bloques) {
      final elementosBloque = bloque['elementos_bloque'] as List? ?? [];
      contenidos.addAll(elementosBloque.cast<Map<String, dynamic>>());
    }
    elementos['contenidos'] = contenidos;

    // Objetivos generales
    elementos['objetivos'] = _moduleData!['objetivos_generales_del_ciclo'] as List? ?? [];

    // Competencias CPPs
    elementos['competencias'] = _moduleData!['competencias_profesionales_personales_sociales_del_ciclo'] as List? ?? [];

    return elementos;
  }

  // 8. Configurar valores por defecto
  void configurarValoresPorDefecto() {
    // Configurar Orientaciones como seleccionado por defecto
    selectedOrientaciones['orientaciones'] = true;

    // Configurar Prospectiva como seleccionado por defecto
    selectedProspectiva['prospectiva'] = true;

    // Configurar botones ON/OFF por defecto
    includeInVincular['orientaciones'] = true;
    includeInVincular['prospectiva'] = true;

    notifyListeners();
  }

  // 9. Utilidad para limpiar todo
  void clearAll() {
    selectedOrientaciones.clear();
    selectedProspectiva.clear();
    selectedRA.clear();
    selectedCE.clear();
    selectedBloques.clear();
    selectedElementos.clear();
    selectedObjetivos.clear();
    selectedCompetencias.clear();
    selectedMetodologias.clear();
    selectedSoftskills.clear();
    selectedODS.clear();
    selectedMetas.clear();
    selectedRetos.clear();
    notifyListeners();
  }

  // 10. Resetear completamente el singleton
  void resetInstance() {
    // Limpiar datos del módulo
    _moduleData = null;

    // Limpiar todas las selecciones
    clearAll();

    // Resetear botones ON/OFF
    includeInVincular.clear();
    includeInVincular.addAll({
      'orientaciones': false,
      'prospectiva': false,
      'ra_ce': false,
      'contenidos': false,
      'objetivos': false,
      'competencias': false,
      'metodologias': false,
      'softskills': false,
      'ods': false,
      'retos': false
    });

    notifyListeners();
  }
}
