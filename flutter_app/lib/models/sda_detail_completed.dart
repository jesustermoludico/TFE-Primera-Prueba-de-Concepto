/// Modelo para manejar la respuesta completa de una SdA con todos sus detalles
class SdADetailCompleted {
  final String status;
  final SdADetailData data;
  final String message;

  SdADetailCompleted({required this.status, required this.data, required this.message});

  factory SdADetailCompleted.fromJson(Map<String, dynamic> json) {
    return SdADetailCompleted(status: json['status'] ?? '', data: SdADetailData.fromJson(json['data'] ?? {}), message: json['message'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'status': status, 'data': data.toJson(), 'message': message};
  }
}

class SdADetailData {
  final int idModulo;
  final String moduloTitulo;
  final SituacionAprendizaje situacionAprendizaje;

  SdADetailData({required this.idModulo, required this.moduloTitulo, required this.situacionAprendizaje});

  factory SdADetailData.fromJson(Map<String, dynamic> json) {
    return SdADetailData(idModulo: json['id_modulo'] ?? 0, moduloTitulo: json['modulo_titulo'] ?? '', situacionAprendizaje: SituacionAprendizaje.fromJson(json['situacion_aprendizaje'] ?? {}));
  }

  Map<String, dynamic> toJson() {
    return {'id_modulo': idModulo, 'modulo_titulo': moduloTitulo, 'situacion_aprendizaje': situacionAprendizaje.toJson()};
  }
}

class SituacionAprendizaje {
  final int idSda;
  final int sdaNumero;
  final String sdaTitulo;
  final String sdaObjetivos;
  final String sdaDescripcion;
  final String sdaContextoJustificacion;
  final String sdaContextoVidaCotidiana;
  final String sdaCentroInteres;
  final String sdaRetoDesafio;
  final String sdaProductoFinal;
  final String sdaTemporalizacion;
  final List<SesionDetalle> sesiones;

  SituacionAprendizaje({
    required this.idSda,
    required this.sdaNumero,
    required this.sdaTitulo,
    required this.sdaObjetivos,
    required this.sdaDescripcion,
    required this.sdaContextoJustificacion,
    required this.sdaContextoVidaCotidiana,
    required this.sdaCentroInteres,
    required this.sdaRetoDesafio,
    required this.sdaProductoFinal,
    required this.sdaTemporalizacion,
    required this.sesiones,
  });

  factory SituacionAprendizaje.fromJson(Map<String, dynamic> json) {
    return SituacionAprendizaje(
      idSda: json['id_sda'] ?? 0,
      sdaNumero: json['sda_numero'] ?? 0,
      sdaTitulo: json['sda_titulo'] ?? '',
      sdaObjetivos: json['sda_objetivos'] ?? '',
      sdaDescripcion: json['sda_descripcion'] ?? '',
      sdaContextoJustificacion: json['sda_contexto_justificacion'] ?? '',
      sdaContextoVidaCotidiana: json['sda_contexto_vida_cotidiana'] ?? '',
      sdaCentroInteres: json['sda_centro_interes'] ?? '',
      sdaRetoDesafio: json['sda_reto_desafio'] ?? '',
      sdaProductoFinal: json['sda_producto_final'] ?? '',
      sdaTemporalizacion: json['sda_temporalizacion'] ?? '',
      sesiones: (json['sesiones'] as List<dynamic>? ?? []).map((sesion) => SesionDetalle.fromJson(sesion)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_sda': idSda,
      'sda_numero': sdaNumero,
      'sda_titulo': sdaTitulo,
      'sda_objetivos': sdaObjetivos,
      'sda_descripcion': sdaDescripcion,
      'sda_contexto_justificacion': sdaContextoJustificacion,
      'sda_contexto_vida_cotidiana': sdaContextoVidaCotidiana,
      'sda_centro_interes': sdaCentroInteres,
      'sda_reto_desafio': sdaRetoDesafio,
      'sda_producto_final': sdaProductoFinal,
      'sda_temporalizacion': sdaTemporalizacion,
      'sesiones': sesiones.map((sesion) => sesion.toJson()).toList(),
    };
  }
}

class SesionDetalle {
  final int idSesion;
  final int sesionNumeroSesion;
  final String sesionTitulo;
  final String sesionObjetivos;
  final String sesionDescripcion;
  final List<CompetenciaDetalle> competencias;
  final List<ContenidoDetalle> contenidos;
  final List<MetodologiaDetalle> metodologias;
  final List<ObjetivoGeneralDetalle> objetivosGenerales;
  final List<RetoXXIDetalle> retosXxi;
  final List<ActividadDetalle> actividades;

  SesionDetalle({
    required this.idSesion,
    required this.sesionNumeroSesion,
    required this.sesionTitulo,
    required this.sesionObjetivos,
    required this.sesionDescripcion,
    required this.competencias,
    required this.contenidos,
    required this.metodologias,
    required this.objetivosGenerales,
    required this.retosXxi,
    required this.actividades,
  });

