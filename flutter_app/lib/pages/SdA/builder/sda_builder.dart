import 'package:equatable/equatable.dart';

// ---
// PARTE 1: MODELOS DE "DATOS VIVOS" (Tu SdA)
// ---
// Esta es la "copia viva" de la SdA que el usuario está creando.
// Se irá actualizando progresivamente y tendrá los IDs de la base de datos.
// ---

class SdaBuilder extends Equatable {
  final int? idSda; // ID de la DB (se rellena con el guardado progresivo)
  final String idModulo;
  final String idCiclo;
  final String titulo;
  final String descripcion;

  // Campos que se rellenan después (requisito 1)
  final String? contextoJustificacion;
  final String? contextoVidaCotidiana;
  final String? centroInteres;
  final String? retoDesafio;
  final String? productoFinal;

  final List<SesionBuilderModel> sesiones;

  const SdaBuilder({
    this.idSda,
    required this.idModulo,
    required this.idCiclo,
    required this.titulo,
    required this.descripcion,
    this.contextoJustificacion,
    this.contextoVidaCotidiana,
    this.centroInteres,
    this.retoDesafio,
    this.productoFinal,
    this.sesiones = const [],
  });

  SdaBuilder copyWith({int? idSda, String? titulo, String? descripcion, String? contextoJustificacion, String? contextoVidaCotidiana, String? centroInteres, String? retoDesafio, String? productoFinal, List<SesionBuilderModel>? sesiones}) {
    return SdaBuilder(
      idSda: idSda ?? this.idSda,
      idModulo: idModulo,
      idCiclo: idCiclo,
      titulo: titulo ?? this.titulo,
      descripcion: descripcion ?? this.descripcion,
      contextoJustificacion: contextoJustificacion ?? this.contextoJustificacion,
      contextoVidaCotidiana: contextoVidaCotidiana ?? this.contextoVidaCotidiana,
      centroInteres: centroInteres ?? this.centroInteres,
      retoDesafio: retoDesafio ?? this.retoDesafio,
      productoFinal: productoFinal ?? this.productoFinal,
      sesiones: sesiones ?? this.sesiones,
    );
  }

  @override
  List<Object?> get props => [idSda, idModulo, idCiclo, titulo, descripcion, contextoJustificacion, contextoVidaCotidiana, centroInteres, retoDesafio, productoFinal, sesiones];
}

class SesionBuilderModel extends Equatable {
  final int? idSesion; // ID de la DB
  final int numeroSesion;
  final String titulo;
  final String objetivos;
  final String descripcion;
  final int duracionEstimada; // en minutos
  final List<ActividadBuilderModel> actividades;

  const SesionBuilderModel({this.idSesion, required this.numeroSesion, required this.titulo, required this.objetivos, required this.descripcion, required this.duracionEstimada, this.actividades = const []});

  SesionBuilderModel copyWith({int? idSesion, String? titulo, String? objetivos, String? descripcion, int? duracionEstimada, List<ActividadBuilderModel>? actividades}) {
    return SesionBuilderModel(
      idSesion: idSesion ?? this.idSesion,
      numeroSesion: numeroSesion,
      titulo: titulo ?? this.titulo,
      objetivos: objetivos ?? this.objetivos,
      descripcion: descripcion ?? this.descripcion,
      duracionEstimada: duracionEstimada ?? this.duracionEstimada,
      actividades: actividades ?? this.actividades,
    );
  }

  @override
  List<Object?> get props => [idSesion, numeroSesion, titulo, objetivos, descripcion, duracionEstimada, actividades];
}

class ActividadBuilderModel extends Equatable {
  final int? idActividad; // ID de la DB
  final String titulo;
  final String descripcion;
  final List<EvaluacionBuilderModel> evaluaciones;

