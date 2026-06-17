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

class QualificationUnit {
  final String id;
  final String code;
  final String title;

  QualificationUnit({
    required this.id,
    required this.code,
    required this.title,
  });

  QualificationUnit copyWith({
    String? id,
    String? code,
    String? title,
  }) {
    return QualificationUnit(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'title': title,
    };
  }

  factory QualificationUnit.fromJson(Map<String, dynamic> json) {
    return QualificationUnit(
      id: json['id'],
      code: json['code'],
      title: json['title'],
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

  ProfessionalQualification copyWith({
    String? id,
    String? description,
    List<QualificationUnit>? qualificationUnits,
  }) {
    return ProfessionalQualification(
      id: id ?? this.id,
      description: description ?? this.description,
      qualificationUnits: qualificationUnits ?? this.qualificationUnits,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'qualificationUnits': qualificationUnits.map((e) => e.toJson()).toList(),
    };
  }

  factory ProfessionalQualification.fromJson(Map<String, dynamic> json) {
    return ProfessionalQualification(
      id: json['id'],
      description: json['description'],
      qualificationUnits: (json['qualificationUnits'] as List)
          .map((e) => QualificationUnit.fromJson(e))
          .toList(),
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

  SectorProspective copyWith({
    String? id,
    String? statement,
    List<String>? items,
  }) {
    return SectorProspective(
      id: id ?? this.id,
      statement: statement ?? this.statement,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'statement': statement,
      'items': items,
    };
  }

  factory SectorProspective.fromJson(Map<String, dynamic> json) {
    return SectorProspective(
      id: json['id'],
      statement: json['statement'],
      items: List<String>.from(json['items']),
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
  final CycleLevel level;
  final int duration; // in hours
  final int ectsCreditsEquivalence;
  final String professionalFamily;
  final String knowledgeBranch;
  final List<String> professionalPersonalSocialCompetencies;
  final List<ProfessionalQualification> completeProfessionalQualifications;
  final List<ProfessionalQualification> incompleteProfessionalQualifications;
  final SectorProspective sectorProspective;
  final List<String> generalObjectives;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProfessionalCycle({
    required this.id,
    required this.title,
    this.level = CycleLevel.gradoSuperior,
    this.duration = 2000,
    this.ectsCreditsEquivalence = 120,
    this.professionalFamily = 'Informática y Comunicaciones',
    this.knowledgeBranch = 'Ciencia. Ingeniería y Arquitectura',
    required this.professionalPersonalSocialCompetencies,
    required this.completeProfessionalQualifications,
    required this.incompleteProfessionalQualifications,
    required this.sectorProspective,
    required this.generalObjectives,
    required this.createdAt,
    required this.updatedAt,
  });

  ProfessionalCycle copyWith({
    String? id,
    String? title,
    CycleLevel? level,
    int? duration,
    int? ectsCreditsEquivalence,
    String? professionalFamily,
    String? knowledgeBranch,
    List<String>? professionalPersonalSocialCompetencies,
    List<ProfessionalQualification>? completeProfessionalQualifications,
    List<ProfessionalQualification>? incompleteProfessionalQualifications,
    SectorProspective? sectorProspective,
    List<String>? generalObjectives,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProfessionalCycle(
      id: id ?? this.id,
      title: title ?? this.title,
      level: level ?? this.level,
      duration: duration ?? this.duration,
      ectsCreditsEquivalence: ectsCreditsEquivalence ?? this.ectsCreditsEquivalence,
      professionalFamily: professionalFamily ?? this.professionalFamily,
      knowledgeBranch: knowledgeBranch ?? this.knowledgeBranch,
      professionalPersonalSocialCompetencies: professionalPersonalSocialCompetencies ?? this.professionalPersonalSocialCompetencies,
      completeProfessionalQualifications: completeProfessionalQualifications ?? this.completeProfessionalQualifications,
      incompleteProfessionalQualifications: incompleteProfessionalQualifications ?? this.incompleteProfessionalQualifications,
      sectorProspective: sectorProspective ?? this.sectorProspective,
      generalObjectives: generalObjectives ?? this.generalObjectives,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    final json = <String, dynamic>{
      'title': title,
      'level': level.name,
      'duration': duration,
      'ectsCreditsEquivalence': ectsCreditsEquivalence,
      'professionalFamily': professionalFamily,
      'knowledgeBranch': knowledgeBranch,
      'professionalPersonalSocialCompetencies': professionalPersonalSocialCompetencies,
      'completeProfessionalQualifications': completeProfessionalQualifications.map((q) => q.toJson()).toList(),
      'incompleteProfessionalQualifications': incompleteProfessionalQualifications.map((q) => q.toJson()).toList(),
      'sectorProspective': sectorProspective.toJson(),
      'generalObjectives': generalObjectives,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };

    if (includeId && id != '0' && id.isNotEmpty) {
      json['id'] = id;
    }

    return json;
  }

  factory ProfessionalCycle.fromJson(Map<String, dynamic> json) {
    // Handle server response format
    CycleLevel parsedLevel = CycleLevel.gradoSuperior;
    if (json['cf_nivel'] != null) {
      String levelStr = json['cf_nivel'].toString().toLowerCase();
      if (levelStr.contains('medio')) {
        parsedLevel = CycleLevel.gradoMedio;
      } else {
        parsedLevel = CycleLevel.gradoSuperior;
      }
    } else if (json['level'] != null) {
      parsedLevel = CycleLevel.values.firstWhere((e) => e.name == json['level'], orElse: () => CycleLevel.gradoSuperior);
    }

    return ProfessionalCycle(
      id: json['id_ciclo']?.toString() ?? json['id']?.toString() ?? '',
      title: json['cf_nombre'] ?? json['title'] ?? '',
      level: parsedLevel,
      duration: int.tryParse(json['cf_duracion_horas']?.toString() ?? json['duration']?.toString() ?? '2000') ?? 2000,
      ectsCreditsEquivalence: (json['cf_creditos_ects'] ?? json['ectsCreditsEquivalence'] ?? 120) is int
          ? json['cf_creditos_ects'] ?? json['ectsCreditsEquivalence'] ?? 120
          : int.tryParse(json['cf_creditos_ects']?.toString() ?? json['ectsCreditsEquivalence']?.toString() ?? '120') ?? 120,
      professionalFamily: json['fp_nombre'] ?? json['professionalFamily'] ?? 'Informática y Comunicaciones',
      knowledgeBranch: json['rc_nombre'] ?? json['knowledgeBranch'] ?? 'Ciencia. Ingeniería y Arquitectura',
      professionalPersonalSocialCompetencies: json['professionalPersonalSocialCompetencies'] != null
          ? List<String>.from(json['professionalPersonalSocialCompetencies'])
          : [],
      completeProfessionalQualifications: json['completeProfessionalQualifications'] != null
          ? (json['completeProfessionalQualifications'] as List)
              .map((q) => ProfessionalQualification.fromJson(q))
              .toList()
          : [],
      incompleteProfessionalQualifications: json['incompleteProfessionalQualifications'] != null
          ? (json['incompleteProfessionalQualifications'] as List)
              .map((q) => ProfessionalQualification.fromJson(q))
              .toList()
          : [],
      sectorProspective: json['sectorProspective'] != null
          ? SectorProspective.fromJson(json['sectorProspective'])
          : SectorProspective(
              id: '1',
              statement: json['cf_prospectiva_descripcion'] ?? 'Sin descripción prospectiva',
              items: [],
            ),
      generalObjectives: json['generalObjectives'] != null
          ? List<String>.from(json['generalObjectives'])
          : [],
      createdAt: json['cf_fecha_creacion'] != null
          ? DateTime.tryParse(json['cf_fecha_creacion']) ?? DateTime.now()
          : (json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now()),
      updatedAt: json['cf_fecha_actualizacion'] != null
          ? DateTime.tryParse(json['cf_fecha_actualizacion']) ?? DateTime.now()
          : (json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : DateTime.now()),
    );
  }

  /// Create ProfessionalCycle list from server response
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
}