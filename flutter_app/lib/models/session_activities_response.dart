/// Modelo que representa la respuesta del servidor al obtener actividades de una sesión.
class SessionActivitiesResponse {
  final int idSesion;
  final List<ActivityData> actividades;

  SessionActivitiesResponse({
    required this.idSesion,
    required this.actividades,
  });

  factory SessionActivitiesResponse.fromJson(Map<String, dynamic> json) {
    return SessionActivitiesResponse(
      idSesion: json['id_sesion'] ?? 0,
      actividades: (json['actividades'] as List?)
          ?.map((item) => ActivityData.fromJson(item))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_sesion': idSesion,
      'actividades': actividades.map((a) => a.toJson()).toList(),
    };
  }

  bool get hasActivities => actividades.isNotEmpty;
}

/// Modelo que representa una actividad individual.
class ActivityData {
  final int? idActividad;
  final String actividadTitulo;
  final String actividadDescripcion;
  final int actividadOrden;
  final List<EvaluationData> evaluaciones;

  ActivityData({
    this.idActividad,
    required this.actividadTitulo,
    required this.actividadDescripcion,
    required this.actividadOrden,
    required this.evaluaciones,
  });

  factory ActivityData.fromJson(Map<String, dynamic> json) {
    return ActivityData(
      idActividad: json['id_actividad'],
      actividadTitulo: json['actividad_titulo']?.toString() ?? '',
      actividadDescripcion: json['actividad_descripcion']?.toString() ?? '',
      actividadOrden: json['actividad_orden'] ?? 0,
      evaluaciones: (json['evaluaciones'] as List?)
          ?.map((item) => EvaluationData.fromJson(item))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_actividad': idActividad,
      'actividad_titulo': actividadTitulo,
      'actividad_descripcion': actividadDescripcion,
      'actividad_orden': actividadOrden,
      'evaluaciones': evaluaciones.map((e) => e.toJson()).toList(),
    };
  }

  bool get isExisting => idActividad != null;
}

/// Modelo que representa una evaluación individual.
class EvaluationData {
  final int? idEvaluacion;
  final String evaluacionTitulo;
  final String evaluacionDescripcion;
  final String evaluacionTipo; // "lista_control" o "lista_valoracion"
  final String evaluacionVinculo; // "ce" o "skills"
  final String evaluacionEvaluador; // "profesor", "alumno", "coevaluacion"
  final List<CriterioEvaluacion> criteriosEvaluacion;
  final List<SoftskillItem> softskills;

  EvaluationData({
    this.idEvaluacion,
    required this.evaluacionTitulo,
    required this.evaluacionDescripcion,
    required this.evaluacionTipo,
    required this.evaluacionVinculo,
    required this.evaluacionEvaluador,
    required this.criteriosEvaluacion,
    required this.softskills,
  });

  factory EvaluationData.fromJson(Map<String, dynamic> json) {
    return EvaluationData(
      idEvaluacion: json['id_evaluacion'],
      evaluacionTitulo: json['evaluacion_titulo']?.toString() ?? '',
      evaluacionDescripcion: json['evaluacion_descripcion']?.toString() ?? '',
      evaluacionTipo: json['evaluacion_tipo']?.toString() ?? 'lista_control',
      evaluacionVinculo: json['evaluacion_vinculo']?.toString() ?? 'ce',
      evaluacionEvaluador: json['evaluacion_evaluador']?.toString() ?? 'profesor',
      criteriosEvaluacion: (json['criterios_evaluacion'] as List?)
          ?.map((item) => CriterioEvaluacion.fromJson(item))
          .toList() ?? [],
      softskills: (json['softskills'] as List?)
          ?.map((item) => SoftskillItem.fromJson(item))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_evaluacion': idEvaluacion,
      'evaluacion_titulo': evaluacionTitulo,
      'evaluacion_descripcion': evaluacionDescripcion,
      'evaluacion_tipo': evaluacionTipo,
      'evaluacion_vinculo': evaluacionVinculo,
      'evaluacion_evaluador': evaluacionEvaluador,
      'criterios_evaluacion': criteriosEvaluacion.map((c) => c.toJson()).toList(),
      'softskills': softskills.map((s) => s.toJson()).toList(),
    };
  }