  // --- VINCULACIONES CURRICULARES (Requisito 3) ---
  final List<CriterioEvaluacionBuilderModel> criteriosEvaluacion;
  final List<ElementoBloqueBuilderModel> contenidos;
  final List<ObjetivoGeneralBuilderModel> objetivosGenerales;
  final List<CompetenciaCppsBuilderModel> competencias;
  final List<MetodologiaBuilderModel> metodologias;
  final List<SoftSkillItemBuilderModel> softSkills;
  final List<OdsMetaBuilderModel> odsMetas;
  final List<RetoXXIBuilderModel> retos;

  const ActividadBuilderModel({
    this.idActividad,
    required this.titulo,
    required this.descripcion,
    this.evaluaciones = const [],
    this.criteriosEvaluacion = const [],
    this.contenidos = const [],
    this.objetivosGenerales = const [],
    this.competencias = const [],
    this.metodologias = const [],
    this.softSkills = const [],
    this.odsMetas = const [],
    this.retos = const [],
  });

  // ... (copyWith no es esencial para el builder, pero sí para un state manager tipo BLoC/Riverpod)
  // ... (Lo omitimos por brevedad, pero en un caso real se añadiría)

  @override
  List<Object?> get props => [idActividad, titulo, descripcion, evaluaciones, criteriosEvaluacion, contenidos, objetivosGenerales, competencias, metodologias, softSkills, odsMetas, retos];
}

class EvaluacionBuilderModel extends Equatable {
  final int? idEvaluacion; // ID de la DB
  final String titulo;
  final String descripcion; // La "pregunta"
  final String tipo; // 'lista_control' o 'lista_valoracion'
  final String vinculo; // 'ce' o 'skills'
  final String evaluador; // 'profesor', 'alumno', 'coevaluacion'

  // --- VINCULACIONES DE EVALUACIÓN (Requisito 4) ---
  final List<CriterioEvaluacionBuilderModel> criteriosEvaluacion;
  final List<SoftSkillItemBuilderModel> softSkills;

  const EvaluacionBuilderModel({this.idEvaluacion, required this.titulo, required this.descripcion, required this.tipo, required this.vinculo, required this.evaluador, this.criteriosEvaluacion = const [], this.softSkills = const []});

  @override
  List<Object?> get props => [idEvaluacion, titulo, descripcion, tipo, vinculo, evaluador, criteriosEvaluacion, softSkills];
}

// ---
// PARTE 2: MODELOS DE "CONTEXTO" (Datos del Módulo)
// ---
// Parsean el JSON `moduleData` una sola vez y lo convierten
// en objetos fuertemente tipados.
// ---

// --- MODELOS DE CONTEXTO (Simplificados) ---
// (En una app real, estos estarían en sus propios archivos en /models)
// He creado un set mínimo basado en tu DB para que el builder funcione.

class InformacionModuloBuilderModel extends Equatable {
  final int idModulo;
  final String moduloTitulo;
  final String? moduloOrientacionesPedagogicas;

  const InformacionModuloBuilderModel({required this.idModulo, required this.moduloTitulo, this.moduloOrientacionesPedagogicas});

  factory InformacionModuloBuilderModel.fromJson(Map<String, dynamic> json) {
    return InformacionModuloBuilderModel(idModulo: json['id_modulo'], moduloTitulo: json['modulo_titulo'], moduloOrientacionesPedagogicas: json['modulo_orientaciones_pedagogicas']);
  }

  @override
  List<Object?> get props => [idModulo, moduloTitulo, moduloOrientacionesPedagogicas];
}

class InformacionCicloBuilderModel extends Equatable {
  final int idCiclo;
  final String cfNombre;
  final String? cfProspectivaDescripcion;

  const InformacionCicloBuilderModel({required this.idCiclo, required this.cfNombre, this.cfProspectivaDescripcion});

  factory InformacionCicloBuilderModel.fromJson(Map<String, dynamic> json) {
    return InformacionCicloBuilderModel(idCiclo: json['id_ciclo'], cfNombre: json['cf_nombre'], cfProspectivaDescripcion: json['cf_prospectiva_descripcion']);
  }

  @override
  List<Object?> get props => [idCiclo, cfNombre, cfProspectivaDescripcion];
}