  factory SesionDetalle.fromJson(Map<String, dynamic> json) {
    return SesionDetalle(
      idSesion: json['id_sesion'] ?? 0,
      sesionNumeroSesion: json['sesion_numero_sesion'] ?? 0,
      sesionTitulo: json['sesion_titulo'] ?? '',
      sesionObjetivos: json['sesion_objetivos'] ?? '',
      sesionDescripcion: json['sesion_descripcion'] ?? '',
      competencias: (json['competencias'] as List<dynamic>? ?? []).map((comp) => CompetenciaDetalle.fromJson(comp)).toList(),
      contenidos: (json['contenidos'] as List<dynamic>? ?? []).map((cont) => ContenidoDetalle.fromJson(cont)).toList(),
      metodologias: (json['metodologias'] as List<dynamic>? ?? []).map((met) => MetodologiaDetalle.fromJson(met)).toList(),
      objetivosGenerales: (json['objetivos_generales'] as List<dynamic>? ?? []).map((obj) => ObjetivoGeneralDetalle.fromJson(obj)).toList(),
      retosXxi: (json['retos_xxi'] as List<dynamic>? ?? []).map((reto) => RetoXXIDetalle.fromJson(reto)).toList(),
      actividades: (json['actividades'] as List<dynamic>? ?? []).map((act) => ActividadDetalle.fromJson(act)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_sesion': idSesion,
      'sesion_numero_sesion': sesionNumeroSesion,
      'sesion_titulo': sesionTitulo,
      'sesion_objetivos': sesionObjetivos,
      'sesion_descripcion': sesionDescripcion,
      'competencias': competencias.map((comp) => comp.toJson()).toList(),
      'contenidos': contenidos.map((cont) => cont.toJson()).toList(),
      'metodologias': metodologias.map((met) => met.toJson()).toList(),
      'objetivos_generales': objetivosGenerales.map((obj) => obj.toJson()).toList(),
      'retos_xxi': retosXxi.map((reto) => reto.toJson()).toList(),
      'actividades': actividades.map((act) => act.toJson()).toList(),
    };
  }
}

class CompetenciaDetalle {
  final int idCompetencia;
  final String ccpsLetra;
  final String ccpsDescripcion;

  CompetenciaDetalle({required this.idCompetencia, required this.ccpsLetra, required this.ccpsDescripcion});

  factory CompetenciaDetalle.fromJson(Map<String, dynamic> json) {
    return CompetenciaDetalle(idCompetencia: json['id_competencia'] ?? 0, ccpsLetra: json['ccps_letra'] ?? '', ccpsDescripcion: json['ccps_descripcion'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'id_competencia': idCompetencia, 'ccps_letra': ccpsLetra, 'ccps_descripcion': ccpsDescripcion};
  }
}

class ContenidoDetalle {
  final int idBloque;
  final String contenidoTitulo;
  final int contenidoOrden;
  final List<ElementoContenido> elementos;

  ContenidoDetalle({required this.idBloque, required this.contenidoTitulo, required this.contenidoOrden, required this.elementos});

