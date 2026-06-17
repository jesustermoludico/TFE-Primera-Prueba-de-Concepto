import 'package:thinkeducation/models/module_learning_outcome.dart';
import 'package:thinkeducation/models/module_content_block.dart';
import 'package:thinkeducation/models/assigned_teacher.dart';
import 'package:thinkeducation/models/student.dart';

class ModuleCompleteDetail {
  final String idModulo;
  final String moduloTitulo;
  final String? moduloDescripcion;
  final int moduloDuracionHoras;
  final double moduloCreditosEcts;
  final String? moduloCodigoIdentificador;
  final String? moduloOrientacionesPedagogicas;
  final DateTime moduloFechaCreacion;
  final DateTime moduloFechaActualizacion;
  final List<LearningOutcome> resultadosAprendizaje;
  final List<ContentBlock> bloquesContenidos;
  final List<AssignedTeacher> docentesAsignados;
  final List<Student> alumnosMatriculados;
  final List<CicloFormativo> ciclosFormativos;

  ModuleCompleteDetail({
    required this.idModulo,
    required this.moduloTitulo,
    this.moduloDescripcion,
    required this.moduloDuracionHoras,
    required this.moduloCreditosEcts,
    this.moduloCodigoIdentificador,
    this.moduloOrientacionesPedagogicas,
    required this.moduloFechaCreacion,
    required this.moduloFechaActualizacion,
    this.resultadosAprendizaje = const [],
    this.bloquesContenidos = const [],
    this.docentesAsignados = const [],
    this.alumnosMatriculados = const [],
    this.ciclosFormativos = const [],
  });

