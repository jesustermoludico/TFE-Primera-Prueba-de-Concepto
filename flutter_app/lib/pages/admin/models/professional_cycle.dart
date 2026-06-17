class CompetenciaCpps {
  final int? idCompetencia;
  final int idCiclo;
  final String letra;
  final String descripcion;
  final int? orden;

  CompetenciaCpps({
    this.idCompetencia,
    required this.idCiclo,
    required this.letra,
    required this.descripcion,
    this.orden,
  });

  CompetenciaCpps copyWith({
    int? idCompetencia,
    int? idCiclo,
    String? letra,
    String? descripcion,
    int? orden,
  }) {
    return CompetenciaCpps(
      idCompetencia: idCompetencia ?? this.idCompetencia,
      idCiclo: idCiclo ?? this.idCiclo,
      letra: letra ?? this.letra,
      descripcion: descripcion ?? this.descripcion,
      orden: orden ?? this.orden,
    );
  }

  Map<String, dynamic> toJson({bool includeId = false}) {
    final json = <String, dynamic>{
      'id_ciclo': idCiclo,
      'ccps_letra': letra,
      'ccps_descripcion': descripcion,
      'ccps_orden': orden,
    };

    if (includeId && idCompetencia != null) {
      json['id_competencia'] = idCompetencia;
    }

    return json;
  }

  factory CompetenciaCpps.fromJson(Map<String, dynamic> json) {
    return CompetenciaCpps(
      idCompetencia: json['id_competencia'],
      idCiclo: json['id_ciclo'] ?? 0,
      letra: json['ccps_letra'] ?? '',
      descripcion: json['ccps_descripcion'] ?? '',
      orden: json['ccps_orden'],
    );
  }
}

class Cualificacion {
  final int? idCualificacion;
  final int idCiclo;
  final String tipo; // 'completa' o 'incompleta'
  final String tituloCualificacion;
  final String? codigo;
  final String? tituloAsociado;

  Cualificacion({
    this.idCualificacion,
    required this.idCiclo,
    required this.tipo,
    required this.tituloCualificacion,
    this.codigo,
    this.tituloAsociado,
  });

  Cualificacion copyWith({
    int? idCualificacion,
    int? idCiclo,
    String? tipo,
    String? tituloCualificacion,
    String? codigo,
    String? tituloAsociado,
  }) {
    return Cualificacion(
      idCualificacion: idCualificacion ?? this.idCualificacion,
      idCiclo: idCiclo ?? this.idCiclo,
      tipo: tipo ?? this.tipo,
      tituloCualificacion: tituloCualificacion ?? this.tituloCualificacion,
      codigo: codigo ?? this.codigo,
      tituloAsociado: tituloAsociado ?? this.tituloAsociado,
    );
  }

  Map<String, dynamic> toJson({bool includeId = false}) {
    final json = <String, dynamic>{
      'id_ciclo': idCiclo,
      'cualificacion_tipo': tipo,
      'cualificacion_titulo_cualificacion': tituloCualificacion,
      'cualificacion_codigo': codigo,
      'cualificacion_titulo_asociado': tituloAsociado,
    };

    if (includeId && idCualificacion != null) {
      json['id_cualificacion'] = idCualificacion;
    }

    return json;
  }

  factory Cualificacion.fromJson(Map<String, dynamic> json) {
    return Cualificacion(
      idCualificacion: json['id_cualificacion'],
      idCiclo: json['id_ciclo'] ?? 0,
      tipo: json['cualificacion_tipo'] ?? 'completa',
      tituloCualificacion: json['cualificacion_titulo_cualificacion'] ?? '',
      codigo: json['cualificacion_codigo'],
      tituloAsociado: json['cualificacion_titulo_asociado'],
    );
  }
}

class Prospectiva {
  final int? idProspectiva;
  final int idCiclo;
  final String descripcion;
  final int? orden;

  Prospectiva({
    this.idProspectiva,
    required this.idCiclo,
    required this.descripcion,
    this.orden,
  });

  Prospectiva copyWith({
    int? idProspectiva,
    int? idCiclo,
    String? descripcion,
    int? orden,
  }) {
    return Prospectiva(
      idProspectiva: idProspectiva ?? this.idProspectiva,
      idCiclo: idCiclo ?? this.idCiclo,
      descripcion: descripcion ?? this.descripcion,
      orden: orden ?? this.orden,
    );
  }