class ResultadoAprendizajeBuilderModel extends Equatable {
  final int idRa;
  final String raDescripcion;
  final List<CriterioEvaluacionBuilderModel> criteriosEvaluacion;

  const ResultadoAprendizajeBuilderModel({required this.idRa, required this.raDescripcion, this.criteriosEvaluacion = const []});

  factory ResultadoAprendizajeBuilderModel.fromJson(Map<String, dynamic> json) {
    return ResultadoAprendizajeBuilderModel(idRa: json['id_ra'], raDescripcion: json['ra_descripcion'], criteriosEvaluacion: (json['criterios_evaluacion'] as List? ?? []).map((ce) => CriterioEvaluacionBuilderModel.fromJson(ce)).toList());
  }

  @override
  List<Object?> get props => [idRa, raDescripcion, criteriosEvaluacion];
}

class CriterioEvaluacionBuilderModel extends Equatable {
  final int idCe;
  final String ceDescripcion;

  const CriterioEvaluacionBuilderModel({required this.idCe, required this.ceDescripcion});

  factory CriterioEvaluacionBuilderModel.fromJson(Map<String, dynamic> json) {
    return CriterioEvaluacionBuilderModel(idCe: json['id_ce'], ceDescripcion: json['ce_descripcion']);
  }

  @override
  List<Object?> get props => [idCe, ceDescripcion];
}

class BloqueContenidoBuilderModel extends Equatable {
  final int idBloque;
  final String contenidoTitulo;
  final List<ElementoBloqueBuilderModel> elementosBloque;

  const BloqueContenidoBuilderModel({required this.idBloque, required this.contenidoTitulo, this.elementosBloque = const []});

  factory BloqueContenidoBuilderModel.fromJson(Map<String, dynamic> json) {
    return BloqueContenidoBuilderModel(idBloque: json['id_bloque'], contenidoTitulo: json['contenido_titulo'], elementosBloque: (json['elementos_bloque'] as List? ?? []).map((el) => ElementoBloqueBuilderModel.fromJson(el)).toList());
  }

  @override
  List<Object?> get props => [idBloque, contenidoTitulo, elementosBloque];
}

class ElementoBloqueBuilderModel extends Equatable {
  final int idElemento;
  final String elementoContenidosDescripcion;

  const ElementoBloqueBuilderModel({required this.idElemento, required this.elementoContenidosDescripcion});

  factory ElementoBloqueBuilderModel.fromJson(Map<String, dynamic> json) {
    return ElementoBloqueBuilderModel(idElemento: json['id_elemento'], elementoContenidosDescripcion: json['elemento_contenidos_descripcion']);
  }

  @override
  List<Object?> get props => [idElemento, elementoContenidosDescripcion];
}

class ObjetivoGeneralBuilderModel extends Equatable {
  final int idObjetivoGeneral;
  final String ogDescripcion;

  const ObjetivoGeneralBuilderModel({required this.idObjetivoGeneral, required this.ogDescripcion});

  factory ObjetivoGeneralBuilderModel.fromJson(Map<String, dynamic> json) {
    return ObjetivoGeneralBuilderModel(idObjetivoGeneral: json['id_objetivo_general'], ogDescripcion: json['og_descripcion']);
  }

  @override
  List<Object?> get props => [idObjetivoGeneral, ogDescripcion];
}

class CompetenciaCppsBuilderModel extends Equatable {
  final int idCompetencia;
  final String ccpsLetra;
  final String ccpsDescripcion;

  const CompetenciaCppsBuilderModel({required this.idCompetencia, required this.ccpsLetra, required this.ccpsDescripcion});

  factory CompetenciaCppsBuilderModel.fromJson(Map<String, dynamic> json) {
    return CompetenciaCppsBuilderModel(idCompetencia: json['id_competencia'], ccpsLetra: json['ccps_letra'], ccpsDescripcion: json['ccps_descripcion']);
  }

  @override
  List<Object?> get props => [idCompetencia, ccpsLetra, ccpsDescripcion];
}

class MetodologiaBuilderModel extends Equatable {
  final int idMetodologia;
  final String metodologiaTitulo;
  final String metodologiaDescripcion;