  // Helper methods for robust parsing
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
    // Supports "YYYY-MM-DD HH:MM:SS" from MySQL and ISO with 'T'
    final iso = s.contains('T') ? s : s.replaceFirst(' ', 'T');
    return DateTime.tryParse(iso) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  factory ModuleCompleteDetail.fromJson(Map<String, dynamic> json) {
    return ModuleCompleteDetail(
      idModulo: _asStringRequired(json['id_modulo']),
      moduloTitulo: _asString(json['modulo_titulo']) ?? '',
      moduloDescripcion: _asString(json['modulo_descripcion']),
      moduloDuracionHoras: _asInt(json['modulo_duracion_horas']),
      moduloCreditosEcts: _asDouble(json['modulo_creditos_ects']),
      moduloCodigoIdentificador: _asString(json['modulo_codigo_identificador']),
      moduloOrientacionesPedagogicas: _asString(json['modulo_orientaciones_pedagogicas']),
      moduloFechaCreacion: _asDate(json['modulo_fecha_creacion']),
      moduloFechaActualizacion: _asDate(json['modulo_fecha_actualizacion']),
      resultadosAprendizaje: (json['resultados_aprendizaje'] as List<dynamic>? ?? [])
          .map((e) => LearningOutcome.fromJson(e as Map<String, dynamic>))
          .toList(),
      bloquesContenidos: (json['bloques_contenidos'] as List<dynamic>? ?? [])
          .map((e) => ContentBlock.fromJson(e as Map<String, dynamic>))
          .toList(),
      docentesAsignados: (json['docentes_asignados'] as List<dynamic>? ?? [])
          .map((e) => AssignedTeacher.fromJson(e as Map<String, dynamic>))
          .toList(),
      alumnosMatriculados: (json['alumnos_matriculados'] as List<dynamic>? ?? [])
          .map((e) => Student.fromJson(e as Map<String, dynamic>))
          .toList(),
      ciclosFormativos: (json['ciclos_formativos'] as List<dynamic>? ?? [])
          .map((e) => CicloFormativo.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Create ModuleCompleteDetail from server response
  static ModuleCompleteDetail? fromServerResponse(Map<String, dynamic> resp) {
    if (resp['status'] == 'success' && resp['data'] != null) {
      return ModuleCompleteDetail.fromJson(resp['data'] as Map<String, dynamic>);
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id_modulo': idModulo,
      'modulo_titulo': moduloTitulo,
      'modulo_descripcion': moduloDescripcion,
      'modulo_duracion_horas': moduloDuracionHoras,
      'modulo_creditos_ects': moduloCreditosEcts,
      'modulo_codigo_identificador': moduloCodigoIdentificador,
      'modulo_orientaciones_pedagogicas': moduloOrientacionesPedagogicas,
      'modulo_fecha_creacion': moduloFechaCreacion.toIso8601String(),
      'modulo_fecha_actualizacion': moduloFechaActualizacion.toIso8601String(),
      'resultados_aprendizaje': resultadosAprendizaje.map((e) => e.toJson()).toList(),
      'bloques_contenidos': bloquesContenidos.map((e) => e.toJson()).toList(),
      'docentes_asignados': docentesAsignados.map((e) => e.toJson()).toList(),
      'alumnos_matriculados': alumnosMatriculados.map((e) => e.toJson()).toList(),
      'ciclos_formativos': ciclosFormativos.map((e) => e.toJson()).toList(),
    };
  }
}

class CicloFormativo {
  final String idCiclo;
  final String cfNombre;
  final String cfCodigoCiclo;
  final String cfNivel;
  final String cfDuracionHoras;
  final String cfCreditosEcts;
  final String familiaProfesional;
  final String ramaConocimiento;
  final String moduloCicloPrincipal;
  final DateTime moduloCicloFechaAsociacion;

  CicloFormativo({
    required this.idCiclo,
    required this.cfNombre,
    required this.cfCodigoCiclo,
    required this.cfNivel,
    required this.cfDuracionHoras,
    required this.cfCreditosEcts,
    required this.familiaProfesional,
    required this.ramaConocimiento,
    required this.moduloCicloPrincipal,
    required this.moduloCicloFechaAsociacion,
  });

  static String _asStringRequired(dynamic v) => v?.toString() ?? '0';
  static String? _asString(dynamic v) => v?.toString();
  static DateTime _asDate(dynamic v) {
    if (v is DateTime) return v;
    final s = v?.toString();
    if (s == null || s.isEmpty) return DateTime.fromMillisecondsSinceEpoch(0);
    final iso = s.contains('T') ? s : s.replaceFirst(' ', 'T');
    return DateTime.tryParse(iso) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  factory CicloFormativo.fromJson(Map<String, dynamic> json) {
    return CicloFormativo(
      idCiclo: _asStringRequired(json['id_ciclo']),
      cfNombre: _asString(json['cf_nombre']) ?? '',
      cfCodigoCiclo: _asString(json['cf_codigo_ciclo']) ?? '',
      cfNivel: _asString(json['cf_nivel']) ?? '',
      cfDuracionHoras: _asString(json['cf_duracion_horas']) ?? '',
      cfCreditosEcts: _asString(json['cf_creditos_ects']) ?? '',
      familiaProfesional: _asString(json['familia_profesional']) ?? '',
      ramaConocimiento: _asString(json['rama_conocimiento']) ?? '',
      moduloCicloPrincipal: _asString(json['modulo_ciclo_principal']) ?? '',
      moduloCicloFechaAsociacion: _asDate(json['modulo_ciclo_fecha_asociacion']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_ciclo': idCiclo,
      'cf_nombre': cfNombre,
      'cf_codigo_ciclo': cfCodigoCiclo,
      'cf_nivel': cfNivel,
      'cf_duracion_horas': cfDuracionHoras,
      'cf_creditos_ects': cfCreditosEcts,
      'familia_profesional': familiaProfesional,
      'rama_conocimiento': ramaConocimiento,
      'modulo_ciclo_principal': moduloCicloPrincipal,
      'modulo_ciclo_fecha_asociacion': moduloCicloFechaAsociacion.toIso8601String(),
    };
  }
}