  Map<String, dynamic> toJson({bool includeId = false}) {
    final json = <String, dynamic>{
      'id_ciclo': idCiclo,
      'prospectiva_descripcion': descripcion,
      'prospectiva_orden': orden,
    };

    if (includeId && idProspectiva != null) {
      json['id_prospectiva'] = idProspectiva;
    }

    return json;
  }

  factory Prospectiva.fromJson(Map<String, dynamic> json) {
    return Prospectiva(
      idProspectiva: json['id_prospectiva'],
      idCiclo: json['id_ciclo'] ?? 0,
      descripcion: json['prospectiva_descripcion'] ?? '',
      orden: json['prospectiva_orden'],
    );
  }
}

class ObjetivoGeneral {
  final int? idObjetivoGeneral;
  final int idCiclo;
  final String descripcion;
  final int? orden;

  ObjetivoGeneral({
    this.idObjetivoGeneral,
    required this.idCiclo,
    required this.descripcion,
    this.orden,
  });

  ObjetivoGeneral copyWith({
    int? idObjetivoGeneral,
    int? idCiclo,
    String? descripcion,
    int? orden,
  }) {
    return ObjetivoGeneral(
      idObjetivoGeneral: idObjetivoGeneral ?? this.idObjetivoGeneral,
      idCiclo: idCiclo ?? this.idCiclo,
      descripcion: descripcion ?? this.descripcion,
      orden: orden ?? this.orden,
    );
  }

  Map<String, dynamic> toJson({bool includeId = false}) {
    final json = <String, dynamic>{
      'id_ciclo': idCiclo,
      'og_descripcion': descripcion,
      'og_orden': orden,
    };

    if (includeId && idObjetivoGeneral != null) {
      json['id_objetivo_general'] = idObjetivoGeneral;
    }

    return json;
  }

  factory ObjetivoGeneral.fromJson(Map<String, dynamic> json) {
    return ObjetivoGeneral(
      idObjetivoGeneral: json['id_objetivo_general'],
      idCiclo: json['id_ciclo'] ?? 0,
      descripcion: json['og_descripcion'] ?? '',
      orden: json['og_orden'],
    );
  }
}

enum CycleLevel {
  gradoBasico('Grado Básico'),
  gradoMedio('Grado Medio'),
  gradoSuperior('Grado Superior');

  const CycleLevel(this.displayName);
  final String displayName;
}

class ProfessionalFamilies {
  final int idFamilia;
  final String nombre;
  final String? codigo;

  const ProfessionalFamilies({
    required this.idFamilia,
    required this.nombre,
    this.codigo,
  });

  static const List<ProfessionalFamilies> values = [
    ProfessionalFamilies(idFamilia: 1, nombre: 'Informática y Comunicaciones', codigo: 'IFC'),
    ProfessionalFamilies(idFamilia: 2, nombre: 'Administración y Gestión', codigo: 'ADG'),
    ProfessionalFamilies(idFamilia: 3, nombre: 'Comercio y Marketing', codigo: 'COM'),
    ProfessionalFamilies(idFamilia: 4, nombre: 'Electricidad y Electrónica', codigo: 'ELE'),
    ProfessionalFamilies(idFamilia: 5, nombre: 'Fabricación Mecánica', codigo: 'FME'),
    ProfessionalFamilies(idFamilia: 6, nombre: 'Instalación y Mantenimiento', codigo: 'IMA'),
    ProfessionalFamilies(idFamilia: 7, nombre: 'Transporte y Mantenimiento de Vehículos', codigo: 'TMV'),
    ProfessionalFamilies(idFamilia: 8, nombre: 'Edificación y Obra Civil', codigo: 'EOC'),
    ProfessionalFamilies(idFamilia: 9, nombre: 'Madera, Mueble y Corcho', codigo: 'MAM'),
    ProfessionalFamilies(idFamilia: 10, nombre: 'Textil, Confección y Piel', codigo: 'TCP'),
    ProfessionalFamilies(idFamilia: 11, nombre: 'Química', codigo: 'QUI'),
    ProfessionalFamilies(idFamilia: 12, nombre: 'Imagen Personal', codigo: 'IMP'),
    ProfessionalFamilies(idFamilia: 13, nombre: 'Sanidad', codigo: 'SAN'),
    ProfessionalFamilies(idFamilia: 14, nombre: 'Seguridad y Medio Ambiente', codigo: 'SEA'),
    ProfessionalFamilies(idFamilia: 15, nombre: 'Servicios Socioculturales y a la Comunidad', codigo: 'SSC'),
    ProfessionalFamilies(idFamilia: 16, nombre: 'Hostelería y Turismo', codigo: 'HOT'),
    ProfessionalFamilies(idFamilia: 17, nombre: 'Actividades Físicas y Deportivas', codigo: 'AFD'),
    ProfessionalFamilies(idFamilia: 18, nombre: 'Artes Gráficas', codigo: 'ARG'),
    ProfessionalFamilies(idFamilia: 19, nombre: 'Imagen y Sonido', codigo: 'IMS'),
    ProfessionalFamilies(idFamilia: 20, nombre: 'Industrias Alimentarias', codigo: 'INA'),
    ProfessionalFamilies(idFamilia: 21, nombre: 'Agraria', codigo: 'AGA'),
    ProfessionalFamilies(idFamilia: 22, nombre: 'Marítimo-Pesquera', codigo: 'MAP'),
    ProfessionalFamilies(idFamilia: 23, nombre: 'Industrias Extractivas', codigo: 'IEX'),
    ProfessionalFamilies(idFamilia: 24, nombre: 'Energía y Agua', codigo: 'ENA'),
    ProfessionalFamilies(idFamilia: 25, nombre: 'Vidrio y Cerámica', codigo: 'VIC'),
  ];