  const MetodologiaBuilderModel({required this.idMetodologia, required this.metodologiaTitulo, required this.metodologiaDescripcion});

  factory MetodologiaBuilderModel.fromJson(Map<String, dynamic> json) {
    return MetodologiaBuilderModel(idMetodologia: json['id_metodologia'], metodologiaTitulo: json['metodologia_titulo'], metodologiaDescripcion: json['metodologia_descripcion']);
  }

  @override
  List<Object?> get props => [idMetodologia, metodologiaTitulo, metodologiaDescripcion];
}

class SoftSkillCategoriaBuilderModel extends Equatable {
  final int idCategoria;
  final String skCatNombre;
  final List<SoftSkillItemBuilderModel> softskillsItems;

  const SoftSkillCategoriaBuilderModel({required this.idCategoria, required this.skCatNombre, this.softskillsItems = const []});

  factory SoftSkillCategoriaBuilderModel.fromJson(Map<String, dynamic> json) {
    return SoftSkillCategoriaBuilderModel(idCategoria: json['id_categoria'], skCatNombre: json['sk_cat_nombre'], softskillsItems: (json['softskills_items'] as List? ?? []).map((item) => SoftSkillItemBuilderModel.fromJson(item)).toList());
  }

  @override
  List<Object?> get props => [idCategoria, skCatNombre, softskillsItems];
}

class SoftSkillItemBuilderModel extends Equatable {
  final int idSoftskillsItems;
  final String skItemTitulo;
  final String skItemDescripcion;

  const SoftSkillItemBuilderModel({required this.idSoftskillsItems, required this.skItemTitulo, required this.skItemDescripcion});

  factory SoftSkillItemBuilderModel.fromJson(Map<String, dynamic> json) {
    return SoftSkillItemBuilderModel(idSoftskillsItems: json['id_softskills_items'], skItemTitulo: json['sk_item_titulo'], skItemDescripcion: json['sk_item_descripcion']);
  }

  @override
  List<Object?> get props => [idSoftskillsItems, skItemTitulo, skItemDescripcion];
}

class OdsBuuilderModel extends Equatable {
  final int idOds;
  final String odsCodigo;
  final String odsTitulo;
  final List<OdsMetaBuilderModel> metas;

  const OdsBuuilderModel({required this.idOds, required this.odsCodigo, required this.odsTitulo, this.metas = const []});

  factory OdsBuuilderModel.fromJson(Map<String, dynamic> json) {
    return OdsBuuilderModel(idOds: json['id_ods'], odsCodigo: json['ods_codigo'], odsTitulo: json['ods_titulo'], metas: (json['metas'] as List? ?? []).map((meta) => OdsMetaBuilderModel.fromJson(meta)).toList());
  }

  @override
  List<Object?> get props => [idOds, odsCodigo, odsTitulo, metas];
}

class OdsMetaBuilderModel extends Equatable {
  final int idMeta;
  final String metaCodigo;
  final String metaDescripcion;

  const OdsMetaBuilderModel({required this.idMeta, required this.metaCodigo, required this.metaDescripcion});

  factory OdsMetaBuilderModel.fromJson(Map<String, dynamic> json) {
    return OdsMetaBuilderModel(idMeta: json['id_meta'], metaCodigo: json['meta_codigo'], metaDescripcion: json['meta_descripcion']);
  }

  @override
  List<Object?> get props => [idMeta, metaCodigo, metaDescripcion];
}

class RetoXXIBuilderModel extends Equatable {
  final int idReto;
  final String retoTitulo;
  final String retoDescripcion;

  const RetoXXIBuilderModel({required this.idReto, required this.retoTitulo, required this.retoDescripcion});

  factory RetoXXIBuilderModel.fromJson(Map<String, dynamic> json) {
    return RetoXXIBuilderModel(idReto: json['id_reto'], retoTitulo: json['reto_titulo'], retoDescripcion: json['reto_descripcion']);
  }

  @override
  List<Object?> get props => [idReto, retoTitulo, retoDescripcion];
}