  bool get isExisting => idEvaluacion != null;
  bool get isListaControl => evaluacionTipo == 'lista_control';
  bool get isListaValoracion => evaluacionTipo == 'lista_valoracion';
  bool get isVinculoCE => evaluacionVinculo == 'ce';
  bool get isVinculoSkills => evaluacionVinculo == 'skills';
  bool get isEvaluadorProfesor => evaluacionEvaluador == 'profesor';
  bool get isEvaluadorAlumno => evaluacionEvaluador == 'alumno';
  bool get isEvaluadorCoevaluacion => evaluacionEvaluador == 'coevaluacion';

  // Mapeo a formato de interfaz
  String get tipoEvaluacionUI => isListaControl ? 'Lista de control' : 'Lista de valoración';
  String get tipoContenidoUI => isVinculoCE ? 'RA/CE' : 'Skills';
  String get tipoEvaluadorUI {
    if (isEvaluadorAlumno) return 'Alumno';
    if (isEvaluadorCoevaluacion) return 'Coevaluación';
    return 'Profesor';
  }
}

/// Modelo que representa un criterio de evaluación.
class CriterioEvaluacion {
  final int idCe;
  final String ceDescripcion;
  final int idRa;
  final String raDescripcion;

  CriterioEvaluacion({
    required this.idCe,
    required this.ceDescripcion,
    required this.idRa,
    required this.raDescripcion,
  });

  factory CriterioEvaluacion.fromJson(Map<String, dynamic> json) {
    return CriterioEvaluacion(
      idCe: json['id_ce'] ?? 0,
      ceDescripcion: json['ce_descripcion']?.toString() ?? '',
      idRa: json['id_ra'] ?? 0,
      raDescripcion: json['ra_descripcion']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_ce': idCe,
      'ce_descripcion': ceDescripcion,
      'id_ra': idRa,
      'ra_descripcion': raDescripcion,
    };
  }
}

/// Modelo que representa un item de softskill.
class SoftskillItem {
  final int idSoftskillsItems;
  final String skItemTitulo;
  final String skItemDescripcion;
  final int idCategoria;
  final SoftskillCategory categoriaSoftskills;

  SoftskillItem({
    required this.idSoftskillsItems,
    required this.skItemTitulo,
    required this.skItemDescripcion,
    required this.idCategoria,
    required this.categoriaSoftskills,
  });

  factory SoftskillItem.fromJson(Map<String, dynamic> json) {
    return SoftskillItem(
      idSoftskillsItems: json['id_softskills_items'] ?? 0,
      skItemTitulo: json['sk_item_titulo']?.toString() ?? '',
      skItemDescripcion: json['sk_item_descripcion']?.toString() ?? '',
      idCategoria: json['id_categoria'] ?? 0,
      categoriaSoftskills: SoftskillCategory.fromJson(json['categoria_softskills'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_softskills_items': idSoftskillsItems,
      'sk_item_titulo': skItemTitulo,
      'sk_item_descripcion': skItemDescripcion,
      'id_categoria': idCategoria,
      'categoria_softskills': categoriaSoftskills.toJson(),
    };
  }
}

/// Modelo que representa una categoría de softskill.
class SoftskillCategory {
  final String skCatNombre;
  final String skCatDescripcion;

  SoftskillCategory({
    required this.skCatNombre,
    required this.skCatDescripcion,
  });

  factory SoftskillCategory.fromJson(Map<String, dynamic> json) {
    return SoftskillCategory(
      skCatNombre: json['sk_cat_nombre']?.toString() ?? '',
      skCatDescripcion: json['sk_cat_descripcion']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sk_cat_nombre': skCatNombre,
      'sk_cat_descripcion': skCatDescripcion,
    };
  }
}