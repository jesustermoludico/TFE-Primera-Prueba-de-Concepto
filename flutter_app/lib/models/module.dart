import 'package:thinkeducation/models/module_learning_outcome.dart';
import 'package:thinkeducation/models/module_content_block.dart';
import 'package:thinkeducation/models/assigned_teacher.dart';
import 'package:thinkeducation/models/module_professional_cycle.dart';
import 'package:thinkeducation/models/curricular_design.dart' as curricular;

class Module {
  final String id;
  final String cycleId;
  final String title;
  final String? description;
  final int durationHours;
  final double? ectsCredits;
  final String? identifierCode;
  final String? pedagogicalOrientations;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Cycle information from JSON
  final String? cycleName;
  final String? cycleLevel;

  // Rich module data
  final List<LearningOutcome> learningOutcomes;
  final List<ContentBlock> contentBlocks;
  final List<AssignedTeacher> assignedTeachers;
  final List<ModuleProfessionalCycle> professionalCycles;

  // Derived fields for compatibility with curricular design
  String get ectsCreditsEquivalence => ectsCredits?.toString() ?? '';
  String get identificationCode => identifierCode ?? '';

  // Create compatibility objects for curricular design page
  curricular.BasicContent get basicContent => curricular.BasicContent(
    id: '0',
    contentBlocks: contentBlocks.map((block) => curricular.ContentBlock(
      id: block.id,
      title: block.title,
      items: block.elements.map((e) => e.description).toList(),
    )).toList(),
  );

  // Convert learning outcomes to curricular design format
  List<curricular.LearningOutcome> get curricularLearningOutcomes =>
    learningOutcomes.map((outcome) => curricular.LearningOutcome(
      id: outcome.id,
      description: outcome.description,
      evaluationCriteria: outcome.evaluationCriteria.map((criteria) =>
        curricular.EvaluationCriteria(
          id: criteria.id,
          description: criteria.description,
        )).toList(),
    )).toList();

  Module({
    required this.id,
    required this.cycleId,
    required this.title,
    this.description,
    required this.durationHours,
    this.ectsCredits,
    this.identifierCode,
    this.pedagogicalOrientations,
    required this.createdAt,
    required this.updatedAt,
    this.cycleName,
    this.cycleLevel,
    this.learningOutcomes = const [],
    this.contentBlocks = const [],
    this.assignedTeachers = const [],
    this.professionalCycles = const [],
  });

  // ===== helpers de parseo robusto =====
  static String? _asString(dynamic v) => v?.toString();
  static String _asStringRequired(dynamic v) => v?.toString() ?? '0';
  static int _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '') ?? 0;
  }
  static double _asDouble(dynamic v) {
    if (v is double) return v;
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '') ?? 0.0;
  }
  static DateTime _asDate(dynamic v) {
    if (v is DateTime) return v;
    final s = v?.toString();
    if (s == null || s.isEmpty) return DateTime.fromMillisecondsSinceEpoch(0);
    // Soporta "YYYY-MM-DD HH:MM:SS" de MySQL y ISO con 'T'
    final iso = s.contains('T') ? s : s.replaceFirst(' ', 'T');
    return DateTime.tryParse(iso) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    final json = <String, dynamic>{
      'modulo_creditos_ects': ectsCredits,
      'modulo_codigo_identificador': identifierCode,
      'modulo_orientaciones_pedagogicas': pedagogicalOrientations,
      'resultados_aprendizaje': learningOutcomes.map((ra) => {
        'ra_descripcion': ra.description,
        'criterios_evaluacion': ra.evaluationCriteria.map((ce) => {
          'ce_descripcion': ce.description,
        }).toList(),
      }).toList(),
      'bloques_contenidos': contentBlocks.map((bloque) => {
        'contenido_titulo': bloque.title,
        'elementos': bloque.elements.map((elemento) => {
          'elemento_contenidos_descripcion': elemento.description,
        }).toList(),
      }).toList(),
    };

    if (includeId && id != '0' && id.isNotEmpty) {
      json['id_modulo'] = id;
    }

    return json;
  }

  factory Module.fromJson(Map<String, dynamic> json) {
    return Module(
      id: _asStringRequired(json['id_modulo']),
      cycleId: _asStringRequired(json['id_ciclo']),
      title: _asString(json['modulo_titulo']) ?? '',
      description: _asString(json['modulo_descripcion']),
      durationHours: _asInt(json['modulo_duracion_horas']),
      ectsCredits: json['modulo_creditos_ects'] != null ? _asDouble(json['modulo_creditos_ects']) : null,
      identifierCode: _asString(json['modulo_codigo_identificador']),
      pedagogicalOrientations: _asString(json['modulo_orientaciones_pedagogicas']),
      createdAt: _asDate(json['modulo_fecha_creacion']),
      updatedAt: _asDate(json['modulo_fecha_actualizacion']),
      cycleName: _asString(json['cf_nombre']),
      cycleLevel: _asString(json['cf_nivel']),
      learningOutcomes: (json['resultados_aprendizaje'] as List<dynamic>? ?? [])
          .map((e) => LearningOutcome.fromJson(e as Map<String, dynamic>))
          .toList(),
      contentBlocks: (json['bloques_contenidos'] as List<dynamic>? ?? [])
          .map((e) => ContentBlock.fromJson(e as Map<String, dynamic>))
          .toList(),
      assignedTeachers: (json['docentes_asignados'] as List<dynamic>? ?? [])
          .map((e) => AssignedTeacher.fromJson(e as Map<String, dynamic>))
          .toList(),
      professionalCycles: (json['ciclos_formativos'] as List<dynamic>? ?? [])
          .map((e) => ModuleProfessionalCycle.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Create Module list from server response
  static List<Module> fromServerResponse(Map<String, dynamic> resp) {
    final data = resp['data'];
    if (resp['status'] == 'success' && data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(Module.fromJson)
          .toList();
    }
    return [];
  }

  Module copyWith({
    String? id,
    String? cycleId,
    String? title,
    String? description,
    int? durationHours,
    double? ectsCredits,
    String? identifierCode,
    String? pedagogicalOrientations,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? cycleName,
    String? cycleLevel,
    List<LearningOutcome>? learningOutcomes,
    List<ContentBlock>? contentBlocks,
    List<AssignedTeacher>? assignedTeachers,
    List<ModuleProfessionalCycle>? professionalCycles,
  }) {
    return Module(
      id: id ?? this.id,
      cycleId: cycleId ?? this.cycleId,
      title: title ?? this.title,
      description: description ?? this.description,
      durationHours: durationHours ?? this.durationHours,
      ectsCredits: ectsCredits ?? this.ectsCredits,
      identifierCode: identifierCode ?? this.identifierCode,
      pedagogicalOrientations: pedagogicalOrientations ?? this.pedagogicalOrientations,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      cycleName: cycleName ?? this.cycleName,
      cycleLevel: cycleLevel ?? this.cycleLevel,
      learningOutcomes: learningOutcomes ?? this.learningOutcomes,
      contentBlocks: contentBlocks ?? this.contentBlocks,
      assignedTeachers: assignedTeachers ?? this.assignedTeachers,
      professionalCycles: professionalCycles ?? this.professionalCycles,
    );
  }
}