///
/// Objeto principal que parsea TODOS los datos del módulo.
///
class ModuloCompletoBuilderModel extends Equatable {
  final InformacionModuloBuilderModel informacionModulo;
  final InformacionCicloBuilderModel informacionCiclo;
  final String? orientacionesPedagogicas;

  final List<ResultadoAprendizajeBuilderModel> grupoRaConSusCe;
  final List<BloqueContenidoBuilderModel> bloquesContenidos;
  final List<ObjetivoGeneralBuilderModel> objetivosGeneralesDelCiclo;
  final List<CompetenciaCppsBuilderModel> competenciasProfesionalesPersonalesSocialesDelCiclo;
  final List<MetodologiaBuilderModel> metodologias;
  final List<SoftSkillCategoriaBuilderModel> softskills;
  final List<OdsBuuilderModel> ods;
  final List<RetoXXIBuilderModel> retosSigloXxi;

  const ModuloCompletoBuilderModel({
    required this.informacionModulo,
    required this.informacionCiclo,
    this.orientacionesPedagogicas,
    this.grupoRaConSusCe = const [],
    this.bloquesContenidos = const [],
    this.objetivosGeneralesDelCiclo = const [],
    this.competenciasProfesionalesPersonalesSocialesDelCiclo = const [],
    this.metodologias = const [],
    this.softskills = const [],
    this.ods = const [],
    this.retosSigloXxi = const [],
  });

  factory ModuloCompletoBuilderModel.fromJson(Map<String, dynamic> json) {
    return ModuloCompletoBuilderModel(
      informacionModulo: InformacionModuloBuilderModel.fromJson(json['informacion_modulo']),
      informacionCiclo: InformacionCicloBuilderModel.fromJson(json['informacion_ciclo']),
      orientacionesPedagogicas: json['orientaciones_pedagogicas'],

      grupoRaConSusCe: (json['grupo_ra_con_sus_ce'] as List? ?? []).map((ra) => ResultadoAprendizajeBuilderModel.fromJson(ra)).toList(),

      bloquesContenidos: (json['bloques_contenidos'] as List? ?? []).map((b) => BloqueContenidoBuilderModel.fromJson(b)).toList(),

      objetivosGeneralesDelCiclo: (json['objetivos_generales_del_ciclo'] as List? ?? []).map((og) => ObjetivoGeneralBuilderModel.fromJson(og)).toList(),

      competenciasProfesionalesPersonalesSocialesDelCiclo: (json['competencias_profesionales_personales_sociales_del_ciclo'] as List? ?? []).map((cpps) => CompetenciaCppsBuilderModel.fromJson(cpps)).toList(),

      metodologias: (json['metodologias'] as List? ?? []).map((m) => MetodologiaBuilderModel.fromJson(m)).toList(),

      softskills: (json['softskills'] as List? ?? []).map((sk) => SoftSkillCategoriaBuilderModel.fromJson(sk)).toList(),

      ods: (json['ods'] as List? ?? []).map((o) => OdsBuuilderModel.fromJson(o)).toList(),

      retosSigloXxi: (json['retos_siglo_xxi'] as List? ?? []).map((r) => RetoXXIBuilderModel.fromJson(r)).toList(),
    );
  }

  @override
  List<Object?> get props => [
    informacionModulo,
    informacionCiclo,
    orientacionesPedagogicas,
    grupoRaConSusCe,
    bloquesContenidos,
    objetivosGeneralesDelCiclo,
    competenciasProfesionalesPersonalesSocialesDelCiclo,
    metodologias,
    softskills,
    ods,
    retosSigloXxi,
  ];
}

// ---
// PARTE 3: El SdABuilder REFACTORIZADO
// ---
// Ahora solo gestiona el objeto SdaBuilder (vivo) y el ModuloCompletoBuilderModel (contexto).
// ---

class SdABuilder {
  SdaBuilder? _sda; // La "copia viva" de la SdA
  ModuloCompletoBuilderModel? _moduleData; // Los datos de contexto (RAs, CEs, etc. disponibles)

