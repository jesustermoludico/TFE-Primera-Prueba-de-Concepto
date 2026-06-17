class CycleDetail {
  final String idCiclo;
  final String cfNombre;
  final String cfCodigoCiclo;
  final String cfNivel;
  final String cfDuracionHoras;
  final int cfCreditosEcts;
  final String cfIdFamilia;
  final String cfIdRama;
  final String cfCompetenciasTextoInicial;
  final String cfProspectivaDescripcion;
  final String cfFechaCreacion;
  final String cfFechaActualizacion;
  final String fpNombre;
  final String rcNombre;
  final List<CompetenciaCpps> competenciasCpps;
  final CualificacionesDetail cualificaciones;
  final List<ProspectivaDetail> prospectiva;
  final List<ObjetivoGeneralDetail> objetivosGenerales;
  final List<ModuloDetail> modulos;

  CycleDetail({
    required this.idCiclo,
    required this.cfNombre,
    required this.cfCodigoCiclo,
    required this.cfNivel,
    required this.cfDuracionHoras,
    required this.cfCreditosEcts,
    required this.cfIdFamilia,
    required this.cfIdRama,
    required this.cfCompetenciasTextoInicial,
    required this.cfProspectivaDescripcion,
    required this.cfFechaCreacion,
    required this.cfFechaActualizacion,
    required this.fpNombre,
    required this.rcNombre,
    required this.competenciasCpps,
    required this.cualificaciones,
    required this.prospectiva,
    required this.objetivosGenerales,
    required this.modulos,
  });

  factory CycleDetail.fromJson(Map<String, dynamic> json) {
    return CycleDetail(
      idCiclo: json['id_ciclo']?.toString() ?? '',
      cfNombre: json['cf_nombre']?.toString() ?? '',
      cfCodigoCiclo: json['cf_codigo_ciclo']?.toString() ?? '',
      cfNivel: json['cf_nivel']?.toString() ?? '',
      cfDuracionHoras: json['cf_duracion_horas']?.toString() ?? '',
      cfCreditosEcts: int.tryParse(json['cf_creditos_ects']?.toString() ?? '0') ?? 0,
      cfIdFamilia: json['cf_id_familia']?.toString() ?? '',
      cfIdRama: json['cf_id_rama']?.toString() ?? '',
      cfCompetenciasTextoInicial: json['cf_competencias_texto_inicial']?.toString() ?? '',
      cfProspectivaDescripcion: json['cf_prospectiva_descripcion']?.toString() ?? '',
      cfFechaCreacion: json['cf_fecha_creacion']?.toString() ?? '',
      cfFechaActualizacion: json['cf_fecha_actualizacion']?.toString() ?? '',
      fpNombre: json['fp_nombre']?.toString() ?? '',
      rcNombre: json['rc_nombre']?.toString() ?? '',
      competenciasCpps: (json['competencias_cpps'] as List<dynamic>? ?? [])
          .map((e) => CompetenciaCpps.fromJson(e as Map<String, dynamic>))
          .toList(),
      cualificaciones: CualificacionesDetail.fromJson(json['cualificaciones'] as Map<String, dynamic>? ?? {}),
      prospectiva: (json['prospectiva'] as List<dynamic>? ?? [])
          .map((e) => ProspectivaDetail.fromJson(e as Map<String, dynamic>))
          .toList(),
      objetivosGenerales: (json['objetivos_generales'] as List<dynamic>? ?? [])
          .map((e) => ObjetivoGeneralDetail.fromJson(e as Map<String, dynamic>))
          .toList(),
      modulos: (json['modulos'] as List<dynamic>? ?? [])
          .map((e) => ModuloDetail.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static List<CycleDetail> fromServerResponse(Map<String, dynamic> resp) {
    final data = resp['data'];
    if (resp['status'] == 'success' && data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(CycleDetail.fromJson)
          .toList();
    }
    return [];
  }
}

class CompetenciaCpps {
  final String idCompetencia;
  final String idCiclo;
  final String ccpsLetra;
  final String ccpsDescripcion;
  final String ccpsOrden;

  CompetenciaCpps({
    required this.idCompetencia,
    required this.idCiclo,
    required this.ccpsLetra,
    required this.ccpsDescripcion,
    required this.ccpsOrden,
  });

  factory CompetenciaCpps.fromJson(Map<String, dynamic> json) {
    return CompetenciaCpps(
      idCompetencia: json['id_competencia']?.toString() ?? '',
      idCiclo: json['id_ciclo']?.toString() ?? '',
      ccpsLetra: json['ccps_letra']?.toString() ?? '',
      ccpsDescripcion: json['ccps_descripcion']?.toString() ?? '',
      ccpsOrden: json['ccps_orden']?.toString() ?? '',
    );
  }
}

class CualificacionesDetail {
  final List<CualificacionDetail> completas;
  final List<CualificacionDetail> incompletas;

  CualificacionesDetail({
    required this.completas,
    required this.incompletas,
  });

  factory CualificacionesDetail.fromJson(Map<String, dynamic> json) {
    return CualificacionesDetail(
      completas: (json['completas'] as List<dynamic>? ?? [])
          .map((e) => CualificacionDetail.fromJson(e as Map<String, dynamic>))
          .toList(),
      incompletas: (json['incompletas'] as List<dynamic>? ?? [])
          .map((e) => CualificacionDetail.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class CualificacionDetail {
  final String idCualificacion;
  final String idCiclo;
  final String cualificacionTipo;
  final String cualificacionTituloCualificacion;
  final String cualificacionCodigo;
  final String cualificacionTituloAsociado;

  CualificacionDetail({
    required this.idCualificacion,
    required this.idCiclo,
    required this.cualificacionTipo,
    required this.cualificacionTituloCualificacion,
    required this.cualificacionCodigo,
    required this.cualificacionTituloAsociado,
  });

  factory CualificacionDetail.fromJson(Map<String, dynamic> json) {
    return CualificacionDetail(
      idCualificacion: json['id_cualificacion']?.toString() ?? '',
      idCiclo: json['id_ciclo']?.toString() ?? '',
      cualificacionTipo: json['cualificacion_tipo']?.toString() ?? '',
      cualificacionTituloCualificacion: json['cualificacion_titulo_cualificacion']?.toString() ?? '',
      cualificacionCodigo: json['cualificacion_codigo']?.toString() ?? '',
      cualificacionTituloAsociado: json['cualificacion_titulo_asociado']?.toString() ?? '',
    );
  }
}

class ProspectivaDetail {
  final String idProspectiva;
  final String idCiclo;
  final String prospectivaDescripcion;
  final String prospectivaOrden;

  ProspectivaDetail({
    required this.idProspectiva,
    required this.idCiclo,
    required this.prospectivaDescripcion,
    required this.prospectivaOrden,
  });

  factory ProspectivaDetail.fromJson(Map<String, dynamic> json) {
    return ProspectivaDetail(
      idProspectiva: json['id_prospectiva']?.toString() ?? '',
      idCiclo: json['id_ciclo']?.toString() ?? '',
      prospectivaDescripcion: json['prospectiva_descripcion']?.toString() ?? '',
      prospectivaOrden: json['prospectiva_orden']?.toString() ?? '',
    );
  }
}

class ObjetivoGeneralDetail {
  final String idObjetivoGeneral;
  final String idCiclo;
  final String ogDescripcion;
  final String ogOrden;

  ObjetivoGeneralDetail({
    required this.idObjetivoGeneral,
    required this.idCiclo,
    required this.ogDescripcion,
    required this.ogOrden,
  });

  factory ObjetivoGeneralDetail.fromJson(Map<String, dynamic> json) {
    return ObjetivoGeneralDetail(
      idObjetivoGeneral: json['id_objetivo_general']?.toString() ?? '',
      idCiclo: json['id_ciclo']?.toString() ?? '',
      ogDescripcion: json['og_descripcion']?.toString() ?? '',
      ogOrden: json['og_orden']?.toString() ?? '',
    );
  }
}

class ModuloDetail {
  final String moduloCicloPrincipal;
  final String idModulo;
  final String moduloTitulo;
  final String moduloDescripcion;
  final String moduloDuracionHoras;
  final String moduloCreditosEcts;
  final String moduloCodigoIdentificador;
  final String moduloOrientacionesPedagogicas;
  final String moduloFechaCreacion;
  final String moduloFechaActualizacion;

  ModuloDetail({
    required this.moduloCicloPrincipal,
    required this.idModulo,
    required this.moduloTitulo,
    required this.moduloDescripcion,
    required this.moduloDuracionHoras,
    required this.moduloCreditosEcts,
    required this.moduloCodigoIdentificador,
    required this.moduloOrientacionesPedagogicas,
    required this.moduloFechaCreacion,
    required this.moduloFechaActualizacion,
  });

  factory ModuloDetail.fromJson(Map<String, dynamic> json) {
    return ModuloDetail(
      moduloCicloPrincipal: json['modulo_ciclo_principal']?.toString() ?? '',
      idModulo: json['id_modulo']?.toString() ?? '',
      moduloTitulo: json['modulo_titulo']?.toString() ?? '',
      moduloDescripcion: json['modulo_descripcion']?.toString() ?? '',
      moduloDuracionHoras: json['modulo_duracion_horas']?.toString() ?? '',
      moduloCreditosEcts: json['modulo_creditos_ects']?.toString() ?? '',
      moduloCodigoIdentificador: json['modulo_codigo_identificador']?.toString() ?? '',
      moduloOrientacionesPedagogicas: json['modulo_orientaciones_pedagogicas']?.toString() ?? '',
      moduloFechaCreacion: json['modulo_fecha_creacion']?.toString() ?? '',
      moduloFechaActualizacion: json['modulo_fecha_actualizacion']?.toString() ?? '',
    );
  }
}