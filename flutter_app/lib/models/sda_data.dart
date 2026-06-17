import 'sda_session.dart';

/// Modelo principal que representa una Situación de Aprendizaje (SdA) completa.
///
/// Este objeto es inmutable y contiene toda la información necesaria para definir
/// una SdA, desde sus datos generales hasta los elementos curriculares y la
/// estructura detallada de sus sesiones.
class SdAData {
  /// El identificador único del módulo al que pertenece la SdA.
  final String moduleId;

  /// El identificador único del ciclo formativo.
  final String cycleId;

  /// El título principal de la Situación de Aprendizaje.
  final String tituloSdA;

  /// Una descripción o justificación general de la SdA.
  final String descripcionSdA;

  /// Datos adicionales o específicos del módulo, almacenados como un mapa dinámico.
  final Map<String, dynamic> moduleData;

  // --- Elementos Curriculares Globales ---
  // Cada mapa almacena el ID del elemento y un booleano indicando si está seleccionado.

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

  // --- Datos de Sesiones ---

  /// El número total de sesiones planificadas para esta SdA.
  final int numeroSesiones;

  /// La duración estándar de cada sesión en minutos.
  final int duracionSesiones;

  /// La lista de objetos [SdASession] que detallan cada una de las sesiones.
  final List<SdASession> sessions;

  SdAData({
    required this.moduleId,
    required this.cycleId,
    required this.tituloSdA,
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
    required this.numeroSesiones,
    required this.duracionSesiones,
    required this.sessions,
  });

  /// Convierte la instancia de [SdAData] a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'moduleId': moduleId,
      'cycleId': cycleId,
      'tituloSdA': tituloSdA,
      'descripcionSdA': descripcionSdA,
      'moduleData': moduleData,
      'selectedOrientaciones': selectedOrientaciones,
      'selectedProspectiva': selectedProspectiva,
      'selectedRA': selectedRA,
      'selectedCE': selectedCE,
      'selectedBloques': selectedBloques,
      'selectedElementos': selectedElementos,
      'selectedObjetivos': selectedObjetivos,
      'selectedCompetencias': selectedCompetencias,
      'selectedMetodologias': selectedMetodologias,
      'selectedSoftskills': selectedSoftskills,
      'selectedODS': selectedODS,
      'selectedMetas': selectedMetas,
      'selectedRetos': selectedRetos,
      'numeroSesiones': numeroSesiones,
      'duracionSesiones': duracionSesiones,
      'sessions': sessions.map((s) => s.toJson()).toList(),
    };
  }

  /// Crea una instancia de [SdAData] a partir de un mapa JSON.
  factory SdAData.fromJson(Map<String, dynamic> json) {
    return SdAData(
      moduleId: json['moduleId'],
      cycleId: json['cycleId'],
      tituloSdA: json['tituloSdA'],
      descripcionSdA: json['descripcionSdA'],
      moduleData: Map<String, dynamic>.from(json['moduleData']),
      selectedOrientaciones: Map<String, bool>.from(json['selectedOrientaciones']),
      selectedProspectiva: Map<String, bool>.from(json['selectedProspectiva']),
      selectedRA: Map<String, bool>.from(json['selectedRA']),
      selectedCE: Map<String, bool>.from(json['selectedCE']),
      selectedBloques: Map<String, bool>.from(json['selectedBloques']),
      selectedElementos: Map<String, bool>.from(json['selectedElementos']),
      selectedObjetivos: Map<String, bool>.from(json['selectedObjetivos']),
      selectedCompetencias: Map<String, bool>.from(json['selectedCompetencias']),
      selectedMetodologias: Map<String, bool>.from(json['selectedMetodologias']),
      selectedSoftskills: Map<String, bool>.from(json['selectedSoftskills']),
      selectedODS: Map<String, bool>.from(json['selectedODS']),
      selectedMetas: Map<String, bool>.from(json['selectedMetas']),
      selectedRetos: Map<String, bool>.from(json['selectedRetos']),
      numeroSesiones: json['numeroSesiones'],
      duracionSesiones: json['duracionSesiones'],
      sessions: (json['sessions'] as List)
          .map((sessionJson) => SdASession.fromJson(sessionJson))
          .toList(),
    );
  }
}