  // Getters para acceder a los datos
  SdaBuilder? get sda => _sda;
  ModuloCompletoBuilderModel? get moduleData => _moduleData;

  /// Inicia el builder, parseando los datos del módulo.
  /// Se llama 1 sola vez al entrar en SdAPage.
  void initialize(Map<String, dynamic> moduleDataJson) {
    _moduleData = ModuloCompletoBuilderModel.fromJson(moduleDataJson);
    _sda = null;
  }

  /// Crea la instancia inicial de la SdA.
  /// Se llama en SdAPage al pulsar "Siguiente".
  void crearNuevaSda({required String idModulo, required String idCiclo, required String titulo, required String descripcion}) {
    _sda = SdaBuilder(idModulo: idModulo, idCiclo: idCiclo, titulo: titulo, descripcion: descripcion);
  }

  /// Actualiza el ID de la SdA después del guardado progresivo.
  void actualizarIdSda(int idSda) {
    if (_sda == null) return;
    _sda = _sda!.copyWith(idSda: idSda);
  }

  /// Actualiza los campos de texto opcionales de la SdA.
  void actualizarCamposSda({String? contextoJustificacion, String? contextoVidaCotidiana, String? centroInteres, String? retoDesafio, String? productoFinal}) {
    if (_sda == null) return;
    _sda = _sda!.copyWith(contextoJustificacion: contextoJustificacion, contextoVidaCotidiana: contextoVidaCotidiana, centroInteres: centroInteres, retoDesafio: retoDesafio, productoFinal: productoFinal);
  }

  // --- GESTIÓN DE SESIONES ---

  /// Añade una nueva sesión (con ID de la DB) a la SdA.
  void addSesion(SesionBuilderModel sesion) {
    if (_sda == null) return;
    final sesiones = List<SesionBuilderModel>.from(_sda!.sesiones)..add(sesion);
    _sda = _sda!.copyWith(sesiones: sesiones);
  }

  /// Actualiza una sesión existente (ej. al cambiar su título).
  void updateSesion(SesionBuilderModel sesionActualizada) {
    if (_sda == null) return;
    final sesiones = _sda!.sesiones.map((s) {
      return s.numeroSesion == sesionActualizada.numeroSesion ? sesionActualizada : s;
    }).toList();
    _sda = _sda!.copyWith(sesiones: sesiones);
  }

  /// Reemplaza todas las sesiones (útil después de "Distribuir en Sesiones" de GPT).
  void setSesiones(List<SesionBuilderModel> nuevasSesiones) {
    if (_sda == null) return;
    _sda = _sda!.copyWith(sesiones: nuevasSesiones);
  }

  SesionBuilderModel? getSesion(int numeroSesion) {
    return _sda?.sesiones.firstWhere((s) => s.numeroSesion == numeroSesion);
  }

  // --- GESTIÓN DE ACTIVIDADES ---
  // (Y así sucesivamente para ActividadBuilderModel y EvaluacionBuilderModel)
  // ... (puedes añadir métodos para addActividad, updateActividad, etc.) ...
  // ... (y métodos para vincular/desvincular elementos a actividades) ...

  /// Resetea el builder a su estado inicial.
  void reset() {
    _sda = null;
    _moduleData = null;
  }
}

// ---
// PARTE 4: El Singleton Manager
// ---
// Sigue siendo útil para mantener la instancia global.
// ---

class SdABuilderManager {
  static final SdABuilderManager _instance = SdABuilderManager._internal();
  factory SdABuilderManager() => _instance;
  SdABuilderManager._internal();

  final SdABuilder _builder = SdABuilder();

  /// El builder principal.
  SdABuilder get builder => _builder;

  /// Acceso directo a la "copia viva" de la SdA.
  SdaBuilder? get sda => _builder.sda;

  /// Acceso directo a los datos de contexto del módulo.
  ModuloCompletoBuilderModel? get moduleData => _builder.moduleData;

  /// Resetea el builder.
  void reset() {
    _builder.reset();
  }
}