  factory ContenidoDetalle.fromJson(Map<String, dynamic> json) {
    return ContenidoDetalle(
      idBloque: json['id_bloque'] ?? 0,
      contenidoTitulo: json['contenido_titulo'] ?? '',
      contenidoOrden: json['contenido_orden'] ?? 0,
      elementos: (json['elementos'] as List<dynamic>? ?? []).map((elem) => ElementoContenido.fromJson(elem)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id_bloque': idBloque, 'contenido_titulo': contenidoTitulo, 'contenido_orden': contenidoOrden, 'elementos': elementos.map((elem) => elem.toJson()).toList()};
  }
}

class ElementoContenido {
  final int idElemento;
  final String elementoContenidosDescripcion;
  final int elementoContenidosOrden;

  ElementoContenido({required this.idElemento, required this.elementoContenidosDescripcion, required this.elementoContenidosOrden});

  factory ElementoContenido.fromJson(Map<String, dynamic> json) {
    return ElementoContenido(idElemento: json['id_elemento'] ?? 0, elementoContenidosDescripcion: json['elemento_contenidos_descripcion'] ?? '', elementoContenidosOrden: json['elemento_contenidos_orden'] ?? 0);
  }

  Map<String, dynamic> toJson() {
    return {'id_elemento': idElemento, 'elemento_contenidos_descripcion': elementoContenidosDescripcion, 'elemento_contenidos_orden': elementoContenidosOrden};
  }
}

class MetodologiaDetalle {
  final int idMetodologia;
  final String metodologiaTitulo;
  final String metodologiaDescripcion;
  final String metodologiaSugerenciasImplementacion;
  final String metodologiaConsejos;

  MetodologiaDetalle({required this.idMetodologia, required this.metodologiaTitulo, required this.metodologiaDescripcion, required this.metodologiaSugerenciasImplementacion, required this.metodologiaConsejos});

  factory MetodologiaDetalle.fromJson(Map<String, dynamic> json) {
    return MetodologiaDetalle(
      idMetodologia: json['id_metodologia'] ?? 0,
      metodologiaTitulo: json['metodologia_titulo'] ?? '',
      metodologiaDescripcion: json['metodologia_descripcion'] ?? '',
      metodologiaSugerenciasImplementacion: json['metodologia_sugerencias_implementacion'] ?? '',
      metodologiaConsejos: json['metodologia_consejos'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_metodologia': idMetodologia,
      'metodologia_titulo': metodologiaTitulo,
      'metodologia_descripcion': metodologiaDescripcion,
      'metodologia_sugerencias_implementacion': metodologiaSugerenciasImplementacion,
      'metodologia_consejos': metodologiaConsejos,
    };
  }
}

class ObjetivoGeneralDetalle {
  final int idObjetivoGeneral;
  final String ogDescripcion;
  final int ogOrden;

  ObjetivoGeneralDetalle({required this.idObjetivoGeneral, required this.ogDescripcion, required this.ogOrden});

  factory ObjetivoGeneralDetalle.fromJson(Map<String, dynamic> json) {
    return ObjetivoGeneralDetalle(idObjetivoGeneral: json['id_objetivo_general'] ?? 0, ogDescripcion: json['og_descripcion'] ?? '', ogOrden: json['og_orden'] ?? 0);
  }

  Map<String, dynamic> toJson() {
    return {'id_objetivo_general': idObjetivoGeneral, 'og_descripcion': ogDescripcion, 'og_orden': ogOrden};
  }
}

class RetoXXIDetalle {
  final int idReto;
  final String retoTitulo;
  final String retoSlug;
  final String retoDescripcion;
  final int retoOrden;

  RetoXXIDetalle({required this.idReto, required this.retoTitulo, required this.retoSlug, required this.retoDescripcion, required this.retoOrden});

  factory RetoXXIDetalle.fromJson(Map<String, dynamic> json) {
    return RetoXXIDetalle(idReto: json['id_reto'] ?? 0, retoTitulo: json['reto_titulo'] ?? '', retoSlug: json['reto_slug'] ?? '', retoDescripcion: json['reto_descripcion'] ?? '', retoOrden: json['reto_orden'] ?? 0);
  }

  Map<String, dynamic> toJson() {
    return {'id_reto': idReto, 'reto_titulo': retoTitulo, 'reto_slug': retoSlug, 'reto_descripcion': retoDescripcion, 'reto_orden': retoOrden};
  }
}

class ActividadDetalle {
  final int idActividad;
  final String actividadTitulo;
  final String actividadDescripcion;
  final int actividadOrden;
  final List<EvaluacionDetalle> evaluaciones;

  ActividadDetalle({required this.idActividad, required this.actividadTitulo, required this.actividadDescripcion, required this.actividadOrden, required this.evaluaciones});

  factory ActividadDetalle.fromJson(Map<String, dynamic> json) {
    return ActividadDetalle(
      idActividad: json['id_actividad'] ?? 0,
      actividadTitulo: json['actividad_titulo'] ?? '',
      actividadDescripcion: json['actividad_descripcion'] ?? '',
      actividadOrden: json['actividad_orden'] ?? 0,
      evaluaciones: (json['evaluaciones'] as List<dynamic>? ?? []).map((eval) => EvaluacionDetalle.fromJson(eval)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id_actividad': idActividad, 'actividad_titulo': actividadTitulo, 'actividad_descripcion': actividadDescripcion, 'actividad_orden': actividadOrden, 'evaluaciones': evaluaciones.map((eval) => eval.toJson()).toList()};
  }
}

class EvaluacionDetalle {
  final int idEvaluacion;
  final String evaluacionTitulo;
  final String evaluacionDescripcion;
  final String evaluacionTipo;
  final String evaluacionVinculo;
  final String evaluacionEvaluador;
  final VinculacionesCE? vinculacionesCe;
  final List<VinculacionSkills>? vinculacionesSkills;

  EvaluacionDetalle({
    required this.idEvaluacion,
    required this.evaluacionTitulo,
    required this.evaluacionDescripcion,
    required this.evaluacionTipo,
    required this.evaluacionVinculo,
    required this.evaluacionEvaluador,
    this.vinculacionesCe,
    this.vinculacionesSkills,
  });

  factory EvaluacionDetalle.fromJson(Map<String, dynamic> json) {
    return EvaluacionDetalle(
      idEvaluacion: json['id_evaluacion'] ?? 0,
      evaluacionTitulo: json['evaluacion_titulo'] ?? '',
      evaluacionDescripcion: json['evaluacion_descripcion'] ?? '',
      evaluacionTipo: json['evaluacion_tipo'] ?? '',
      evaluacionVinculo: json['evaluacion_vinculo'] ?? '',
      evaluacionEvaluador: json['evaluacion_evaluador'] ?? '',
      vinculacionesCe: json['vinculaciones_ce'] != null ? VinculacionesCE.fromJson(json['vinculaciones_ce']) : null,
      vinculacionesSkills: json['vinculaciones_skills'] != null ? (json['vinculaciones_skills'] as List<dynamic>).map((skill) => VinculacionSkills.fromJson(skill)).toList() : null,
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
      'vinculaciones_ce': vinculacionesCe?.toJson(),
      'vinculaciones_skills': vinculacionesSkills?.map((skill) => skill.toJson()).toList(),
    };
  }
}

class VinculacionesCE {
  final List<ResultadoAprendizajeDetalle> resultadosAprendizaje;

  VinculacionesCE({required this.resultadosAprendizaje});

  factory VinculacionesCE.fromJson(Map<String, dynamic> json) {
    return VinculacionesCE(resultadosAprendizaje: (json['resultados_aprendizaje'] as List<dynamic>? ?? []).map((ra) => ResultadoAprendizajeDetalle.fromJson(ra)).toList());
  }

  Map<String, dynamic> toJson() {
    return {'resultados_aprendizaje': resultadosAprendizaje.map((ra) => ra.toJson()).toList()};
  }
}

class ResultadoAprendizajeDetalle {
  final int idRa;
  final String raDescripcion;
  final int raOrden;
  final List<CriterioEvaluacionDetalle> criterios;

  ResultadoAprendizajeDetalle({required this.idRa, required this.raDescripcion, required this.raOrden, required this.criterios});

  factory ResultadoAprendizajeDetalle.fromJson(Map<String, dynamic> json) {
    return ResultadoAprendizajeDetalle(
      idRa: json['id_ra'] ?? 0,
      raDescripcion: json['ra_descripcion'] ?? '',
      raOrden: json['ra_orden'] ?? 0,
      criterios: (json['criterios'] as List<dynamic>? ?? []).map((criterio) => CriterioEvaluacionDetalle.fromJson(criterio)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id_ra': idRa, 'ra_descripcion': raDescripcion, 'ra_orden': raOrden, 'criterios': criterios.map((criterio) => criterio.toJson()).toList()};
  }
}

class CriterioEvaluacionDetalle {
  final int idCe;
  final String ceDescripcion;
  final int ceOrden;

  CriterioEvaluacionDetalle({required this.idCe, required this.ceDescripcion, required this.ceOrden});

  factory CriterioEvaluacionDetalle.fromJson(Map<String, dynamic> json) {
    return CriterioEvaluacionDetalle(idCe: json['id_ce'] ?? 0, ceDescripcion: json['ce_descripcion'] ?? '', ceOrden: json['ce_orden'] ?? 0);
  }

  Map<String, dynamic> toJson() {
    return {'id_ce': idCe, 'ce_descripcion': ceDescripcion, 'ce_orden': ceOrden};
  }
}

class VinculacionSkills {
  final int idCategoria;
  final String skCatNombre;
  final String skCatDescripcion;
  final List<SoftSkillItem> items;

  VinculacionSkills({required this.idCategoria, required this.skCatNombre, required this.skCatDescripcion, required this.items});

  factory VinculacionSkills.fromJson(Map<String, dynamic> json) {
    return VinculacionSkills(
      idCategoria: json['id_categoria'] ?? 0,
      skCatNombre: json['sk_cat_nombre'] ?? '',
      skCatDescripcion: json['sk_cat_descripcion'] ?? '',
      items: (json['items'] as List<dynamic>? ?? []).map((item) => SoftSkillItem.fromJson(item)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id_categoria': idCategoria, 'sk_cat_nombre': skCatNombre, 'sk_cat_descripcion': skCatDescripcion, 'items': items.map((item) => item.toJson()).toList()};
  }
}

class SoftSkillItem {
  final int idSoftskillsItems;
  final String skItemTitulo;
  final String skItemDescripcion;

  SoftSkillItem({required this.idSoftskillsItems, required this.skItemTitulo, required this.skItemDescripcion});

  factory SoftSkillItem.fromJson(Map<String, dynamic> json) {
    return SoftSkillItem(idSoftskillsItems: json['id_softskills_items'] ?? 0, skItemTitulo: json['sk_item_titulo'] ?? '', skItemDescripcion: json['sk_item_descripcion'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'id_softskills_items': idSoftskillsItems, 'sk_item_titulo': skItemTitulo, 'sk_item_descripcion': skItemDescripcion};
  }
}