  Map<String, dynamic> toJson() {
    return {
      'id_familia': idFamilia,
      'fp_nombre': nombre,
      'fp_codigo': codigo,
    };
  }

  factory ProfessionalFamilies.fromJson(Map<String, dynamic> json) {
    return ProfessionalFamilies(
      idFamilia: json['id_familia'] ?? 0,
      nombre: json['fp_nombre'] ?? '',
      codigo: json['fp_codigo'],
    );
  }

  static ProfessionalFamilies? getById(int id) {
    try {
      return values.firstWhere((family) => family.idFamilia == id);
    } catch (e) {
      return null;
    }
  }

  static ProfessionalFamilies? getByName(String name) {
    try {
      return values.firstWhere((family) => family.nombre == name);
    } catch (e) {
      return null;
    }
  }
}

class KnowledgeBranches {
  final int idRama;
  final String nombre;
  final String? codigo;

  const KnowledgeBranches({
    required this.idRama,
    required this.nombre,
    this.codigo,
  });

  static const List<KnowledgeBranches> values = [
    KnowledgeBranches(idRama: 1, nombre: 'Ciencia. Ingeniería y Arquitectura', codigo: 'CIA'),
    KnowledgeBranches(idRama: 2, nombre: 'Artes y Humanidades', codigo: 'AH'),
    KnowledgeBranches(idRama: 3, nombre: 'Ciencias Sociales y Jurídicas', codigo: 'CSJ'),
    KnowledgeBranches(idRama: 4, nombre: 'Ciencias de la Salud', codigo: 'CS'),
    KnowledgeBranches(idRama: 5, nombre: 'Ciencias', codigo: 'C'),
  ];

  Map<String, dynamic> toJson() {
    return {
      'id_rama': idRama,
      'rc_nombre': nombre,
      'rc_codigo': codigo,
    };
  }

  factory KnowledgeBranches.fromJson(Map<String, dynamic> json) {
    return KnowledgeBranches(
      idRama: json['id_rama'] ?? 0,
      nombre: json['rc_nombre'] ?? '',
      codigo: json['rc_codigo'],
    );
  }

  static KnowledgeBranches? getById(int id) {
    try {
      return values.firstWhere((branch) => branch.idRama == id);
    } catch (e) {
      return null;
    }
  }

  static KnowledgeBranches? getByName(String name) {
    try {
      return values.firstWhere((branch) => branch.nombre == name);
    } catch (e) {
      return null;
    }
  }
}

class ProfessionalCycle {
  final String id;
  final String title;
  final String? codigo;
  final CycleLevel level;
  final int duration;
  final double? ectsCredits;
  final int cfIdFamilia;
  final int cfIdRama;
  final String? competenciasTextoInicial;
  final List<CompetenciaCpps> competenciasCpps;
  final List<Cualificacion> cualificaciones;
  final List<Prospectiva> prospectivas;
  final List<ObjetivoGeneral> objetivosGenerales;
  final String? prospectivaDescripcion;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Getter methods for backward compatibility
  String get professionalFamily {
    final family = ProfessionalFamilies.getById(cfIdFamilia);
    return family?.nombre ?? 'Informática y Comunicaciones';
  }

  String get knowledgeBranch {
    final branch = KnowledgeBranches.getById(cfIdRama);
    return branch?.nombre ?? 'Ciencia. Ingeniería y Arquitectura';
  }

  int get ectsCreditsEquivalence => ectsCredits?.round() ?? 120;

  List<String> get professionalPersonalSocialCompetencies {
    return competenciasCpps.map((c) => c.descripcion).toList();
  }

  List<String> get generalObjectives {
    return objetivosGenerales.map((o) => o.descripcion).toList();
  }

  ProfessionalCycle({
    required this.id,
    required this.title,
    this.codigo,
    this.level = CycleLevel.gradoSuperior,
    this.duration = 2000,
    this.ectsCredits,
    this.cfIdFamilia = 1,
    this.cfIdRama = 1,
    this.competenciasTextoInicial,
    this.competenciasCpps = const [],
    this.cualificaciones = const [],
    this.prospectivas = const [],
    this.objetivosGenerales = const [],
    this.prospectivaDescripcion,
    required this.createdAt,
    required this.updatedAt,
  });

  ProfessionalCycle copyWith({
    String? id,
    String? title,
    String? codigo,
    CycleLevel? level,
    int? duration,
    double? ectsCredits,
    int? cfIdFamilia,
    int? cfIdRama,
    String? competenciasTextoInicial,
    List<CompetenciaCpps>? competenciasCpps,
    List<Cualificacion>? cualificaciones,
    List<Prospectiva>? prospectivas,
    List<ObjetivoGeneral>? objetivosGenerales,
    String? prospectivaDescripcion,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProfessionalCycle(
      id: id ?? this.id,
      title: title ?? this.title,
      codigo: codigo ?? this.codigo,
      level: level ?? this.level,
      duration: duration ?? this.duration,
      ectsCredits: ectsCredits ?? this.ectsCredits,
      cfIdFamilia: cfIdFamilia ?? this.cfIdFamilia,
      cfIdRama: cfIdRama ?? this.cfIdRama,
      competenciasTextoInicial: competenciasTextoInicial ?? this.competenciasTextoInicial,
      competenciasCpps: competenciasCpps ?? this.competenciasCpps,
      cualificaciones: cualificaciones ?? this.cualificaciones,
      prospectivas: prospectivas ?? this.prospectivas,
      objetivosGenerales: objetivosGenerales ?? this.objetivosGenerales,
      prospectivaDescripcion: prospectivaDescripcion ?? this.prospectivaDescripcion,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    final json = <String, dynamic>{
      'cf_nombre': title,
      'cf_codigo_ciclo': codigo,
      'cf_nivel': level.displayName,
      'cf_duracion_horas': duration,
      'cf_creditos_ects': ectsCredits,
      'cf_id_familia': cfIdFamilia,
      'cf_id_rama': cfIdRama,
      'cf_competencias_texto_inicial': competenciasTextoInicial,
      'cf_prospectiva_descripcion': prospectivaDescripcion,
      'competencias_cpps': competenciasCpps.map((c) => c.toJson()).toList(),
      'cualificaciones': cualificaciones.map((c) => c.toJson()).toList(),
      'prospectivas': prospectivas.map((p) => p.toJson()).toList(),
      'objetivos_generales': objetivosGenerales.map((o) => o.toJson()).toList(),
    };

    if (includeId && id != '0' && id.isNotEmpty) {
      json['id_ciclo'] = id;
    }

    return json;
  }

  factory ProfessionalCycle.fromJson(Map<String, dynamic> json) {
    CycleLevel parsedLevel = CycleLevel.gradoSuperior;
    if (json['cf_nivel'] != null) {
      String levelStr = json['cf_nivel'].toString().toLowerCase();
      if (levelStr.contains('básico')) {
        parsedLevel = CycleLevel.gradoBasico;
      } else if (levelStr.contains('medio')) {
        parsedLevel = CycleLevel.gradoMedio;
      } else {
        parsedLevel = CycleLevel.gradoSuperior;
      }
    } else if (json['level'] != null) {
      parsedLevel = CycleLevel.values.firstWhere(
        (e) => e.name == json['level'],
        orElse: () => CycleLevel.gradoSuperior
      );
    }

    return ProfessionalCycle(
      id: json['id_ciclo']?.toString() ?? json['id']?.toString() ?? '',
      title: json['cf_nombre'] ?? json['title'] ?? '',
      codigo: json['cf_codigo_ciclo'] ?? json['codigo'],
      level: parsedLevel,
      duration: int.tryParse(json['cf_duracion_horas']?.toString() ?? json['duration']?.toString() ?? '2000') ?? 2000,
      ectsCredits: json['cf_creditos_ects']?.toDouble(),
      cfIdFamilia: json['cf_id_familia'] ?? 1,
      cfIdRama: json['cf_id_rama'] ?? 1,
      competenciasTextoInicial: json['cf_competencias_texto_inicial'],
      prospectivaDescripcion: json['cf_prospectiva_descripcion'],
      competenciasCpps: json['competencias_cpps'] != null
          ? (json['competencias_cpps'] as List)
              .map((c) => CompetenciaCpps.fromJson(c))
              .toList()
          : [],
      cualificaciones: json['cualificaciones'] != null
          ? (json['cualificaciones'] as List)
              .map((c) => Cualificacion.fromJson(c))
              .toList()
          : [],
      prospectivas: json['prospectivas'] != null
          ? (json['prospectivas'] as List)
              .map((p) => Prospectiva.fromJson(p))
              .toList()
          : [],
      objetivosGenerales: json['objetivos_generales'] != null
          ? (json['objetivos_generales'] as List)
              .map((o) => ObjetivoGeneral.fromJson(o))
              .toList()
          : [],
      createdAt: json['cf_fecha_creacion'] != null
          ? DateTime.tryParse(json['cf_fecha_creacion']) ?? DateTime.now()
          : (json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now()),
      updatedAt: json['cf_fecha_actualizacion'] != null
          ? DateTime.tryParse(json['cf_fecha_actualizacion']) ?? DateTime.now()
          : (json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : DateTime.now()),
    );
  }

  static List<ProfessionalCycle> fromServerResponse(Map<String, dynamic> resp) {
    final data = resp['data'];
    if (resp['status'] == 'success' && data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(ProfessionalCycle.fromJson)
          .toList();
    }
    return [];
  }

  // Backwards compatibility properties
  SectorProspective get sectorProspective {
    return SectorProspective(
      id: '1',
      statement: prospectivaDescripcion ?? '',
      items: prospectivas.map((p) => p.descripcion).toList(),
    );
  }

  List<ProfessionalQualification> get completeProfessionalQualifications {
    return cualificaciones
        .where((c) => c.tipo == 'completa')
        .map((c) => ProfessionalQualification(
              id: c.idCualificacion?.toString() ?? '',
              description: c.tituloCualificacion,
              qualificationUnits: [],
            ))
        .toList();
  }

  List<ProfessionalQualification> get incompleteProfessionalQualifications {
    return cualificaciones
        .where((c) => c.tipo == 'incompleta')
        .map((c) => ProfessionalQualification(
              id: c.idCualificacion?.toString() ?? '',
              description: c.tituloCualificacion,
              qualificationUnits: [],
            ))
        .toList();
  }
}

// Backward compatibility classes
class QualificationUnit {
  final String id;
  final String code;
  final String title;

  QualificationUnit({
    required this.id,
    required this.code,
    required this.title,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'title': title,
    };
  }

  factory QualificationUnit.fromJson(Map<String, dynamic> json) {
    return QualificationUnit(
      id: json['id'] ?? '',
      code: json['code'] ?? '',
      title: json['title'] ?? '',
    );
  }
}

class ProfessionalQualification {
  final String id;
  final String description;
  final List<QualificationUnit> qualificationUnits;

  ProfessionalQualification({
    required this.id,
    required this.description,
    required this.qualificationUnits,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'qualificationUnits': qualificationUnits.map((e) => e.toJson()).toList(),
    };
  }

  factory ProfessionalQualification.fromJson(Map<String, dynamic> json) {
    return ProfessionalQualification(
      id: json['id'] ?? '',
      description: json['description'] ?? '',
      qualificationUnits: json['qualificationUnits'] != null
          ? (json['qualificationUnits'] as List)
              .map((e) => QualificationUnit.fromJson(e))
              .toList()
          : [],
    );
  }
}

class SectorProspective {
  final String id;
  final String statement;
  final List<String> items;

  SectorProspective({
    required this.id,
    required this.statement,
    required this.items,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'statement': statement,
      'items': items,
    };
  }

  factory SectorProspective.fromJson(Map<String, dynamic> json) {
    return SectorProspective(
      id: json['id'] ?? '',
      statement: json['statement'] ?? '',
      items: json['items'] != null ? List<String>.from(json['items']) : [],
    );
  }
}